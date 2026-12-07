"""Patrón Strategy + Fábrica Simple para los 5 segmentos automotrices."""

from __future__ import annotations

from dataclasses import dataclass


@dataclass(frozen=True)
class EstrategiaSegmento:
    clave: str
    etiqueta: str
    corto: str
    color_hex: str
    precio_min: int
    pasajeros_max: int
    ventaja: str

    def cumple_limites(self, datos: dict) -> bool:
        presupuesto = int(datos["presupuesto_mxn"])
        pasajeros = int(datos["pasajeros"])
        return presupuesto >= self.precio_min and pasajeros <= self.pasajeros_max

    def to_dict(self) -> dict:
        return {
            "clave": self.clave,
            "etiqueta": self.etiqueta,
            "corto": self.corto,
            "color_hex": self.color_hex,
            "precio_min": self.precio_min,
            "pasajeros_max": self.pasajeros_max,
            "ventaja": self.ventaja,
        }


ESTRATEGIAS: dict[str, EstrategiaSegmento] = {
    "compacto_urbano": EstrategiaSegmento(
        clave="compacto_urbano",
        etiqueta="Compacto Urbano & Estudiantil",
        corto="Compacto Urbano",
        color_hex="#94A3B8",
        precio_min=320_000,
        pasajeros_max=5,
        ventaja="Bajo consumo, fácil estacionamiento y mantenimiento económico.",
    ),
    "sedan_ejecutivo": EstrategiaSegmento(
        clave="sedan_ejecutivo",
        etiqueta="Sedán Ejecutivo / Híbrido",
        corto="Sedán Ejecutivo",
        color_hex="#E11D24",
        precio_min=460_000,
        pasajeros_max=5,
        ventaja="Confort en ciudad y carretera con gran eficiencia de combustible.",
    ),
    "suv_familiar": EstrategiaSegmento(
        clave="suv_familiar",
        etiqueta="SUV Familiar (5 a 7 Pasajeros)",
        corto="SUV Familiar",
        color_hex="#3B82F6",
        precio_min=620_000,
        pasajeros_max=7,
        ventaja="Espacio para familia, equipaje de viajes y hasta 3 filas de asientos.",
    ),
    "pickup_trabajo": EstrategiaSegmento(
        clave="pickup_trabajo",
        etiqueta="Pickup 4x4 de Trabajo & Carga",
        corto="Pickup Trabajo",
        color_hex="#F59E0B",
        precio_min=650_000,
        pasajeros_max=5,
        ventaja="Tracción 4x4, capacidad de carga en batea y resistencia en terracería.",
    ),
    "electrico_deportivo": EstrategiaSegmento(
        clave="electrico_deportivo",
        etiqueta="Eléctrico & Deportivo de Alto Desempeño",
        corto="Eléctrico / Deportivo",
        color_hex="#D91418",
        precio_min=850_000,
        pasajeros_max=5,
        ventaja="Cero emisiones o máxima potencia, aceleración y tecnología avanzada.",
    ),
}


def crear_estrategia_segmento(clave: str) -> EstrategiaSegmento:
    """Fábrica simple: devuelve la estrategia concreta para un segmento."""
    return ESTRATEGIAS.get(clave, ESTRATEGIAS["sedan_ejecutivo"])
