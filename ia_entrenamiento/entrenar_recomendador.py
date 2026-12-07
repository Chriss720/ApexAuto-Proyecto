"""Entrena offline los modelos de IA #1 (Árbol de Decisión y Random Forest).

Lee `vehiculos_recomendador.csv`, entrena ambos pipelines con scikit-learn,
muestra las métricas en consola y guarda los `.joblib` en `ia_entrenamiento/`
y en `servicios/recomendar/modelo/`.
"""

from __future__ import annotations

import json
from pathlib import Path

import joblib
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, f1_score
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline
from sklearn.preprocessing import OneHotEncoder
from sklearn.tree import DecisionTreeClassifier

CATEGORICAS = ["uso_principal", "combustible_preferido", "terreno", "prioridad"]
NUMERICAS = ["presupuesto_mxn", "pasajeros"]
OBJETIVO = "segmento_recomendado"


def construir_pipeline(clasificador) -> Pipeline:
    preprocesador = ColumnTransformer(
        transformers=[
            ("cat", OneHotEncoder(handle_unknown="ignore"), CATEGORICAS),
            ("num", "passthrough", NUMERICAS),
        ]
    )
    return Pipeline([
        ("prep", preprocesador),
        ("clf", clasificador),
    ])


def main() -> None:
    carpeta = Path(__file__).resolve().parent
    raiz = carpeta.parent
    ruta_csv = carpeta / "vehiculos_recomendador.csv"
    destino_servicio = raiz / "servicios" / "recomendar" / "modelo"
    destino_servicio.mkdir(parents=True, exist_ok=True)

    df = pd.read_csv(ruta_csv)
    x = df[CATEGORICAS + NUMERICAS]
    y = df[OBJETIVO]

    x_train, x_test, y_train, y_test = train_test_split(
        x, y, test_size=0.2, random_state=42, stratify=y
    )

    modelos = {
        "arbol": (
            "modelo_vehiculos.joblib",
            DecisionTreeClassifier(max_depth=10, random_state=42),
        ),
        "bosque": (
            "modelo_vehiculos_rf.joblib",
            RandomForestClassifier(n_estimators=120, max_depth=12, random_state=42),
        ),
    }

    resumen = {}
    for clave, (archivo, clf) in modelos.items():
        pipe = construir_pipeline(clf)
        pipe.fit(x_train, y_train)
        pred = pipe.predict(x_test)
        acc = round(float(accuracy_score(y_test, pred)), 4)
        f1 = round(float(f1_score(y_test, pred, average="macro")), 4)

        print(f"\n=== Modelo '{clave}' ({archivo}) ===")
        print(f"Exactitud (test 20%): {acc:.4f} | Macro F1: {f1:.4f}")
        print(classification_report(y_test, pred, zero_division=0))

        joblib.dump(pipe, carpeta / archivo)
        joblib.dump(pipe, destino_servicio / archivo)
        resumen[clave] = {"archivo": archivo, "accuracy": acc, "macro_f1": f1}

    (carpeta / "metricas_recomendador.json").write_text(
        json.dumps(resumen, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"Artefactos copiados a {destino_servicio}")


if __name__ == "__main__":
    main()
