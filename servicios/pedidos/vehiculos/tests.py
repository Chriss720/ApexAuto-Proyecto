"""Pruebas unitarias del microservicio Pedidos (Catálogo, Facade, Idempotencia, Observer y Plan B)."""

import json
from unittest.mock import patch

import requests
from django.test import TestCase

from .models import CotizacionSolicitud, EventoAuditoria


class PedidosMicroservicioTests(TestCase):
    def test_salud_catalogo_y_detalle(self):
        resp = self.client.get("/api/vehiculos/salud/?completo=0")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["servicio"], "pedidos-api")

        cat = self.client.get("/api/vehiculos/catalogo/?marca=Toyota")
        self.assertEqual(cat.status_code, 200)
        self.assertGreaterEqual(cat.json()["total"], 2)

        det = self.client.get("/api/vehiculos/catalogo/tesla_roadster/")
        self.assertEqual(det.status_code, 200)
        self.assertEqual(det.json()["marca"], "Tesla")

    @patch("vehiculos.cliente_recomendar.requests.post")
    def test_confirmar_cotizacion_facade_observer_e_idempotencia(self, mock_post):
        mock_post.return_value.status_code = 200
        mock_post.return_value.json.return_value = {
            "segmento_final": "sedan_ejecutivo",
            "segmento_etiqueta": "Sedán Ejecutivo / Híbrido",
            "segmento_modelo": "sedan_ejecutivo",
            "confianza": 0.94,
            "corregido_por_reglas": False,
            "motivo": "Coincide con el modelo entrenado.",
            "aviso_presupuesto": "",
            "plan_b": False,
        }

        payload = {
            "cliente_contacto": "Cristian Mercado - Morelia",
            "presupuesto_mxn": 490000,
            "pasajeros": 5,
            "uso_principal": "trabajo",
            "combustible_preferido": "hibrido",
            "terreno": "ciudad",
            "prioridad": "ahorro",
            "vehiculo_codigo": "toyota_camry",
        }

        with self.captureOnCommitCallbacks(execute=True):
            r1 = self.client.post(
                "/api/vehiculos/solicitudes/",
                data=json.dumps(payload),
                content_type="application/json",
                HTTP_IDEMPOTENCY_KEY="clave-demo-001",
            )
        self.assertEqual(r1.status_code, 201)
        folio = r1.json()["folio"]
        self.assertTrue(folio.startswith("VEH-"))
        self.assertFalse(r1.json()["plan_b"])

        # Observer registró el evento en EventoAuditoria tras el commit
        self.assertEqual(EventoAuditoria.objects.filter(folio=folio).count(), 1)

        # Idempotencia: repetir el POST con misma clave devuelve el mismo folio sin duplicar
        r2 = self.client.post(
            "/api/vehiculos/solicitudes/",
            data=json.dumps(payload),
            content_type="application/json",
            HTTP_IDEMPOTENCY_KEY="clave-demo-001",
        )
        self.assertEqual(r2.status_code, 200)
        self.assertEqual(r2.json()["folio"], folio)
        self.assertTrue(r2.json()["idempotente"])
        self.assertEqual(CotizacionSolicitud.objects.count(), 1)

        # Consulta por folio
        seg = self.client.get(f"/api/vehiculos/solicitudes/{folio}/")
        self.assertEqual(seg.status_code, 200)
        self.assertEqual(seg.json()["vehiculo_codigo"], "toyota_camry")

    @patch("vehiculos.cliente_recomendar.requests.post", side_effect=requests.ConnectionError("caido"))
    def test_plan_b_cuando_recomendar_esta_apagado(self, _mock_post):
        """Fallo parcial: si servicio-recomendar cae, Pedidos sigue creando el folio con Plan B."""
        with self.captureOnCommitCallbacks(execute=True):
            r = self.client.post(
                "/api/vehiculos/solicitudes/",
                data=json.dumps({
                    "cliente_contacto": "Demo Contingencia - Morelia",
                    "presupuesto_mxn": 380000,
                    "pasajeros": 5,
                    "uso_principal": "escuela",
                    "combustible_preferido": "electrico",
                    "terreno": "ciudad",
                    "prioridad": "ahorro",
                }),
                content_type="application/json",
            )
        self.assertEqual(r.status_code, 201)
        data = r.json()
        self.assertTrue(data["plan_b"])
        self.assertEqual(data["segmento_final"], "compacto_urbano")
        self.assertIn("Plan B", data["motivo"])
