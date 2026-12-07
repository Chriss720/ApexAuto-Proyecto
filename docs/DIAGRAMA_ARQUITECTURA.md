# Diagrama de Arquitectura — ApexAuto AI (Proyecto 3)

## 1. Arquitectura de Microservicios con API Gateway

```mermaid
flowchart TD
    Web["Flutter Web\n(Chrome / servido por Gateway)"]
    Android["Flutter Android\n(Emulador 10.0.2.2 / APK)"]

    Web -->|"HTTP / JSON\n1 sola URL (:8000)"| GW
    Android -->|"HTTP / JSON\n1 sola URL (:8000)"| GW

    GW["API Gateway — Nginx (:8000)\ngateway/nginx.conf\nDNS dinámico Docker 127.0.0.11"]

    GW -->|"/"| Front["front-web\nNginx estático (build/web)"]
    GW -->|"/api/vehiculos/catalogo\n/auth /solicitudes /salud /eventos"| Pedidos["servicio-pedidos (Django :8001)\nRepository · Facade · UoW\nIdempotencia · Observer · Plan B"]
    GW -->|"/api/vehiculos/recomendar\n/estrategias"| Recomendar["servicio-recomendar (Flask :8002)\nIA #1 (.joblib Árbol + RF)\nStrategy · Factory · Adapter · Reglas"]
    GW -->|"/api/vehiculos/asistente\n/corpus/buscar"| Asistente["servicio-asistente (Flask :8003)\nIA #2 (.joblib Intenciones)\nMotor RAG (corpus/*.md)"]

    Pedidos -->|"ORM Django"| PG[("PostgreSQL 16\nRed privada Docker\n(SQLite en local)")]
    Pedidos -->|"HTTP POST /recomendar\n(si cae -> Plan B)"| Recomendar
    Recomendar -->|"HTTP GET /catalogo\n(enriquece sugeridos)"| Pedidos
    Asistente -->|"HTTP GET /catalogo y /solicitudes/<folio>"| Pedidos
    Asistente -->|"HTTP POST /recomendar\n(no inventa segmento)"| Recomendar
    Asistente -->|"TF-IDF + similitud coseno"| Corpus[("Corpus RAG\n6 documentos .md\nCONDUSEF · PROFECO · CONUEE")]
```

---

## 2. Separación de Caminos del Asistente (RAG vs Dato Vivo vs Recomendador)

```text
1) Chat -> Gateway -> servicio-asistente (/asistente)
   ├── Intención: financiamiento / politicas_garantia / explicar_recomendacion
   │     └── Motor RAG (rag_motor.py) -> recupera chunks de /app/corpus/*.md -> cita fuente
   ├── Intención: consultar_folio / buscar_catalogo
   │     └── HTTP interno -> servicio-pedidos (:8001) -> dato vivo en PostgreSQL
   └── Intención: recomendar_vehiculo (con presupuesto, uso y pasajeros)
         └── HTTP interno -> servicio-recomendar (:8002) -> IA #1 (.joblib) + reglas.py
```

| Pieza | ¿La ve Flutter? | ¿Se llama por API? | Si falla, ¿qué ve el comprador? |
| :--- | :--- | :--- | :--- |
| Corpus / chunks (`corpus/*.md`) | No (solo en `servicio-asistente`) | Indirectamente vía `/api/vehiculos/asistente/` | Mensaje claro de sin resultado documental, sin alucinar |
| Modelo intenciones (`modelo_asistente.joblib`) | No | Vía Gateway → `servicio-asistente` | Error controlado en el chat; catálogo, recomendador y folios siguen vivos |
| Modelo recomendador (`modelo_vehiculos.joblib`) | No | Vía Gateway → `servicio-recomendar` | En cotizaciones `pedidos` activa **Plan B** (`plan_b: true`); catálogo y folios siguen vivos |
| Folios y catálogo (PostgreSQL 16) | No (solo JSON) | Vía Gateway → `servicio-pedidos` | Error de red amigable con botón de reintentar |
