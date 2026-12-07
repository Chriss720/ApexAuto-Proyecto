# Informe de Equipo — Análisis de Patrones (Web y Móvil) · Proyecto 3

> **Plantilla lista para completar datos del equipo:** reemplaza los campos entre `[corchetes]` antes de entregar.

- **Materia:** Tópicos Selectos de Tecnologías Web y Móvil
- **Proyecto:** Proyecto 3 — Integración, Aplicación Web y Móvil (`ApexAuto AI`)
- **Repositorio del equipo:** `[URL_DEL_REPOSITORIO_GITHUB]`
- **Integrantes y matrículas:**
  - `[Nombre Integrante 1]` — `[Matrícula 1]`
  - `[Nombre Integrante 2]` — `[Matrícula 2]`
  - `[Nombre Integrante 3]` — `[Matrícula 3]`
  - `[Nombre Integrante 4]` — `[Matrícula 4]`
  - `[Nombre Integrante 5]` — `[Matrícula 5]`
- **Fecha:** `[Fecha de entrega]`

---

## 1. Arquitectura Elegida y Justificación

Elegimos la **Línea 2 de los apuntes: Microservicios con API Gateway** + **PostgreSQL 16** en Docker Compose:

- **`gateway` (Nginx `:8000`):** única puerta pública para Web y Móvil. Sirve la build de Flutter Web en `/` y enruta `/api/vehiculos/*` hacia los 3 microservicios internos sin exponer sus puertos (`8001`, `8002`, `8003`).
- **`pedidos` (Django 5.2 + PostgreSQL 16):** dueño del catálogo de 12 vehículos, usuarios/tokens, cotizaciones con folio `VEH-2026-XXXXXX` y bitácora de auditoría. **No instala** `scikit-learn` ni `pandas`.
- **`recomendar` (Flask + `scikit-learn` + `joblib` + `pandas`):** dueño exclusivo de **IA #1** (`modelo_vehiculos.joblib` y `modelo_vehiculos_rf.joblib`) y de las reglas de negocio. **No usa** Django ni toca PostgreSQL directamente.
- **`asistente` (Flask + `scikit-learn` + `joblib` + Motor RAG):** dueño exclusivo de **IA #2** (`modelo_asistente.joblib`) y del corpus documental (`corpus/*.md`). Consulta datos vivos por HTTP a `pedidos` y delega decisiones de segmento por HTTP a `recomendar`.

**Por qué microservicios aquí:** separar dependencias pesadas de ML (`scikit-learn`/`pandas`) del servicio transaccional (`pedidos`), poder reentrenar y redesplegar una IA sin tocar las cotizaciones, y tolerar **fallos parciales** demostrables en vivo (`docker compose stop recomendar`).

---

## 2. Tabla de Patrones de Diseño (Web / Servidor y Móvil / Flutter)

| Tema (`#orgc40d4ae`) | Lado | ¿Aplica? | Archivo / Módulo exacto en nuestro código | Qué problema evita (contraprueba) |
| :--- | :--- | :--- | :--- | :--- |
| **Strategy (+ Fábrica Simple)** | Servidor (`recomendar`) | Sí | `servicios/recomendar/estrategias.py` (`EstrategiaSegmento`, `crear_estrategia_segmento`) y `servicios/recomendar/reglas.py` (`aplicar_reglas`) | Separa las características, límites de presupuesto/pasajeros y reglas deterministas de cada segmento fuera de la inferencia ML y de las rutas HTTP. Sin esto, `app.py` sería un bloque gigante de `if/elif` imposible de mantener. |
| **Adapter** | Servidor (`recomendar` y `asistente`) | Sí | `servicios/recomendar/adaptador_ml.py` (`recomendar_vehiculo`) y `servicios/asistente/adaptador_asistente.py` (`responder_chat`) | Traduce el JSON de la API al `DataFrame` que exige `scikit-learn` y adapta las probabilidades del `.joblib` + fragmentos RAG a un contrato JSON estable. Sin Adapter, las vistas HTTP manipularían `pandas`, `joblib` y vectores TF-IDF directamente. |
| **Facade (+ Service Layer)** | Servidor (`pedidos`) | Sí | `servicios/pedidos/vehiculos/servicios.py` (`confirmar_cotizacion`) | Ofrece una sola función que orquesta idempotencia, llamada HTTP a `recomendar` (o Plan B), resolución del vehículo en catálogo, transacción atómica (`transaction.atomic`) y disparo del Observer. Mantiene `views.py` delgada. |
| **Repository** | Servidor y Cliente | Sí | `servicios/pedidos/vehiculos/repositorios.py` (`VehiculoRepository`, `CotizacionRepository`) y `app_vehiculos/lib/data/repositories/vehiculos_repository.dart` | Aísla el acceso a PostgreSQL/SQLite en el backend (permite cambiar de motor sin tocar vistas) y aísla a los ViewModels de Flutter respecto al cliente HTTP crudo. |
| **Gateway / BFF** | Red (`gateway`) | **Gateway sí / BFF no** | `gateway/nginx.conf` (`:8000`) | **Gateway** da un punto único de entrada para Web y Android y oculta la red interna Docker (`pedidos:8001`, `recomendar:8002`, `asistente:8003`). **BFF no aplica** porque Flutter Web y Flutter Android consumen exactamente los mismos DTOs JSON; duplicar un BFF sería sobreingeniería. |
| **Observer** | Servidor y Cliente | Sí | `servicios/pedidos/vehiculos/eventos.py` (`PublicadorEventos`, `observador_auditoria_bd`, `observador_log_consola`) y `ChangeNotifier` + `ListenableBuilder` en `app_vehiculos/lib/ui/` | En el backend registra auditoría (`EventoAuditoria`) y trazas en log tras confirmarse la transacción (`transaction.on_commit`) sin acoplar efectos secundarios al flujo principal. En Flutter desacopla los cambios de estado de la reconstrucción de widgets. |
| **Front Controller** | Red y Servidor | Sí | `gateway/nginx.conf`, `servicios/pedidos/plataforma/urls.py` + `vehiculos/urls.py` y rutas de `app.py` en Flask | Centraliza toda petición HTTP en un punto único de entrada, aplica CORS transversal (`plataforma/cors.py`) y despacha al controlador correspondiente. |
| **MVC / MVVM** | Cliente (`app_vehiculos`) | Sí | `lib/data/models/` (Model), `lib/ui/features/*/views/` (View) y `lib/ui/features/*/view_models/` (Controller / ViewModel) | Mantiene la app Flutter como cliente delgado: las pantallas solo renderizan estado y validan formato básico; nunca alojan `.joblib`, reglas de negocio ni el corpus RAG. |

**Patrones complementarios de los apuntes aplicados en código:**
- **Unit of Work (`transaction.atomic`):** `servicios/pedidos/vehiculos/servicios.py` garantiza que la cotización se guarde completa antes de notificar al Observer.
- **Idempotencia (`Idempotency-Key`):** `servicios/pedidos/vehiculos/servicios.py` + `CotizacionSolicitud.clave_idempotencia` evita duplicar folios ante doble clic o reintentos de red.
- **Caché de modelos en RAM (`@lru_cache`):** `adaptador_ml.py`, `adaptador_asistente.py` y `rag_motor.py` cargan los `.joblib` y la matriz TF-IDF una sola vez al iniciar el proceso.

---

## 3. Web vs Móvil (Qué es igual y qué cambia)

| Aspecto | Flutter Web | Flutter Android |
| :--- | :--- | :--- |
| **Código Dart, UI, Modelos, Repositorio y ViewModels** | **Exactamente iguales** | **Exactamente iguales** |
| **Contrato JSON hacia el Gateway** | **Exactamente igual** | **Exactamente igual** |
| **URL Base (`ApiConfig`)** | Mismo origen en Gateway/Azure (`http://localhost:8000` o HTTPS) | `http://10.0.2.2:8000` (emulador) o URL HTTPS en producción |
| **Empaquetado** | `flutter build web --release` → contenedor `front-web` (Nginx) | `flutter build apk --release` → instalable `.apk` |
| **Restricciones de plataforma** | CORS (resuelto en middleware / mismo origen detrás del Gateway) | Permiso `INTERNET` y `usesCleartextTraffic="true"` en `AndroidManifest.xml` para HTTP local |

---

## 4. Las Dos IAs y el Corpus RAG

1. **IA #1 — Recomendador (`ia_entrenamiento/entrenar_recomendador.py`):**
   - Dataset: `vehiculos_recomendador.csv` (5,000 registros balanceados en 5 segmentos).
   - Modelos comparados: `DecisionTreeClassifier` (`modelo_vehiculos.joblib`, **95.20%** exactitud) y `RandomForestClassifier` (`modelo_vehiculos_rf.joblib`, **97.60%** exactitud).
   - **Caso de corrección por reglas:** entrada `$580,000 MXN`, `5 pasajeros`, uso `carga`, terreno `terraceria`, prioridad `potencia`. El árbol entrenado con umbrales históricos predice `pickup_trabajo`, pero `reglas.py` aplica el precio vigente 2026 (`$650,000 MXN` mínimo para pickup 4x4), activa `corregido_por_reglas: true` y redirige a `compacto_urbano` con aviso financiero transparente.
2. **IA #2 — Asistente Conversacional + Motor RAG (`ia_entrenamiento/entrenar_asistente.py` + `servicios/asistente/rag_motor.py`):**
   - Dataset de intenciones: `preguntas_comprador.csv` (250 frases balanceadas en 8 intenciones: `saludo`, `recomendar_vehiculo`, `buscar_catalogo`, `consultar_folio`, `explicar_recomendacion`, `financiamiento`, `politicas_garantia`, `no_se`; **82.54%** exactitud en test estratificado).
   - Corpus RAG (`corpus/`): 6 documentos públicos verificados (CONDUSEF, PROFECO/NOM-160-SCFI-2014, CONUEE/INECC, guía de segmentos, políticas de agencia y FAQ) partidos por sección Markdown (`##`), indexados con TF-IDF y similitud coseno.
   - **Por qué no inventa decisiones:** ante consultas de folio llama a `servicio-pedidos`; ante consultas de recomendación delega en `servicio-recomendar`; ante dudas normativas cita el archivo exacto del corpus en `fuentes_rag`.

---

## 5. Prueba de Fallo Parcial y CI/CD

- **Prueba de apagado (`docker compose stop recomendar`):** `servicio-pedidos` detecta `ConnectionError`/`Timeout`, activa `_plan_b_local()` y registra el folio con `plan_b: true` sin caer; `servicio-asistente` mantiene activas las consultas RAG y de folios, e informa con transparencia que el recomendador está fuera de servicio sin inventar un segmento.
- **CI/CD (`.github/workflows/ci-cd.yml`):** automatiza reentrenamiento verificable de ambos `.joblib`, pruebas unitarias de los 3 microservicios, `flutter analyze`, `flutter test`, artefacto `apexauto-web` y generación del instalable `app-release.apk` (adjunto al Release en tags `v*`).
