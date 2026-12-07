"""Microservicio Asistente (IA #2): Flask + Clasificador .joblib + Motor RAG sobre corpus/."""

from __future__ import annotations

import socket

from flask import Flask, jsonify, request

from adaptador_asistente import cargar_modelo_asistente, responder_chat
from rag_motor import buscar_en_corpus, contar_chunks

app = Flask(__name__)
COPIA = socket.gethostname()


@app.after_request
def _cors(resp):
    resp.headers["Access-Control-Allow-Origin"] = "*"
    resp.headers["Access-Control-Allow-Methods"] = "GET, POST, OPTIONS"
    resp.headers["Access-Control-Allow-Headers"] = "Content-Type, Authorization, Accept"
    return resp


@app.route("/salud", methods=["GET"])
def salud():
    return jsonify({
        "servicio": "asistente",
        "estado": "ok",
        "modelo_cargado": cargar_modelo_asistente() is not None,
        "chunks_rag": contar_chunks(),
        "atendido_por": COPIA,
    })


@app.route("/corpus/buscar", methods=["GET"])
def buscar_corpus():
    q = request.args.get("q", "").strip()
    if not q:
        return jsonify({"error": "Envía el parámetro ?q=..."}), 400
    resultados = buscar_en_corpus(q, top_k=3)
    return jsonify({"consulta": q, "total": len(resultados), "chunks": resultados})


@app.route("/asistente", methods=["POST", "OPTIONS"])
@app.route("/asistente/", methods=["POST", "OPTIONS"])
def asistente():
    if request.method == "OPTIONS":
        return "", 200

    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"error": "El cuerpo debe ser un JSON válido."}), 400

    mensaje = str(data.get("mensaje") or data.get("texto") or "").strip()
    contexto = data.get("contexto")
    if not isinstance(contexto, dict):
        contexto = {}

    salida = responder_chat(mensaje, contexto=contexto)
    return jsonify({**salida, "atendido_por": COPIA})


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8003)
