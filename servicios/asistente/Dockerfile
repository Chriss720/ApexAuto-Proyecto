# Se construye con contexto en la raíz del repo para incluir corpus/ y .joblib nativo de Python 3.12
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1
WORKDIR /app

COPY servicios/asistente/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY servicios/asistente/ .
COPY corpus/ ./corpus/
COPY ia_entrenamiento/preguntas_comprador.csv /tmp/ia_entrenamiento/preguntas_comprador.csv
COPY ia_entrenamiento/entrenar_asistente.py /tmp/ia_entrenamiento/entrenar_asistente.py
RUN pip install --no-cache-dir pandas \
    && mkdir -p /tmp/servicios/asistente/modelo \
    && python /tmp/ia_entrenamiento/entrenar_asistente.py \
    && cp /tmp/servicios/asistente/modelo/*.joblib /app/modelo/ \
    && rm -rf /tmp/ia_entrenamiento /tmp/servicios

EXPOSE 8003
CMD ["gunicorn", "app:app", "--bind", "0.0.0.0:8003", "--workers", "2"]
