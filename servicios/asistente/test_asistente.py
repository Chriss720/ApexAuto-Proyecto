"""Pruebas unitarias del microservicio Asistente (IA #2 .joblib + RAG + delegación HTTP)."""

import unittest
from unittest.mock import patch

from app import app


class AsistenteMicroservicioTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_salud_y_chunks_rag(self):
        r = self.client.get("/salud")
        self.assertEqual(r.status_code, 200)
        data = r.get_json()
        self.assertTrue(data["modelo_cargado"])
        self.assertGreaterEqual(data["chunks_rag"], 20)

    def test_rag_financiamiento_y_garantias_profeco(self):
        r_fin = self.client.post(
            "/asistente",
            json={"mensaje": "Cual es el enganche minimo y que es el CAT segun CONDUSEF"},
        )
        self.assertEqual(r_fin.status_code, 200)
        d_fin = r_fin.get_json()
        self.assertEqual(d_fin["intencion"], "financiamiento")
        self.assertTrue(len(d_fin["fuentes_rag"]) >= 1)
        self.assertIn("01_politica_financiamiento_condusef.md", d_fin["fuentes_rag"][0]["archivo"])

        r_gar = self.client.post(
            "/asistente",
            json={"mensaje": "Que pasa con la garantia si mi auto esta en el taller segun PROFECO"},
        )
        self.assertEqual(r_gar.status_code, 200)
        d_gar = r_gar.get_json()
        self.assertEqual(d_gar["intencion"], "politicas_garantia")
        self.assertTrue(len(d_gar["fuentes_rag"]) >= 1)
        self.assertIn("02_garantias_derechos_profeco_nom160.md", d_gar["fuentes_rag"][0]["archivo"])

    def test_rag_explicar_recomendacion_y_fuera_de_dominio(self):
        r_exp = self.client.post(
            "/asistente",
            json={"mensaje": "Por que me salio compacto urbano y las reglas corrigieron el modelo"},
        )
        self.assertEqual(r_exp.status_code, 200)
        d_exp = r_exp.get_json()
        self.assertEqual(d_exp["intencion"], "explicar_recomendacion")
        self.assertTrue(len(d_exp["fuentes_rag"]) >= 1)

        r_out = self.client.post("/asistente", json={"mensaje": "Dame la receta de tacos al pastor"})
        self.assertEqual(r_out.status_code, 200)
        self.assertEqual(r_out.get_json()["intencion"], "no_se")

    @patch("adaptador_asistente._http_consultar_folio")
    def test_consultar_folio_via_http_pedidos(self, mock_folio):
        mock_folio.return_value = (
            {
                "folio": "VEH-2026-A1B2C3",
                "estado": "cotizado",
                "vehiculo_nombre": "Toyota Camry Hybrid LE",
                "presupuesto_mxn": 490000,
            },
            None,
        )
        r = self.client.post("/asistente", json={"mensaje": "Como va mi cotizacion VEH-2026-A1B2C3"})
        self.assertEqual(r.status_code, 200)
        data = r.get_json()
        self.assertEqual(data["intencion"], "consultar_folio")
        self.assertIn("Toyota Camry", data["respuesta"])

    @patch("adaptador_asistente._http_pedir_recomendacion", return_value=(None, False))
    def test_degradacion_cuando_recomendar_esta_caido(self, _mock_rec):
        r = self.client.post(
            "/asistente",
            json={"mensaje": "Tengo 450 mil pesos para ir a la escuela y somos 4 pasajeros"},
        )
        self.assertEqual(r.status_code, 200)
        self.assertIn("fuera de servicio", r.get_json()["respuesta"].lower())


if __name__ == "__main__":
    unittest.main()
