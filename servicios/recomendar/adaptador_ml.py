"""Patrón Adapter: traduce JSON HTTP <-> scikit-learn (.joblib) y enriquece con catálogo vía HTTP."""

from __future__ import annotations

import os
from functools import lru_cache
from pathlib import Path

import joblib
import pandas as pd
import requests

from reglas import aplicar_reglas

MODELO_DIR = Path(__file__).resolve().parent / "modelo"
PEDIDOS_URL = os.environ.get("PEDIDOS_URL", "http://pedidos:8001").rstrip("/")

MODELOS_DISPONIBLES = {
    "arbol": "modelo_vehiculos.joblib",
    "bosque": "modelo_vehiculos_rf.joblib",
}

COLUMNAS = [
    "uso_principal",
    "combustible_preferido",
    "terreno",
    "prioridad",
    "presupuesto_mxn",
    "pasajeros",
]


@lru_cache(maxsize=2)
def cargar_modelo(clave_modelo: str = "arbol"):
    archivo = MODELOS_DISPONIBLES.get(clave_modelo, MODELOS_DISPONIBLES["arbol"])
    ruta = MODELO_DIR / archivo
    if not ruta.exists():
        return None, archivo
    try:
        return joblib.load(ruta), archivo
    except Exception:
        return None, archivo


def _obtener_catalogo_remoto() -> list[dict]:
    """Consulta el catálogo vivo al microservicio Pedidos por HTTP interno o LAN."""
    try:
        resp = requests.get(f"{PEDIDOS_URL}/api/vehiculos/catalogo/", timeout=(1.2, 2.0))
        if resp.status_code == 200:
            return resp.json().get("items", [])
    except requests.RequestException:
        pass
    return []


def puntuar_vehiculos_catalogo(
    catalogo: list[dict],
    *,
    segmento: str,
    presupuesto_mxn: int,
    pasajeros: int,
    combustible: str,
    uso_principal: str,
    limite: int = 3,
) -> list[dict]:
    def clave_orden(v: dict) -> tuple[int, int, int]:
        score = 0
        if v.get("segmento_clave") == segmento:
            score += 60
        precio = int(v.get("precio_mxn", 0))
        if precio <= presupuesto_mxn:
            score += 40
        else:
            exceso = (precio - presupuesto_mxn) / max(presupuesto_mxn, 1)
            score -= int(min(exceso * 100, 90))
        if int(v.get("pasajeros", 5)) >= pasajeros:
            score += 25
        else:
            score -= 50
        if combustible != "indiferente" and combustible in str(v.get("combustible", "")).lower():
            score += 18
        if uso_principal in str(v.get("usos_ideales", "")).lower():
            score += 15
        return (-score, abs(presupuesto_mxn - precio), precio)

    return sorted(catalogo, key=clave_orden)[:limite]


def recomendar_vehiculo(
    datos: dict,
    *,
    clave_modelo: str = "arbol",
    incluir_catalogo: bool = True,
) -> dict:
    """Adapter completo: JSON -> DataFrame sklearn -> probabilidades -> reglas Strategy -> JSON."""
    modelo, archivo = cargar_modelo(clave_modelo)
    probabilidades: dict[str, float] = {}
    motor = archivo

    if modelo is not None:
        try:
            fila_df = pd.DataFrame(
                [
                    {
                        "uso_principal": str(datos["uso_principal"]),
                        "combustible_preferido": str(datos["combustible_preferido"]),
                        "terreno": str(datos["terreno"]),
                        "prioridad": str(datos["prioridad"]),
                        "presupuesto_mxn": int(datos["presupuesto_mxn"]),
                        "pasajeros": int(datos["pasajeros"]),
                    }
                ],
                columns=COLUMNAS,
            )
            probs = modelo.predict_proba(fila_df)[0]
            probabilidades = {
                str(c): round(float(p), 4) for c, p in zip(modelo.classes_, probs)
            }
        except Exception:
            probabilidades = {}

    if not probabilidades:
        probabilidades = {"sedan_ejecutivo": 0.65}
        motor = "reglas_respaldo"

    ranking = sorted(
        [{"segmento": k, "confianza": v} for k, v in probabilidades.items()],
        key=lambda item: -item["confianza"],
    )
    segmento_modelo = ranking[0]["segmento"]
    confianza = ranking[0]["confianza"]

    resultado_reglas = aplicar_reglas(segmento_modelo, datos)

    sugeridos: list[dict] = []
    if incluir_catalogo:
        catalogo = _obtener_catalogo_remoto()
        if catalogo:
            sugeridos = puntuar_vehiculos_catalogo(
                catalogo,
                segmento=resultado_reglas["segmento_final"],
                presupuesto_mxn=int(datos["presupuesto_mxn"]),
                pasajeros=int(datos["pasajeros"]),
                combustible=str(datos.get("combustible_preferido", "indiferente")),
                uso_principal=str(datos["uso_principal"]),
                limite=3,
            )

    return {
        **resultado_reglas,
        "segmento_modelo": segmento_modelo,
        "confianza": round(float(confianza), 4),
        "motor_ia": motor,
        "probabilidades": probabilidades,
        "ranking": ranking,
        "plan_b": False,
        "vehiculos_sugeridos": sugeridos,
    }
