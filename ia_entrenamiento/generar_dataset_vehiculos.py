"""Genera el dataset balanceado para IA #1 (Recomendador de segmento automotriz).

Produce `vehiculos_recomendador.csv` con 5,000 perfiles de compra en México (MXN).
"""

from __future__ import annotations

import csv
import random
from collections import Counter
from pathlib import Path

USOS = ["escuela", "trabajo", "viajes", "ciudad", "familia", "carga"]
COMBUSTIBLES = ["gasolina", "hibrido", "electrico", "indiferente"]
TERRENOS = ["ciudad", "carretera", "mixto", "terraceria"]
PRIORIDADES = ["ahorro", "espacio", "potencia", "tecnologia"]


def decidir_segmento(
    presupuesto: int,
    pasajeros: int,
    uso: str,
    combustible: str,
    terreno: str,
    prioridad: str,
) -> str:
    if uso == "carga" or terreno == "terraceria":
        return "pickup_trabajo" if presupuesto >= 550_000 else "compacto_urbano"

    if pasajeros >= 6:
        if presupuesto >= 520_000:
            return "suv_familiar"
        return "sedan_ejecutivo" if presupuesto >= 420_000 else "compacto_urbano"

    if presupuesto < 460_000:
        return "compacto_urbano"

    if (
        (combustible == "electrico" or prioridad in {"potencia", "tecnologia"})
        and presupuesto >= 860_000
        and uso in {"viajes", "trabajo", "ciudad"}
        and pasajeros <= 5
    ):
        return "electrico_deportivo"

    if uso == "familia" or (pasajeros >= 5 and prioridad == "espacio"):
        return "suv_familiar" if presupuesto >= 620_000 else "sedan_ejecutivo"

    if uso in {"trabajo", "viajes"} and presupuesto >= 480_000:
        if prioridad == "potencia" and presupuesto >= 1_800_000:
            return "electrico_deportivo"
        if combustible == "hibrido" or prioridad in {"ahorro", "tecnologia"}:
            return "sedan_ejecutivo"
        return "suv_familiar" if presupuesto >= 720_000 and terreno == "mixto" else "sedan_ejecutivo"

    if uso in {"escuela", "ciudad"}:
        if presupuesto < 480_000:
            return "compacto_urbano"
        return "sedan_ejecutivo"

    return "sedan_ejecutivo"


def main() -> None:
    rng = random.Random(42)
    filas: list[dict] = []

    for _ in range(5000):
        uso = rng.choices(USOS, weights=[20, 22, 18, 18, 14, 8])[0]
        pasajeros = rng.choices([2, 4, 5, 6, 7], weights=[10, 25, 45, 10, 10])[0]

        tier = rng.random()
        if tier < 0.28:
            presupuesto = rng.randrange(290_000, 460_000, 10_000)
        elif tier < 0.62:
            presupuesto = rng.randrange(460_000, 860_000, 10_000)
        elif tier < 0.85:
            presupuesto = rng.randrange(860_000, 1_500_000, 20_000)
        else:
            presupuesto = rng.randrange(1_500_000, 3_600_000, 50_000)

        combustible = rng.choices(COMBUSTIBLES, weights=[40, 25, 18, 17])[0]
        terreno = rng.choices(TERRENOS, weights=[42, 22, 26, 10])[0]
        prioridad = rng.choices(PRIORIDADES, weights=[32, 26, 20, 22])[0]

        segmento = decidir_segmento(
            presupuesto, pasajeros, uso, combustible, terreno, prioridad
        )

        # Ruido controlado (~3%) para simular variabilidad de preferencias humanas
        if rng.random() < 0.03:
            segmento = rng.choice([
                "compacto_urbano",
                "sedan_ejecutivo",
                "suv_familiar",
                "pickup_trabajo",
                "electrico_deportivo",
            ])

        filas.append({
            "presupuesto_mxn": presupuesto,
            "pasajeros": pasajeros,
            "uso_principal": uso,
            "combustible_preferido": combustible,
            "terreno": terreno,
            "prioridad": prioridad,
            "segmento_recomendado": segmento,
        })

    out = Path(__file__).resolve().parent / "vehiculos_recomendador.csv"
    with out.open("w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(filas[0].keys()))
        writer.writeheader()
        writer.writerows(filas)

    conteo = Counter(r["segmento_recomendado"] for r in filas)
    print(f"Dataset guardado en {out} ({len(filas)} registros)")
    for k, v in conteo.most_common():
        print(f"  {k}: {v} ({v / len(filas) * 100:.1f}%)")


if __name__ == "__main__":
    main()
