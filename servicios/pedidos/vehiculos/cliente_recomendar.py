"""Cliente HTTP hacia el microservicio Recomendar con Plan B ante fallo parcial."""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor, TimeoutError as FuturesTimeout

import requests
from django.conf import settings

_EXECUTOR = ThreadPoolExecutor(max_workers=6)


def _plan_b_local(datos: dict, motivo_fallo: str) -> dict:
    """Respaldo determinista cuando servicio-recomendar está apagado o con timeout."""
    presupuesto = int(datos["presupuesto_mxn"])
    pasajeros = int(datos["pasajeros"])
    uso = str(datos["uso_principal"]).lower()
    terreno = str(datos.get("terreno", "ciudad")).lower()

    if (uso == "carga" or terreno == "terraceria") and presupuesto >= 650_000:
        seg, etq = "pickup_trabajo", "Pickup 4x4 de Trabajo & Carga"
    elif pasajeros >= 6 and presupuesto >= 620_000:
        seg, etq = "suv_familiar", "SUV Familiar (5 a 7 Pasajeros)"
    elif presupuesto < 460_000:
        seg, etq = "compacto_urbano", "Compacto Urbano & Estudiantil"
    else:
        seg, etq = "sedan_ejecutivo", "Sedán Ejecutivo / Híbrido"

    return {
        "segmento_final": seg,
        "segmento_etiqueta": etq,
        "segmento_modelo": "plan_b_contingencia",
        "confianza": 0.0,
        "corregido_por_reglas": True,
        "plan_b": True,
        "motor_ia": "plan_b_local",
        "motivo": f"Plan B de contingencia ({motivo_fallo}). Se asignó {etq} por reglas básicas para no detener tu cotización.",
        "aviso_presupuesto": "",
        "vehiculos_sugeridos": [],
    }


def _http_post_recomendar(url: str, payload: dict):
    return requests.post(url, json=payload, timeout=(1.5, 2.5))


def _http_get_salud(url: str):
    return requests.get(url, timeout=(1.0, 1.0))


def pedir_recomendacion(datos: dict) -> dict:
    """Llama por HTTP interno a http://recomendar:8002/recomendar; si cae, aplica Plan B rápido."""
    url = f"{settings.RECOMENDAR_URL}/recomendar"
    payload = {**datos, "incluir_catalogo": False}
    try:
        resp = _EXECUTOR.submit(_http_post_recomendar, url, payload).result(timeout=3.0)
        if resp.status_code == 200:
            data = resp.json()
            data.setdefault("plan_b", False)
            return data
        return _plan_b_local(datos, f"servicio-recomendar devolvió HTTP {resp.status_code}")
    except (requests.RequestException, FuturesTimeout):
        return _plan_b_local(datos, "servicio-recomendar no disponible")


def verificar_servicio_externo(url_salud: str) -> dict:
    """Consulta /salud de otro microservicio con límite estricto (incluyendo DNS en Docker)."""
    try:
        resp = _EXECUTOR.submit(_http_get_salud, url_salud).result(timeout=1.5)
        if resp.status_code == 200:
            return {"estado": "ok", "detalle": resp.json()}
        return {"estado": "degradado", "http": resp.status_code}
    except (requests.RequestException, FuturesTimeout):
        return {"estado": "caido"}
