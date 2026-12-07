"""Utilidad de consola para probar IA #1 (.joblib + reglas) con parámetros propios."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(RAIZ / "servicios" / "recomendar"))

import joblib
import pandas as pd
from reglas import aplicar_reglas

COLUMNAS = [
    "uso_principal",
    "combustible_preferido",
    "terreno",
    "prioridad",
    "presupuesto_mxn",
    "pasajeros",
]


def main() -> None:
    parser = argparse.ArgumentParser(description="Probar modelo recomendador ApexAuto AI")
    parser.add_argument("--presupuesto", type=int, default=380000)
    parser.add_argument("--pasajeros", type=int, default=5)
    parser.add_argument("--uso", default="escuela")
    parser.add_argument("--combustible", default="electrico")
    parser.add_argument("--terreno", default="ciudad")
    parser.add_argument("--prioridad", default="ahorro")
    parser.add_argument("--modelo", choices=["arbol", "bosque"], default="arbol")
    args = parser.parse_args()

    archivo = "modelo_vehiculos.joblib" if args.modelo == "arbol" else "modelo_vehiculos_rf.joblib"
    pipe = joblib.load(Path(__file__).resolve().parent / archivo)

    datos = {
        "presupuesto_mxn": args.presupuesto,
        "pasajeros": args.pasajeros,
        "uso_principal": args.uso,
        "combustible_preferido": args.combustible,
        "terreno": args.terreno,
        "prioridad": args.prioridad,
    }
    df = pd.DataFrame([datos], columns=COLUMNAS)
    probs = pipe.predict_proba(df)[0]
    ranking = sorted(zip(pipe.classes_, probs), key=lambda kv: -kv[1])
    pred_modelo, conf = str(ranking[0][0]), float(ranking[0][1])

    res = aplicar_reglas(pred_modelo, datos)
    print(f"Modelo usado:     {archivo}")
    print(f"Predicción ML:    {pred_modelo} ({conf:.1%})")
    print(f"Ranking ML:       {[(str(c), round(float(p), 3)) for c, p in ranking]}")
    print(f"Decisión final:   {res['segmento_final']} ({res['segmento_etiqueta']})")
    print(f"Corregido reglas: {res['corregido_por_reglas']}")
    print(f"Motivo:           {res['motivo']}")


if __name__ == "__main__":
    main()
