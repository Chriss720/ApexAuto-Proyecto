# Se construye con contexto en la raíz del repo para garantizar .joblib nativos de Python 3.12
FROM python:3.12-slim
ENV PYTHONUNBUFFERED=1
WORKDIR /app

COPY servicios/recomendar/requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY servicios/recomendar/ .
COPY ia_entrenamiento/vehiculos_recomendador.csv /tmp/ia_entrenamiento/vehiculos_recomendador.csv
COPY ia_entrenamiento/entrenar_recomendador.py /tmp/ia_entrenamiento/entrenar_recomendador.py
RUN mkdir -p /tmp/servicios/recomendar/modelo \
    && python /tmp/ia_entrenamiento/entrenar_recomendador.py \
    && cp /tmp/servicios/recomendar/modelo/*.joblib /app/modelo/ \
    && rm -rf /tmp/ia_entrenamiento /tmp/servicios

EXPOSE 8002
CMD ["gunicorn", "app:app", "--bind", "0.0.0.0:8002", "--workers", "2"]
