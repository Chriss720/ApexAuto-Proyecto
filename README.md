# Proyecto 3 — ApexAuto AI (Microservicios + 2 IAs + RAG + Flutter Web y Móvil)

Sistema integrado de **venta y recomendación inteligente de vehículos** alineado a la sección **Proyecto 3 — Equipo** de la materia *Tópicos Selectos de Tecnologías Web y Móvil* (TecNM / ITM).

- **Arquitectura elegida:** Línea 2 — **Microservicios independientes con API Gateway Nginx (`:8000`)** y **PostgreSQL 16** en Docker Compose.
- **Cliente multiplataforma:** Un mismo código **Flutter** (`app_vehiculos/`) empaquetado para **Web** (servido detrás del Gateway) y **Android** (emulador / `.apk`).
- **Dos IAs entrenadas offline + RAG real:**
  - **IA #1 (`servicio-recomendar`):** Árbol de Decisión (`modelo_vehiculos.joblib`, 95.2%) y Random Forest (`modelo_vehiculos_rf.joblib`, 97.6%) + reglas deterministas (`Strategy`).
  - **IA #2 (`servicio-asistente`):** Clasificador de 8 intenciones (`modelo_asistente.joblib`, TF-IDF + LogisticRegression) + **Motor RAG real** sobre 6 documentos verificados en `corpus/` (CONDUSEF, PROFECO NOM-160-SCFI-2014, CONUEE/INECC y políticas de agencia).

---

## 1. Arquitectura en una vista

```text
  [Flutter Web (Chrome / Nginx)]    [Flutter Android (Emulador / APK)]
                 \                              /
                  \  HTTP / JSON (1 sola URL)  /
                   v                          v
            ┌──────────────────────────────────────┐
            │     GATEWAY NGINX (puerto :8000)     │  <-- Única puerta pública
            └───┬──────────────┬──────────────┬────┘
                │ /api/...     │ /recomendar  │ /asistente
                v              v              v
       ┌────────────────┐ ┌──────────────┐ ┌─────────────────────┐
       │   pedidos      │ │  recomendar  │ │      asistente      │
       │ Django :8001   │ │ Flask :8002  │ │    Flask :8003      │
       │ Catálogo, Auth │ │ IA #1 .joblib│ │ IA #2 .joblib + RAG │
       │ Folios, UoW,   │ │ Strategy +   │ │ corpus/*.md         │
       │ Observer,PlanB │ │ Reglas       │ │ HTTP -> pedidos/rec │
       └───────┬────────┘ └──────────────┘ └─────────────────────┘
               │
               v
       ┌────────────────┐
       │ PostgreSQL 16  │  (Red privada Docker; SQLite en desarrollo local)
       └────────────────┘
```

> Flutter **nunca** llama a puertos internos (`8001`, `8002`, `8003`) ni carga modelos `.joblib` ni el corpus RAG. Todo entra por el Gateway (`:8000`).

---

## 2. Estructura del Repositorio

```text
ApexAuto-Proyecto3/
├── docker-compose.yml              # PostgreSQL 16 + migrar + pedidos + recomendar + asistente + front-web + gateway
├── .env.example                    # Variables de entorno de referencia
├── gateway/nginx.conf              # API Gateway / Front Controller de borde con DNS dinámico Docker
├── corpus/                         # Corpus RAG público (CONDUSEF, PROFECO NOM-160, CONUEE, políticas, FAQ)
├── ia_entrenamiento/               # Datasets CSV, scripts de entrenamiento offline y pruebas CLI
│   ├── generar_dataset_vehiculos.py
│   ├── entrenar_recomendador.py    # Árbol de Decisión + Random Forest -> .joblib
│   ├── usar_modelo.py              # Demuestra casos y corrección por reglas
│   ├── probar_modelo.py            # CLI interactivo IA #1
│   ├── preguntas_comprador.csv     # 250 ejemplos balanceados en 8 intenciones
│   ├── entrenar_asistente.py       # TF-IDF + LogisticRegression -> .joblib
│   └── probar_asistente.py         # CLI de verificación IA #2
├── servicios/
│   ├── pedidos/                    # Microservicio Django + PostgreSQL (Repository, Facade, UoW, Idempotencia, Observer, Plan B)
│   ├── recomendar/                 # Microservicio Flask + IA #1 (Strategy, Factory, Adapter, Reglas)
│   └── asistente/                  # Microservicio Flask + IA #2 (Adapter, Motor RAG TF-IDF coseno)
├── app_vehiculos/                  # App Flutter Web + Android (MVVM/MVC + estética ApexAuto oscura/carmesí)
├── .github/workflows/ci-cd.yml     # CI/CD: tests de microservicios + .joblib + Flutter Web + Android APK
└── docs/
    ├── DIAGRAMA_ARQUITECTURA.md
    ├── INFORME_EQUIPO_PATRONES.md
    ├── INFORME_INDIVIDUAL_PLANTILLA.md
    ├── GUIA_ESTUDIO_DEFENSA.md
    └── GUIA_DESPLIEGUE_AZURE.md
```

---

## 3. Ejecución Rápida con Docker Compose (Recomendada)

```powershell
docker compose up --build
```

Una vez levantado:
- **Aplicación Flutter Web (detrás del Gateway):** `http://localhost:8000`
- **Salud de los 3 microservicios:** `http://localhost:8000/api/vehiculos/salud/`
- **Catálogo en PostgreSQL:** `http://localhost:8000/api/vehiculos/catalogo/`
- **Búsqueda directa en Corpus RAG:** `http://localhost:8000/api/vehiculos/corpus/buscar?q=garantia+taller`

### Demostración en vivo de fallo parcial (requisito de Proyecto 3)

1. Apaga solo el microservicio de recomendación:
   ```powershell
   docker compose stop recomendar
   ```
2. Comprueba en `http://localhost:8000/api/vehiculos/salud/` que `pedidos` y `asistente` siguen en `ok` mientras `recomendar` marca `caido`.
3. En la app Flutter, el catálogo, los folios y las consultas RAG del chatbot siguen respondiendo con normalidad, y al registrar una cotización en **Recomendar → Confirmar cotización y folio**, `pedidos` responde `201 Created` activando **`plan_b: true`** (`PLAN B (CONTINGENCIA)`).
4. Vuelve a encenderlo:
   ```powershell
   docker compose start recomendar
   ```

---

## 3B. Ejecución Distribuida en Varias Laptops (LAN / Wi-Fi con Compañeros)

Si cada compañero levanta un microservicio en su propia laptop y otra computadora entra como cliente al Gateway (`http://<IP_GATEWAY>:8000`), usen `docker-compose.lan.yml`, `.env.lan.example` y la guía detallada:

- [Guía de Prueba Distribuida en Red Local (LAN / Varias Laptops)](docs/GUIA_PRUEBA_DISTRIBUIDA_LAN.md)
- Script auxiliar de firewall e IP: `.\scripts\abrir_puertos_lan.ps1`

---

## 4. URL Base por Plataforma (Flutter Web y Android)

| Destino | Comando | URL Base por defecto | Cómo cambia |
| :--- | :--- | :--- | :--- |
| **Web en Gateway / Azure** | `docker compose up --build` | Mismo origen (`Uri.base.origin`, ej. `http://localhost:8000`) | `--build-arg API_BASE=""` |
| **Web desarrollo local** | `flutter run -d chrome` | `http://localhost:8000` | `--dart-define=API_BASE=...` |
| **Emulador Android** | `flutter run -d emulator-5554` | `http://10.0.2.2:8000` | `--dart-define=API_BASE=http://10.0.2.2:8000` |
| **APK Android (físico/nube)** | `flutter build apk --release --dart-define=API_BASE=https://tu-gateway` | Configurable en build o pestaña **Cuenta** | `ApiConfig` en vivo |

---

## 5. Regenerar Datasets y Modelos Offline

```powershell
cd ia_entrenamiento
pip install -r requirements.txt
python generar_dataset_vehiculos.py
python entrenar_recomendador.py
python entrenar_asistente.py
python usar_modelo.py
python probar_asistente.py
```

---

## 6. Pruebas Automatizadas Locales

```powershell
# Microservicio Pedidos (Django)
python servicios/pedidos/manage.py test vehiculos -v 2

# Microservicio Recomendar (Flask + IA #1)
python -m unittest discover -s servicios/recomendar -p "test_*.py" -v

# Microservicio Asistente (Flask + IA #2 + RAG)
python -m unittest discover -s servicios/asistente -p "test_*.py" -v

# Cliente Flutter
cd app_vehiculos
flutter pub get
flutter analyze
flutter test
```

---

## 7. Documentación y Entregables

- [Diagrama de arquitectura](docs/DIAGRAMA_ARQUITECTURA.md)
- [Informe de equipo — Análisis de patrones Web y Móvil](docs/INFORME_EQUIPO_PATRONES.md)
- [Plantilla de informe individual](docs/INFORME_INDIVIDUAL_PLANTILLA.md)
- [Guía de estudio para exposición y defensa](docs/GUIA_ESTUDIO_DEFENSA.md)
- [Guía de subida a GitHub y despliegue en Azure](docs/GUIA_DESPLIEGUE_AZURE.md)
- [Fuentes y rúbrica del Corpus RAG](corpus/fuentes.md)
