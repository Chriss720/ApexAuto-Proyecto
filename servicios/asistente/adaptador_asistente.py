"""Patrón Adapter del microservicio Asistente (IA #2 .joblib + RAG + HTTP a Pedidos/Recomendar)."""

from __future__ import annotations

import os
import re
from functools import lru_cache
from pathlib import Path

import joblib
import requests

from rag_motor import buscar_en_corpus

RUTA_MODELO = Path(__file__).resolve().parent / "modelo" / "modelo_asistente.joblib"
PEDIDOS_URL = os.environ.get("PEDIDOS_URL", "http://pedidos:8001").rstrip("/")
RECOMENDAR_URL = os.environ.get("RECOMENDAR_URL", "http://recomendar:8002").rstrip("/")

MILLONES_RE = re.compile(r"(\d+(?:[.,]\d+)?)\s*(?:millon(?:es)?|mdp|m)\b", re.I)
MIL_RE = re.compile(r"\$?\s*(\d{2,4}(?:[.,]\d+)?)\s*(?:mil|k)\b", re.I)
PESOS_RE = re.compile(r"\$?\s*(\d{1,3}(?:[.,]\d{3})+|\d{6,7})\b")
FOLIO_RE = re.compile(r"\b(VEH-\d{4}-[A-Z0-9]{4,10})\b", re.I)


def normalizar_texto(texto: str) -> str:
    s = (texto or "").lower()
    for a, b in (("á", "a"), ("é", "e"), ("í", "i"), ("ó", "o"), ("ú", "u")):
        s = s.replace(a, b)
    return s


@lru_cache(maxsize=1)
def cargar_modelo_asistente():
    if not RUTA_MODELO.exists():
        return None
    try:
        return joblib.load(RUTA_MODELO)
    except Exception:
        return None


def predecir_intencion(texto: str) -> tuple[str, float, str]:
    modelo = cargar_modelo_asistente()
    if modelo is None:
        return "recomendar_vehiculo", 0.5, "respaldo"
    norm = re.sub(r"\bveh-\d{4}-[a-z0-9]{4,10}\b", " token_folio ", normalizar_texto(texto))
    probs = modelo.predict_proba([norm])[0]
    idx = int(probs.argmax())
    return str(modelo.classes_[idx]), round(float(probs[idx]), 4), "modelo_asistente.joblib"


def extraer_criterios(texto: str, previo: dict | None = None) -> dict:
    ctx = dict(previo or {})
    norm = normalizar_texto(texto)

    m_folio = FOLIO_RE.search(texto or "")
    if m_folio:
        ctx["folio"] = m_folio.group(1).upper()

    m_mill = MILLONES_RE.search(norm)
    m_mil = MIL_RE.search(norm)
    m_num = PESOS_RE.search(norm)
    if m_mill:
        ctx["presupuesto_mxn"] = int(float(m_mill.group(1).replace(",", ".")) * 1_000_000)
    elif m_mil:
        ctx["presupuesto_mxn"] = int(float(m_mil.group(1).replace(",", ".")) * 1_000)
    elif m_num:
        digits = re.sub(r"[^\d]", "", m_num.group(1))
        if digits and int(digits) >= 100_000:
            ctx["presupuesto_mxn"] = int(digits)

    m_pax = re.search(
        r"\b(?:para\s+|somos\s+)?([1-9])\s*(?:pasajeros?|personas?|ocupantes?|plazas?|integrantes?|en\s+(?:la\s+)?familia)\b",
        norm,
    )
    if m_pax:
        ctx["pasajeros"] = max(2, min(7, int(m_pax.group(1))))
    elif any(k in norm for k in ("en pareja", "solo yo", "soltero", "dos plazas", "biplaza")):
        ctx["pasajeros"] = 2

    if any(k in norm for k in ("escuela", "universidad", "uni", "campus", "estudiante", "estudiar")):
        ctx["uso_principal"] = "escuela"
    elif any(k in norm for k in ("carga", "herramienta", "obra", "mercancia", "terraceria", "campo")):
        ctx["uso_principal"] = "carga"
    elif any(k in norm for k in ("trabajo", "oficina", "negocio", "chamba", "ejecutivo")):
        ctx["uso_principal"] = "trabajo"
    elif any(k in norm for k in ("viaje", "viajar", "carretera", "autopista", "vacaciones")):
        ctx["uso_principal"] = "viajes"
    elif any(k in norm for k in ("familia", "hijos", "esposa", "familiar")):
        ctx["uso_principal"] = "familia"
    elif any(k in norm for k in ("ciudad", "diario", "uber", "trafico")):
        ctx["uso_principal"] = "ciudad"

    if any(k in norm for k in ("terraceria", "campo", "brecha", "lodo", "monte")):
        ctx["terreno"] = "terraceria"
    elif any(k in norm for k in ("carretera", "autopista", "viaje largo")):
        ctx["terreno"] = "carretera"
    elif "mixto" in norm:
        ctx["terreno"] = "mixto"

    if any(k in norm for k in ("electrico", "ev", "sin gasolina", "enchufable", "cero emisiones")):
        ctx["combustible_preferido"] = "electrico"
    elif any(k in norm for k in ("hibrido", "ahorrar gasolina")):
        ctx["combustible_preferido"] = "hibrido"
    elif "gasolina" in norm:
        ctx["combustible_preferido"] = "gasolina"

    if any(k in norm for k in ("ahorro", "economico", "barato", "rendidor")):
        ctx["prioridad"] = "ahorro"
    elif any(k in norm for k in ("espacio", "cajuela", "amplio", "grande", "filas")):
        ctx["prioridad"] = "espacio"
    elif any(k in norm for k in ("rapido", "potencia", "deportivo", "veloz", "turbo")):
        ctx["prioridad"] = "potencia"
    elif any(k in norm for k in ("tecnologia", "pantalla", "asistencias", "moderno")):
        ctx["prioridad"] = "tecnologia"

    return ctx


def _http_consultar_folio(folio: str) -> tuple[dict | None, str | None]:
    try:
        r = requests.get(f"{PEDIDOS_URL}/api/vehiculos/solicitudes/{folio}/", timeout=(1.2, 2.5))
        if r.status_code == 200:
            return r.json(), None
        if r.status_code == 404:
            return None, "no_encontrado"
        return None, "error_servicio"
    except requests.RequestException:
        return None, "servicio_caido"


def _http_buscar_catalogo(consulta: str) -> tuple[list[dict], bool]:
    """Busca vehículos vivos en el microservicio Pedidos por HTTP."""
    try:
        r = requests.get(f"{PEDIDOS_URL}/api/vehiculos/catalogo/", timeout=(1.2, 2.5))
        if r.status_code != 200:
            return [], False
        todos = r.json().get("items", [])
    except requests.RequestException:
        return [], False

    tokens = [t for t in normalizar_texto(consulta).split() if len(t) >= 3]
    filtrados = []
    for v in todos:
        blob = normalizar_texto(
            f"{v.get('marca', '')} {v.get('modelo', '')} {v.get('tipo', '')} {v.get('combustible', '')}"
        )
        if any(tok in blob for tok in tokens):
            filtrados.append(v)
    return (filtrados or todos)[:4], True


def _http_pedir_recomendacion(payload: dict) -> tuple[dict | None, bool]:
    try:
        r = requests.post(f"{RECOMENDAR_URL}/recomendar", json=payload, timeout=(1.2, 2.5))
        if r.status_code == 200:
            return r.json(), True
    except requests.RequestException:
        pass
    return None, False


def responder_chat(texto: str, contexto: dict | None = None) -> dict:
    """Flujo: clasificar intención (.joblib) -> RAG / HTTP Pedidos / HTTP Recomendar -> Adapter JSON."""
    limpio = (texto or "").strip()
    if not limpio:
        return {
            "intencion": "saludo",
            "confianza_intencion": 1.0,
            "respuesta": (
                "Hola, soy tu asesor automotriz ApexAuto AI. Puedo recomendarte un vehículo según "
                "presupuesto, uso y pasajeros, consultar tu folio VEH-2026-... o responder dudas "
                "de financiamiento (CONDUSEF) y garantías (PROFECO NOM-160)."
            ),
            "contexto": contexto or {},
            "vehiculos_sugeridos": [],
            "fuentes_rag": [],
            "motor_asistente": "modelo_asistente.joblib",
        }

    criterios = extraer_criterios(limpio, previo=contexto)
    intencion, confianza_int, motor_bot = predecir_intencion(limpio)
    norm_msg = normalizar_texto(limpio)

    # Pregunta directa sobre un vehículo específico desde la pantalla de detalle
    if "me interesa el" in norm_msg or "para que tipo de uso" in norm_msg:
        encontrados, ok = _http_buscar_catalogo(limpio)
        if ok and encontrados:
            v = encontrados[0]
            return {
                "intencion": "buscar_catalogo",
                "confianza_intencion": 0.95,
                "respuesta": (
                    f"El {v['marca']} {v['modelo']} ({v['tipo']}, ${v['precio_mxn']:,} MXN) "
                    f"está pensado idealmente para: {v['usos_ideales']}. "
                    f"Tiene capacidad para {v['pasajeros']} pasajeros, motor {v['motor']} "
                    f"y rendimiento/autonomía de {v['rendimiento']}."
                ),
                "contexto": criterios,
                "vehiculos_sugeridos": encontrados[:2],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }

    # Priorizar folio o criterios explícitos de compra sin contradecir al clasificador
    criterios_en_turno = extraer_criterios(limpio)
    tiene_criterios_nuevos = any(
        k in criterios_en_turno
        for k in ("presupuesto_mxn", "uso_principal", "pasajeros", "combustible_preferido")
    )
    if criterios_en_turno.get("folio"):
        intencion = "consultar_folio"
    elif tiene_criterios_nuevos and intencion in {"no_se", "saludo", "buscar_catalogo"}:
        intencion = "recomendar_vehiculo"

    # 1. Consulta de folio (dato vivo -> HTTP a servicio-pedidos)
    if intencion == "consultar_folio":
        folio = criterios.get("folio")
        if not folio:
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": "Compárteme tu folio (por ejemplo VEH-2026-A1B2C3) para consultarlo en el servicio de Pedidos.",
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }
        cot, err = _http_consultar_folio(folio)
        if err == "servicio_caido":
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": "El servicio de Pedidos no responde en este momento. Intenta de nuevo en unos segundos; no invento estados de folios.",
                "folio": folio,
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }
        if not cot:
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": f"No encontré ninguna cotización registrada con el folio {folio}.",
                "folio": folio,
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }
        return {
            "intencion": intencion,
            "confianza_intencion": confianza_int,
            "respuesta": (
                f"Tu folio {folio} está en estado '{cot.get('estado', 'cotizado').upper()}' "
                f"para el vehículo {cot.get('vehiculo_nombre') or cot.get('segmento_etiqueta')} "
                f"(presupuesto ${cot.get('presupuesto_mxn', 0):,} MXN)."
            ),
            "folio": folio,
            "cotizacion": cot,
            "contexto": criterios,
            "vehiculos_sugeridos": [],
            "fuentes_rag": [],
            "motor_asistente": motor_bot,
        }

    # 2. Saludo
    if intencion == "saludo":
        return {
            "intencion": intencion,
            "confianza_intencion": confianza_int,
            "respuesta": (
                "¡Bienvenido a ApexAuto AI! Puedo ayudarte a:\n"
                "• Recomendar un vehículo (dime presupuesto, uso y pasajeros)\n"
                "• Consultar políticas de crédito (CONDUSEF), garantías (PROFECO NOM-160) o rendimiento\n"
                "• Rastrear tu folio VEH-2026-..."
            ),
            "contexto": criterios,
            "vehiculos_sugeridos": [],
            "fuentes_rag": [],
            "motor_asistente": motor_bot,
        }

    # 3. Consultas documentales con RAG real (financiamiento, políticas/garantías, "¿por qué me salió X?")
    if intencion in {"financiamiento", "politicas_garantia", "explicar_recomendacion"}:
        chunks = buscar_en_corpus(limpio, top_k=2)
        if chunks:
            principal = chunks[0]
            partes = [f"{principal['seccion']}: {principal['contenido']}"]
            if len(chunks) > 1 and chunks[1]["score"] >= 0.14:
                sec = chunks[1]
                partes.append(f"\nAdemás ({sec['seccion']}): {sec['contenido']}")
            respuesta = "\n".join(partes)
        else:
            respuesta = (
                "No encontré una política exacta en nuestro corpus documental para esa pregunta. "
                "Puedes consultarme sobre enganche y CAT (CONDUSEF), garantías (PROFECO NOM-160), "
                "eficiencia energética o cómo decide el recomendador."
            )
        return {
            "intencion": intencion,
            "confianza_intencion": confianza_int,
            "respuesta": respuesta,
            "contexto": criterios,
            "vehiculos_sugeridos": [],
            "fuentes_rag": [
                {
                    "archivo": c["archivo"],
                    "seccion": c["seccion"],
                    "fuente": c["fuente"],
                    "score": c["score"],
                }
                for c in chunks
            ],
            "motor_asistente": f"{motor_bot} + RAG",
        }

    # 4. Catálogo vivo (HTTP a servicio-pedidos)
    if intencion == "buscar_catalogo":
        items, ok = _http_buscar_catalogo(limpio)
        if not ok:
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": "El catálogo en el microservicio de Pedidos no está disponible temporalmente.",
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }
        resumen = ", ".join(f"{v['marca']} {v['modelo']} (${v['precio_mxn']:,})" for v in items[:3])
        return {
            "intencion": intencion,
            "confianza_intencion": confianza_int,
            "respuesta": f"En nuestro catálogo actual contamos con: {resumen}. Toca cualquier tarjeta para ver su ficha completa.",
            "contexto": criterios,
            "vehiculos_sugeridos": items[:3],
            "fuentes_rag": [],
            "motor_asistente": motor_bot,
        }

    # 5. Recomendación delegada al microservicio Recomendar (IA #1)
    if intencion == "recomendar_vehiculo":
        faltantes: list[str] = []
        if "presupuesto_mxn" not in criterios:
            faltantes.append("tu presupuesto aproximado (por ejemplo $450,000 MXN)")
        if "uso_principal" not in criterios:
            faltantes.append("para qué lo usarás (escuela, trabajo, viajes, familia o carga)")
        if "pasajeros" not in criterios:
            faltantes.append("cuántos pasajeros viajarán habitualmente")

        if "presupuesto_mxn" not in criterios or len(faltantes) >= 2:
            capturados = []
            if "presupuesto_mxn" in criterios:
                capturados.append(f"presupuesto ${criterios['presupuesto_mxn']:,} MXN")
            if "uso_principal" in criterios:
                capturados.append(f"uso: {criterios['uso_principal']}")
            if "pasajeros" in criterios:
                capturados.append(f"{criterios['pasajeros']} pasajeros")
            prefix = f"Entendido ({', '.join(capturados)}). " if capturados else ""
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": (
                    f"{prefix}Para pedir la evaluación al recomendador IA, "
                    f"solo me falta saber: {', '.join(faltantes)}."
                ),
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }

        payload = {
            "presupuesto_mxn": criterios["presupuesto_mxn"],
            "pasajeros": criterios.get("pasajeros", 5),
            "uso_principal": criterios.get("uso_principal", "ciudad"),
            "combustible_preferido": criterios.get("combustible_preferido", "indiferente"),
            "terreno": criterios.get("terreno", "ciudad"),
            "prioridad": criterios.get("prioridad", "ahorro"),
            "incluir_catalogo": True,
        }
        rec, ok = _http_pedir_recomendacion(payload)
        if not ok or rec is None:
            return {
                "intencion": intencion,
                "confianza_intencion": confianza_int,
                "respuesta": (
                    "El microservicio Recomendador (IA #1) está temporalmente fuera de servicio. "
                    "Por política no invento recomendaciones desde el chat; puedes explorar el Catálogo "
                    "o registrar tu cotización en Pedidos (con Plan B automático)."
                ),
                "contexto": criterios,
                "vehiculos_sugeridos": [],
                "fuentes_rag": [],
                "motor_asistente": motor_bot,
            }

        sugeridos = rec.get("vehiculos_sugeridos", [])
        top = sugeridos[0] if sugeridos else None
        aviso = f" ({rec['aviso_presupuesto']})" if rec.get("aviso_presupuesto") else ""
        if top:
            respuesta = (
                f"Con tu presupuesto de ${payload['presupuesto_mxn']:,} MXN, uso '{payload['uso_principal']}' "
                f"y {payload['pasajeros']} pasajeros, el microservicio Recomendador sugiere "
                f"{rec['segmento_etiqueta']} (confianza {round(rec['confianza'] * 100)}%).{aviso}\n\n"
                f"Mejor opción en catálogo: {top['marca']} {top['modelo']} "
                f"(${top['precio_mxn']:,} MXN · {top['motor']} · {top['rendimiento']})."
            )
        else:
            respuesta = f"Segmento sugerido: {rec['segmento_etiqueta']}. {rec['motivo']}"

        return {
            "intencion": intencion,
            "confianza_intencion": confianza_int,
            "respuesta": respuesta,
            "contexto": criterios,
            "recomendacion": rec,
            "vehiculos_sugeridos": sugeridos,
            "fuentes_rag": [],
            "motor_asistente": f"{motor_bot} -> servicio-recomendar",
        }

    # 6. Fuera de dominio (no alucinar)
    return {
        "intencion": intencion,
        "confianza_intencion": confianza_int,
        "respuesta": (
            "Eso sale de mi especialidad automotriz. Puedo recomendarte un vehículo según tu "
            "presupuesto y uso, resolver dudas de crédito CONDUSEF o garantías PROFECO, "
            "mostrar el catálogo o consultar tu folio VEH-2026-..."
        ),
        "contexto": criterios,
        "vehiculos_sugeridos": [],
        "fuentes_rag": [],
        "motor_asistente": motor_bot,
    }
