"""Microservicio Recomendar (IA #1): Flask + scikit-learn (.joblib) + Strategy/Reglas."""

from __future__ import annotations

import socket

from flask import Flask, jsonify, request

from adaptador_ml import cargar_modelo, recomendar_vehiculo
from estrategias import ESTRATEGIAS

app = Flask(__name__)
COPIA = socket.gethostname()

USOS_VALIDOS = {"escuela", "trabajo", "viajes", "ciudad", "familia", "carga"}
COMBUSTIBLES_VALIDOS = {"gasolina", "hibrido", "electrico", "indiferente"}
TERRENOS_VALIDOS = {"ciudad", "carretera", "mixto", "terraceria"}
PRIORIDADES_VALIDAS = {"ahorro", "espacio", "potencia", "tecnologia"}


@app.after_request
def _cors(resp):
    resp.headers["Access-Control-Allow-Origin"] = "*"
    resp.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    resp.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization, Accept"
    return resp


def _validar_entrada(data: dict) -> tuple[dict | None, str | None]:
    try:
        presupuesto = int(float(data.get("presupuesto_mxn")))
        pasajeros = int(float(data.get("pasajeros", 5)))
    except (TypeError, ValueError):
        return None, "presupuesto_mxn y pasajeros deben ser valores numéricos válidos."

    if presupuesto < 150_000 or presupuesto > 15_000_000:
        return None, "El presupuesto debe ubicarse entre $150,000 y $15,000,000 MXN."
    if pasajeros < 2 or pasajeros > 8:
        return None, "El número de pasajeros debe estar entre 2 y 8."

    uso = str(data.get("uso_principal", "ciudad")).strip().lower()
    if uso not in USOS_VALIDOS:
        return None, f"uso_principal inválido. Permitidos: {', '.join(sorted(USOS_VALIDOS))}"

    combustible = str(data.get("combustible_preferido", "indiferente")).strip().lower()
    if combustible not in COMBUSTIBLES_VALIDOS:
        combustible = "indiferente"

    terreno = str(data.get("terreno", "ciudad")).strip().lower()
    if terreno not in TERRENOS_VALIDOS:
        terreno = "ciudad"

    prioridad = str(data.get("prioridad", "ahorro")).strip().lower()
    if prioridad not in PRIORIDADES_VALIDAS:
        prioridad = "ahorro"

    return {
        "presupuesto_mxn": presupuesto,
        "pasajeros": pasajeros,
        "uso_principal": uso,
        "combustible_preferido": combustible,
        "terreno": terreno,
        "prioridad": prioridad,
    }, None


@app.route("/salud", methods=["GET"])
def salud():
    modelo, archivo = cargar_modelo("arbol")
    return jsonify({
        "servicio": "recomendar",
        "estado": "ok",
        "modelo_cargado": modelo is not None,
        "archivo_modelo": archivo,
        "atendido_por": COPIA,
    })


@app.route("/estrategias", methods=["GET"])
def listar_estrategias():
    return jsonify({
        "total": len(ESTRATEGIAS),
        "estrategias": [e.to_dict() for e in ESTRATEGIAS.values()],
    })


@app.route("/recomendar", methods=["POST", "OPTIONS"])
@app.route("/recomendar/", methods=["POST", "OPTIONS"])
def recomendar():
    if request.method == "OPTIONS":
        return "", 200

    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"error": "El cuerpo debe ser un JSON válido."}), 400

    normalizado, error = _validar_entrada(data)
    if error:
        return jsonify({"error": error}), 400

    clave_modelo = str(data.get("modelo", "arbol")).strip().lower()
    incluir_catalogo = bool(data.get("incluir_catalogo", True))

    resultado = recomendar_vehiculo(
        normalizado,
        clave_modelo=clave_modelo,
        incluir_catalogo=incluir_catalogo,
    )
    return jsonify({"entrada": normalizado, **resultado, "atendido_por": COPIA})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8002)
