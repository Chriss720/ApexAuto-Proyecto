# Guía de Estudio y Guion de Defensa — ApexAuto AI (Proyecto 3)

## 1. Explicación de 60 segundos para abrir la exposición

> *"Nuestro Proyecto 3 es **ApexAuto AI**, una plataforma de venta y recomendación inteligente de vehículos construida con **microservicios reales detrás de un Gateway Nginx (`:8000`)**, **PostgreSQL 16** y un solo código **Flutter** para Web y Android. Separamos el backend en tres contenedores con dependencias distintas: **Pedidos** (Django + PostgreSQL) para catálogo, usuarios y folios; **Recomendar** (Flask + `scikit-learn`) para IA #1 (`.joblib` + reglas); y **Asistente** (Flask + `scikit-learn` + Motor RAG) para IA #2 y recuperación documental sobre normas reales (CONDUSEF, PROFECO NOM-160 y CONUEE). Si apagamos `recomendar`, el sistema no se cae: `pedidos` activa su Plan B y el resto sigue operando."*

---

## 2. Guion de Demostración en Vivo (4 minutos)

1. **Arquitectura viva (`Cuenta → Conexión Gateway & Microservicios`):**
   - Muestra las 3 pastillas verdes: `PEDIDOS: OK`, `RECOMENDAR: OK`, `ASISTENTE: OK` y `BD: postgresql`.
2. **Catálogo y Detalle (`Catálogo`):**
   - Filtra por marca o tipo, abre un auto (ej. *Toyota Camry Hybrid* o *Ford Ranger Raptor*) y muestra ficha técnica real desde PostgreSQL.
3. **Chatbot IA #2 + RAG real (`Asistente IA`):**
   - **RAG PROFECO:** toca el chip *"¿Qué pasa con la garantía si mi auto está en taller según PROFECO?"* → muestra respuesta anclada y la etiqueta `RAG · 02_garantias_derechos_profeco_nom160.md`.
   - **RAG CONDUSEF:** toca *"¿Cuál es el enganche mínimo y el CAT según CONDUSEF?"* → cita `01_politica_financiamiento_condusef.md`.
   - **Delegación a IA #1:** envía *"Tengo $450,000 para ir a la escuela y somos 4 pasajeros"* → `asistente` llama por HTTP a `recomendar` y devuelve tarjetas clicables.
   - **Fuera de dominio:** escribe *"Dame la receta de tacos al pastor"* → intención `NO_SE`, no alucina.
4. **Recomendador IA #1 + Corrección por Reglas + Folio (`Recomendar`):**
   - Toca el botón **`CASO REGLA ⚡`** (`$580,000`, `5 pax`, `Carga`, `Terracería`) y pulsa **OBTENER RECOMENDACIÓN IA**.
   - Señala: el árbol `.joblib` predijo `pickup_trabajo` (por datos históricos), pero `reglas.py` aplicó el precio vigente (`$650,000`), activó **`CORREGIDO POR REGLAS`** y mostró el **ranking de probabilidades**.
   - Registra el folio (`VEH-2026-...`) y consúltalo tanto en la pestaña **Folios** como en el **Chat IA**.
5. **Prueba de Fallo Parcial en vivo (`docker compose stop recomendar`):**
   - Ejecuta `docker compose stop recomendar`.
   - Refresca **Cuenta**: `RECOMENDAR: CAIDO`, pero `PEDIDOS: OK` y `ASISTENTE: OK`.
   - Registra una cotización en **Recomendar → Confirmar cotización y folio**: se genera el folio con **`PLAN B (CONTINGENCIA)`**.
   - Reactiva con `docker compose start recomendar`.
6. **Misma app en Web y Android + GitHub Actions:**
   - Enseña la misma app en Chrome (`localhost:8000`) y Android (`10.0.2.2:8000`), y el workflow `.github/workflows/ci-cd.yml` en verde.

---

## 3. Mapa Rápido de Patrones (si el profesor pregunta "¿en qué archivo está?")

- **Strategy + Fábrica Simple:** `servicios/recomendar/estrategias.py` y `reglas.py`
- **Adapter:** `servicios/recomendar/adaptador_ml.py` y `servicios/asistente/adaptador_asistente.py`
- **Facade + Unit of Work (`transaction.atomic`) + Idempotencia:** `servicios/pedidos/vehiculos/servicios.py`
- **Repository:** `servicios/pedidos/vehiculos/repositorios.py` y `app_vehiculos/lib/data/repositories/vehiculos_repository.dart`
- **Observer:** `servicios/pedidos/vehiculos/eventos.py` (`EventoAuditoria`) y `ChangeNotifier` en Flutter
- **Gateway (sin BFF):** `gateway/nginx.conf` (`:8000`, sin BFF porque Web y Móvil comparten el mismo contrato JSON)
- **Front Controller:** `gateway/nginx.conf` + `servicios/pedidos/plataforma/urls.py`
- **MVC / MVVM:** `app_vehiculos/lib/data/models/` + `view_models/` + `views/`

---

## 4. Preguntas Típicas del Profesor (Respuestas Directas)

- **¿Por qué `pedidos` es Django y `recomendar`/`asistente` son Flask?**  
  Porque en microservicios cada contenedor instala solo lo que necesita: `pedidos` usa ORM/Admin/migraciones de Django sobre PostgreSQL (sin `scikit-learn`), mientras los servicios de IA son ligeros sin estado en Flask con `scikit-learn`/`joblib`.
- **¿Por qué no metieron el corpus RAG ni los `.joblib` en el APK de Flutter?**  
  Porque actualizar una política de garantía o reentrenar el modelo no debe obligar a recompilar ni reinstalar el APK; además protege el modelo y mantiene liviano al cliente.
- **¿En qué se diferencia el dataset de intenciones del corpus RAG?**  
  El CSV `preguntas_comprador.csv` entrena el clasificador para decidir **qué quiere hacer** el usuario (intención). El corpus `corpus/*.md` contiene **conocimiento documental verificable** partido en secciones para responder dudas normativas citando la fuente. Los datos vivos (folios y catálogo) nunca van en el corpus: se leen por API a `pedidos`.
- **¿Por qué usan `resolver 127.0.0.11` en `gateway/nginx.conf`?**  
  Para que al ejecutar `docker compose stop recomendar`, Nginx resuelva DNS dinámicamente y siga atendiendo el resto de rutas sin crashear.
