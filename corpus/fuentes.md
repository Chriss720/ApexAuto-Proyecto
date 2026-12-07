# Fuentes Oficiales y Diseño del Corpus RAG — ApexAuto AI

**Fecha de compilación:** 2026-12-06  
**Audiencia del corpus:** Exclusivamente **compradores públicos** de la concesionaria ApexAuto AI (cero secretos, cero credenciales, cero dumps de base de datos, cero archivos `.joblib`).  
**Dónde vive este corpus:** Solo en el servidor, dentro del microservicio `servicio-asistente` (`/app/corpus`). **Nunca** se empaqueta en el APK ni en el bundle web de Flutter.

---

## 1. Inventario de Fuentes (6 documentos limpios para recuperación RAG)

| Archivo en `corpus/` | Origen / Referencia Real | Tipo | Apto para comprador | Contenido principal |
| :--- | :--- | :--- | :--- | :--- |
| `01_politica_financiamiento_condusef.md` | **CONDUSEF** — Guía y Simulador de Crédito Automotriz (México) | Política / Guía oficial | Sí (público) | Enganche 20%–30%, plazos 12–48 meses, CAT, capacidad de pago, seguro y comisión por apertura. |
| `02_garantias_derechos_profeco_nom160.md` | **DOF / PROFECO** — Norma Oficial Mexicana **NOM-160-SCFI-2014** y LFPC | Norma oficial / Garantías | Sí (público) | Garantía por escrito en español, pausa de vigencia en taller, grúa sin costo por falla cubierta, contrato registrado, Concilianet. |
| `03_eficiencia_energetica_conuee.md` | **CONUEE / INECC** — Portal Eco-vehículos (`ecovehiculos.inecc.gob.mx`) | Guía ambiental / eficiencia | Sí (público) | Comparación gasolina vs híbrido vs 100% eléctrico, rendimiento km/L, autonomía y costo anual estimado. |
| `04_guia_segmentos_y_reglas_negocio.md` | **ApexAuto AI** — Manual público de criterios del recomendador | Guía del producto | Sí (público) | Explicación transparente de los 5 segmentos y por qué las reglas protegen presupuesto, capacidad (≥6 pasajeros) y carga/terracería. |
| `05_politicas_agencia_apartado_pruebas.md` | **ApexAuto AI** — Políticas vigentes de atención, apartado y entrega | Política comercial | Sí (público) | Horarios, pruebas de manejo, apartado en línea con folio `VEH-2026-...`, documentación de entrega y auto a cuenta. |
| `06_preguntas_frecuentes_comprador.md` | **ApexAuto AI** — Preguntas frecuentes del comprador | FAQ | Sí (público) | Respuestas directas y verificables sobre cotizaciones, tiempos de entrega, documentación y soporte. |

> **Regla de separación (Apuntes `#actividad-rag-corpus`):**  
> - **Datos estáticos / normativos (políticas, garantías, financiamiento, eficiencia, FAQs):** viven en este **Corpus RAG** y se consultan por similitud TF-IDF coseno.  
> - **Datos vivos (precios exactos del catálogo, disponibilidad, estado de un folio `VEH-2026-...`):** **NO** se duplican en el corpus; el `servicio-asistente` los consulta por HTTP al `servicio-pedidos`.  
> - **Decisión de segmento automotriz:** **NO** la adivina el RAG; el `servicio-asistente` llama por HTTP al `servicio-recomendar` (`.joblib` + reglas).

---

## 2. Regla de Chunking (cómo se parten los documentos)

El motor `servicios/asistente/rag_motor.py` divide cada archivo `.md` **por sección Markdown (`## Título`)**, manteniendo siempre el título del documento y el subtítulo de la sección unidos al párrafo completo (tamaño objetivo: **80 a 180 palabras por chunk**).

- **Por qué no cortar por número fijo de caracteres:** cortar a la mitad de una regla (por ejemplo separar el requisito de enganche del aviso sobre el CAT, o separar la pausa de garantía en taller de la condición de falla de fábrica) produce respuestas incompletas o engañosas.
- **Trazabilidad:** cada chunk conserva `archivo`, `seccion`, `fuente` y `fecha_vigencia` para citarlo en la respuesta JSON (`fuentes_rag`).

---

## 3. Rúbrica de Calidad del Corpus (5 criterios obligatorios)

Un fragmento (*chunk*) solo se acepta en el índice público si cumple los 5 criterios:
1. **Audiencia pública verificada:** sin secretos internos, sin dumps de BD, sin fórmulas privadas ni datos personales de clientes.
2. **Una sola idea autocontenida:** cada sección `##` responde una duda concreta sin depender de leer otro párrafo cortado.
3. **Datos concretos y verificables:** evita ambigüedades ("cuando se pueda", "rápido", "a veces"); da cifras, plazos y alcances claros.
4. **Fecha y fuente explícitas:** declara vigencia y organismo o política de origen (CONDUSEF, PROFECO/NOM-160, CONUEE/INECC o ApexAuto AI).
5. **Sin duplicar datos volátiles:** no incluye folios reales de clientes ni inventarios congelados que contradigan a PostgreSQL.

---

## 4. Referencias Oficiales Consultadas

- **CONDUSEF** — *Crédito Automotriz y Simulador de Crédito Automotriz*, Comisión Nacional para la Protección y Defensa de los Usuarios de Servicios Financieros: `https://www.condusef.gob.mx/`
- **DOF / Secretaría de Economía** — *NOM-160-SCFI-2014: Prácticas comerciales — Elementos normativos para la comercialización de vehículos nuevos* (publicada el 2 de septiembre de 2014): `https://www.dof.gob.mx/`
- **PROFECO** — *Guía de compra de vehículos nuevos, contratos de adhesión y Concilianet*: `https://www.gob.mx/profeco`
- **CONUEE / INECC** — *Portal de Indicadores de Eficiencia Energética y Emisiones Vehiculares (Eco-vehículos)*: `https://ecovehiculos.inecc.gob.mx/`
