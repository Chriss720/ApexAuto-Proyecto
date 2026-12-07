"""Entrena offline el clasificador de intenciones de IA #2 (Chatbot Asesor).

Sigue directamente la receta de los apuntes (`entrenar_asistente.py`):
CSV -> train_test_split(stratify) -> Pipeline(TF-IDF + LogisticRegression)
-> classification_report -> joblib.dump().
"""

from __future__ import annotations

import json
import re
from pathlib import Path

import joblib
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import accuracy_score, classification_report
from sklearn.model_selection import train_test_split
from sklearn.pipeline import Pipeline


def normalizar_basico(texto: str) -> str:
    s = (texto or "").lower()
    for a, b in (("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u")):
        s = s.replace(a, b)
    s = re.sub(r"\bveh-\d{4}-[a-z0-9]{4,10}\b", " token_folio ", s)
    return s


def main() -> None:
    carpeta = Path(__file__).resolve().parent
    raiz = carpeta.parent
    ruta_csv = carpeta / "preguntas_comprador.csv"
    destino_servicio = raiz / "servicios" / "asistente" / "modelo"
    destino_servicio.mkdir(parents=True, exist_ok=True)

    datos = pd.read_csv(ruta_csv)
    textos = datos["texto"].map(normalizar_basico)
    etiquetas = datos["intencion"]

    x_train, x_test, y_train, y_test = train_test_split(
        textos,
        etiquetas,
        test_size=0.25,
        random_state=42,
        stratify=etiquetas,
    )

    pipe = Pipeline([
        ("tfidf", TfidfVectorizer(ngram_range=(1, 2), min_df=1, sublinear_tf=True)),
        ("clf", LogisticRegression(max_iter=2000, C=5.0)),
    ])
    pipe.fit(x_train, y_train)

    pred = pipe.predict(x_test)
    acc = round(float(accuracy_score(y_test, pred)), 4)

    print(f"Total ejemplos: {len(datos)} | Train: {len(x_train)} | Test: {len(x_test)}")
    print(f"Exactitud (test 25%): {acc:.4f}")
    print(classification_report(y_test, pred, zero_division=0))

    joblib.dump(pipe, carpeta / "modelo_asistente.joblib")
    joblib.dump(pipe, destino_servicio / "modelo_asistente.joblib")

    (carpeta / "metricas_asistente.json").write_text(
        json.dumps(
            {
                "total_ejemplos": len(datos),
                "intenciones": sorted(etiquetas.unique().tolist()),
                "accuracy_test": acc,
            },
            ensure_ascii=False,
            indent=2,
        ),
        encoding="utf-8",
    )
    print(f"Modelo guardado en {destino_servicio / 'modelo_asistente.joblib'}")


if __name__ == "__main__":
    main()
