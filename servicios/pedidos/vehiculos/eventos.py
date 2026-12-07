"""Patrón Observer: avisa efectos secundarios tras confirmar una cotización sin acoplarlos a la vista."""

from __future__ import annotations

import logging
from typing import Callable

from .models import EventoAuditoria

logger = logging.getLogger("apexauto.eventos")

ObservadorFn = Callable[[str, dict], None]


class PublicadorEventos:
    """Sujeto observable simple: permite suscribir observadores sin conocer sus detalles."""

    def __init__(self) -> None:
        self._observadores: list[ObservadorFn] = []

    def suscribir(self, fn: ObservadorFn) -> None:
        if fn not in self._observadores:
            self._observadores.append(fn)

    def publicar(self, tipo_evento: str, payload: dict) -> None:
        for fn in self._observadores:
            try:
                fn(tipo_evento, payload)
            except Exception as exc:
                logger.warning("Observador falló en %s: %s", tipo_evento, exc)


def observador_auditoria_bd(tipo_evento: str, payload: dict) -> None:
    """Observador 1: persiste un evento de auditoría en PostgreSQL/SQLite."""
    folio = payload.get("folio", "SIN-FOLIO")
    vehiculo = payload.get("vehiculo_nombre") or payload.get("segmento_etiqueta", "")
    plan_b = " [PLAN B]" if payload.get("plan_b") else ""
    EventoAuditoria.objects.create(
        tipo_evento=tipo_evento,
        folio=folio,
        detalle=f"Cotización {folio} registrada para {vehiculo}{plan_b}.",
    )


def observador_log_consola(tipo_evento: str, payload: dict) -> None:
    """Observador 2: deja traza legible en logs del contenedor Docker."""
    logger.info(
        "[OBSERVER] %s | folio=%s | segmento=%s | plan_b=%s",
        tipo_evento,
        payload.get("folio"),
        payload.get("segmento_final"),
        payload.get("plan_b", False),
    )


publicador = PublicadorEventos()
publicador.suscribir(observador_auditoria_bd)
publicador.suscribir(observador_log_consola)
