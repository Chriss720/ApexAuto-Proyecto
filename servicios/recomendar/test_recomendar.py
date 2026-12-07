"""Pruebas unitarias del microservicio Recomendar (IA #1 + Strategy + Adapter + Reglas)."""

import unittest
from unittest.mock import patch

from app import app


class RecomendarMicroservicioTests(unittest.TestCase):
    def setUp(self):
        self.client = app.test_client()

    def test_salud_y_estrategias(self):
        r = self.client.get("/salud")
        self.assertEqual(r.status_code, 200)
        self.assertTrue(r.get_json()["modelo_cargado"])

        est = self.client.get("/estrategias")
        self.assertEqual(est.status_code, 200)
        self.assertEqual(est.get_json()["total"], 5)

    @patch("adaptador_ml._obtener_catalogo_remoto", return_value=[])
    def test_caso_regla_corrige_modelo_presupuesto_electrico(self, _mock_cat):
        r = self.client.post(
            "/recomendar",
            json={
                "presupuesto_mxn": 380000,
                "pasajeros": 5,
                "uso_principal": "escuela",
                "combustible_preferido": "electrico",
                "terreno": "ciudad",
                "prioridad": "tecnologia",
            },
        )
        self.assertEqual(r.status_code, 200)
        data = r.get_json()
        self.assertEqual(data["segmento_final"], "compacto_urbano")
        self.assertTrue(data["corregido_por_reglas"])
        self.assertEqual(data["motor_ia"], "modelo_vehiculos.joblib")
        self.assertGreaterEqual(len(data["ranking"]), 5)

    @patch("adaptador_ml._obtener_catalogo_remoto", return_value=[])
    def test_random_forest_opcional_y_validacion_400(self, _mock_cat):
        r = self.client.post(
            "/recomendar",
            json={
                "presupuesto_mxn": 950000,
                "pasajeros": 7,
                "uso_principal": "familia",
                "combustible_preferido": "hibrido",
                "terreno": "carretera",
                "prioridad": "espacio",
                "modelo": "bosque",
            },
        )
        self.assertEqual(r.status_code, 200)
        data = r.get_json()
        self.assertEqual(data["segmento_final"], "suv_familiar")
        self.assertEqual(data["motor_ia"], "modelo_vehiculos_rf.joblib")

        bad = self.client.post("/recomendar", json={"presupuesto_mxn": 50000})
        self.assertEqual(bad.status_code, 400)


if __name__ == "__main__":
    unittest.main()
