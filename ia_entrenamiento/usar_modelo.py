"""Evalúa IA #1 fuera de Docker/HTTP y demuestra el caso donde las reglas corrigen al modelo."""

from __future__ import annotations

import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "servicios" / "recomendar"))

import joblib
import pandas as pd
from reglas import aplicar_reglas

CARPETA = Path(__file__).resolve().parent
COLUMNAS = [
    "uso_principal",
    "combustible_preferido",
    "terreno",
    "prioridad",
    "presupuesto_mxn",
    "pasajeros",
]

CASOS = [
    {
        "nombre": "1. Estudiante urbano (normal)",
        "datos": {
            "presupuesto_mxn": 360000,
            "pasajeros": 4,
            "uso_principal": "escuela",
            "combustible_preferido": "gasolina",
            "terreno": "ciudad",
            "prioridad": "ahorro",
        },
    },
    {
        "nombre": "2. CASO REGLA A (desacuerdo real ML vs Regla): carga/terracería con $580,000 (precio 2026 subió a $650k)",
        "datos": {
            "presupuesto_mxn": 580000,
            "pasajeros": 5,
            "uso_principal": "carga",
            "combustible_preferido": "gasolina",
            "terreno": "terraceria",
            "prioridad": "potencia",
        },
    },
    {
        "nombre": "3. CASO REGLA B: pide eléctrico pero presupuesto $380,000 (techo presupuestal)",
        "datos": {
            "presupuesto_mxn": 380000,
            "pasajeros": 5,
            "uso_principal": "escuela",
            "combustible_preferido": "electrico",
            "terreno": "ciudad",
            "prioridad": "tecnologia",
        },
    },
    {
        "nombre": "3. CASO REGLA: 7 pasajeros en viajes con $980,000 (capacidad 3 filas)",
        "datos": {
            "presupuesto_mxn": 980000,
            "pasajeros": 7,
            "uso_principal": "viajes",
            "combustible_preferido": "hibrido",
            "terreno": "carretera",
            "prioridad": "tecnologia",
        },
    },
    {
        "nombre": "4. Trabajo en terracería con $890,000 (Pickup 4x4)",
        "datos": {
            "presupuesto_mxn": 890000,
            "pasajeros": 5,
            "uso_principal": "carga",
            "combustible_preferido": "gasolina",
            "terreno": "terraceria",
            "prioridad": "potencia",
        },
    },
    {
        "nombre": "5. Eléctrico premium $1,200,000",
        "datos": {
            "presupuesto_mxn": 1200000,
            "pasajeros": 4,
            "uso_principal": "ciudad",
            "combustible_preferido": "electrico",
            "terreno": "ciudad",
            "prioridad": "tecnologia",
        },
    },
]


def main() -> None:
    arbol = joblib.load(CARPETA / "modelo_vehiculos.joblib")
    bosque = joblib.load(CARPETA / "modelo_vehiculos_rf.joblib")

    for caso in CASOS:
        df = pd.DataFrame([caso["datos"]], columns=COLUMNAS)
        probs_a = arbol.predict_proba(df)[0]
        pred_a = str(arbol.classes_[probs_a.argmax()])
        conf_a = float(probs_a.max())

        probs_rf = bosque.predict_proba(df)[0]
        pred_rf = str(bosque.classes_[probs_rf.argmax()])
        conf_rf = float(probs_rf.max())

        res = aplicar_reglas(pred_a, caso["datos"])
        print(f"\n--- {caso['nombre']} ---")
        print(f"  Árbol (.joblib):         {pred_a} ({conf_a:.1%})")
        print(f"  Random Forest (.joblib): {pred_rf} ({conf_rf:.1%})")
        print(f"  Final con reglas.py:     {res['segmento_final']} | corregido={res['corregido_por_reglas']}")
        print(f"  Motivo:                  {res['motivo']}")


if __name__ == "__main__":
    main()
