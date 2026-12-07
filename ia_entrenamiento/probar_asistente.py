"""Prueba fuera de Docker el clasificador de intenciones de IA #2 (.joblib)."""

from __future__ import annotations

import re
from pathlib import Path

import joblib


def normalizar_basico(texto: str) -> str:
    s = (texto or "").lower()
    for a, b in (("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u")):
        s = s.replace(a, b)
    return re.sub(r"\bveh-\d{4}-[a-z0-9]{4,10}\b", " token_folio ", s)


FRASES = [
    "hola buenas tardes",
    "tengo 450 mil pesos para la escuela y somos 4 pasajeros",
    "muestrame los autos toyota disponibles",
    "como va mi cotizacion VEH-2026-A1B2C3",
    "por que me salio compacto urbano y no electrico",
    "cual es el enganche minimo y que es el cat",
    "que pasa con la garantia si mi auto esta en el taller segun profeco",
    "dame una receta de tacos al pastor",
]


def main() -> None:
    modelo = joblib.load(Path(__file__).resolve().parent / "modelo_asistente.joblib")
    for frase in FRASES:
        norm = normalizar_basico(frase)
        probs = modelo.predict_proba([norm])[0]
        idx = probs.argmax()
        print(f"{frase!r}\n  -> {modelo.classes_[idx]} ({probs[idx]:.1%})")


if __name__ == "__main__":
    main()
