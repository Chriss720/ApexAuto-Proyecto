# Guía de Prueba Distribuida en Red Local (Varias Laptops + Cliente) — ApexAuto AI

Esta guía explica paso a paso cómo desplegar el **Proyecto 3** repartido entre varias computadoras (cada compañero levanta un microservicio), cómo entra otra computadora o celular como cliente a la página exacta del proyecto y cómo demostrar en vivo ante el profesor que **si un compañero tira su servicio, el resto de la aplicación sigue funcionando**.

---

## 1. Preparación de Red antes de Empezar (Muy Importante en el Salón)

1. **Usen un Hotspot de celular** (o un router propio sin aislamiento de clientes):
   - Las redes Wi-Fi escolares suelen tener *AP Isolation* (bloquean la comunicación directa entre laptops aunque tengan ping o IP). Con un Hotspot compartido desde un teléfono, todas las laptops quedan en la misma subred (ej. `192.168.43.x` o `172.20.10.x`).
2. **Clonar el mismo repositorio en todas las laptops de servicio:**
   ```powershell
   git clone https://github.com/Chriss720/ApexAuto-Proyecto.git
   cd ApexAuto-Proyecto
   ```
   *(La computadora **Cliente** NO necesita clonar ni instalar nada, solo navegador).*
3. **Abrir los puertos en el Firewall de Windows** de cada laptop que levante servicio (PowerShell **como Administrador**):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\abrir_puertos_lan.ps1
   ```
   Este script abre los puertos TCP `8000`, `8001`, `8002` y `8003` e imprime la **IP real** de esa laptop (fíjense en la interfaz `Wi-Fi`).

---

## 2. Reparto de Laptops (Ejemplo con 4 Laptops + Cliente)

Supongamos que las IPs que salieron en `Wi-Fi` son:

| Rol | Laptop | Qué servicio levanta | Puerto expuesto | Perfil Compose |
| :--- | :--- | :--- | :--- | :--- |
| **Compu 1** | `192.168.43.11` | **Pedidos + PostgreSQL 16** (Catálogo, Auth, Folios, Plan B) | `:8001` | `pedidos` |
| **Compu 2** | `192.168.43.12` | **Recomendar** (IA #1 `.joblib` + Strategy/Reglas) | `:8002` | `recomendar` |
| **Compu 3** | `192.168.43.13` | **Asistente** (IA #2 `.joblib` + Corpus RAG) | `:8003` | `asistente` |
| **Compu 4** | `192.168.43.14` | **Gateway Nginx + Flutter Web** (puerta única) | `:8000` | `gateway` |
| **Cliente** | Cualquier PC / Teléfono | **Solo navegador** (entra a `http://192.168.43.14:8000`) | — | — |

> **Nota:** Si solo llevan 3 laptops para servicios, una misma laptop puede levantar dos perfiles (por ejemplo `--profile pedidos --profile gateway`).

---

## 3. Configuración del `.env` en cada Laptop de Servicio

En **cada una** de las 4 laptops, copien `.env.lan.example` a `.env`:

```powershell
Copy-Item .env.lan.example .env
```

Abran `.env` y pongan **exactamente las mismas 3 IPs reales** de sus compañeros (sin diagonal `/` al final):

```ini
PEDIDOS_URL=http://192.168.43.11:8001
RECOMENDAR_URL=http://192.168.43.12:8002
ASISTENTE_URL=http://192.168.43.13:8003
FRONT_URL=http://front-web:80
```

---

## 4. Comandos de Arranque en Cada Laptop

Levántenlos en este orden (de preferencia 1, 2 y 3 primero, y al final el Gateway):

- **Compu 1 — Pedidos + PostgreSQL (`192.168.43.11`):**
  ```powershell
  docker compose -f docker-compose.lan.yml --profile pedidos up --build
  ```
- **Compu 2 — Recomendar IA #1 (`192.168.43.12`):**
  ```powershell
  docker compose -f docker-compose.lan.yml --profile recomendar up --build
  ```
- **Compu 3 — Asistente IA #2 + RAG (`192.168.43.13`):**
  ```powershell
  docker compose -f docker-compose.lan.yml --profile asistente up --build
  ```
- **Compu 4 — Gateway Nginx + Flutter Web (`192.168.43.14`):**
  ```powershell
  docker compose -f docker-compose.lan.yml --profile gateway up --build
  ```

---

## 5. Verificación Rápida antes de Llamar al Profesor

Desde la **Compu Cliente** (o cualquier navegador):

1. Abrir `http://192.168.43.14:8000/api/vehiculos/salud/`
   - Debe mostrar `"base_datos": "postgresql"` y los 3 microservicios en `"ok"`.
2. Abrir `http://192.168.43.14:8000`
   - Debe cargar la interfaz oscura/carmesí de **ApexAuto AI** con los 12 vehículos en **CATÁLOGO**.
   - Si prueban también con el **APK Android**, en la pestaña **Cuenta → URL base** escriben `http://192.168.43.14:8000` y pulsan **GUARDAR Y PROBAR**.

---

## 6. Guion de Pruebas en Vivo Delante del Profesor (5 minutos)

### Paso 1 — Todo funcionando en red distribuida
1. En la **Compu Cliente** (en `http://192.168.43.14:8000`), ir a **LOGIN / Cuenta** y señalar las 3 pastillas verdes:
   `PEDIDOS: OK`, `RECOMENDAR: OK`, `ASISTENTE: OK` (corriendo cada uno en una laptop distinta).
2. Probar **CATÁLOGO** (abrir cualquier auto), **ASISTENTE IA** (preguntar por garantía PROFECO → muestra cita RAG) y **RECOMENDAR** (botón `CASO REGLA ⚡` → `CORREGIDO POR REGLAS`).

### Paso 2 — Compañero 2 tira el servicio `recomendar`
1. En la **Compu 2** (`192.168.43.12`), presionar `Ctrl + C` o ejecutar:
   ```powershell
   docker compose -f docker-compose.lan.yml --profile recomendar stop
   ```
2. En la **Compu Cliente**, ir a **Cuenta → GUARDAR Y PROBAR**:
   - Se observa en vivo **`RECOMENDAR: CAIDO`** en rojo, mientras **`PEDIDOS: OK`** y **`ASISTENTE: OK`** siguen en verde.
3. Demostrar que **el resto de la app sigue funcionando**:
   - **Catálogo** sigue mostrando y filtrando los 12 vehículos desde PostgreSQL.
   - **Asistente IA** sigue respondiendo preguntas normativas del Corpus RAG (CONDUSEF / PROFECO) y consultando folios en Pedidos.
   - Si en **Asistente IA** piden una recomendación nueva, responde con transparencia que el recomendador está fuera de servicio (no inventa).
   - En **Recomendar**, si pulsan **OBTENER RECOMENDACIÓN IA**, el Gateway devuelve un error JSON limpio (`503`) sin tumbar la página.
   - En **Recomendar → 02 APARTAR / GENERAR FOLIO**, llenar el nombre del cliente y pulsar **CONFIRMAR COTIZACIÓN Y FOLIO**: `pedidos` detecta en menos de 2 segundos que Compu 2 cayó, activa el **Plan B** y registra un folio real (`VEH-2026-XXXXXX`) marcado como **`PLAN B (CONTINGENCIA)`**.

### Paso 3 — Compañero 3 tira `asistente` (opcional) y recuperación
1. Si también desean probar tirando **Compu 3 (`asistente`)**, `Catálogo`, `Recomendar` y `Folios` siguen operando al 100%.
2. Al final, Compu 2 (y Compu 3) vuelven a levantar su servicio:
   ```powershell
   docker compose -f docker-compose.lan.yml --profile recomendar up -d
   ```
   Y en **Cuenta → GUARDAR Y PROBAR** las 3 pastillas regresan a verde (`OK`).
