# Guía de Segmentos y Reglas del Recomendador Automotriz
Fuente: ApexAuto AI — Especificación Pública del Motor de Recomendación | Vigencia: 2026

## Los cinco segmentos del catálogo ApexAuto AI
El recomendador evalúa seis datos del comprador (presupuesto en MXN, número de pasajeros, uso principal, combustible preferido, terreno y prioridad) para elegir entre cinco segmentos: Compacto Urbano, Sedán Ejecutivo/Híbrido, SUV Familiar (5 a 7 pasajeros), Pickup 4x4 de Trabajo y Eléctrico/Deportivo de alto desempeño.

## Por qué las reglas de negocio pueden corregir al modelo de IA
El modelo entrenado (.joblib) predice probabilidades a partir de 5,000 perfiles históricos, pero nunca se deja solo frente a límites físicos o financieros. Después de la predicción del modelo, el módulo determinista de reglas aplica protecciones obligatorias y activa la bandera corregido_por_reglas para explicar claramente al comprador por qué cambió la sugerencia.

## Regla de techo presupuestal (protección financiera)
Si el presupuesto del comprador es menor a $460,000 MXN, las reglas protegen su economía redirigiendo a Compacto Urbano incluso si pidió preferencia eléctrica o deportiva, ya que los vehículos 100% eléctricos del catálogo inician en $879,000 MXN. Asimismo, con presupuesto menor a $850,000 MXN no se asigna el segmento Eléctrico/Deportivo y se sugiere Sedán Híbrido/Ejecutivo o SUV según el uso.

## Regla de capacidad para 6 o más pasajeros
Cuando viajan 6 o 7 pasajeros habitualmente, ningún compacto ni sedán de 5 plazas cumple con la seguridad ni los cinturones requeridos. Si el presupuesto alcanza desde $620,000 MXN, la regla corrige automáticamente hacia SUV Familiar de 3 filas; si es menor, avisa la restricción presupuestal con transparencia.

## Regla de trabajo pesado, carga y terracería
Si el uso principal es carga o el terreno habitual es terracería/campo, se requiere chasis alto, suspensión reforzada y tracción 4x4. Con presupuesto desde $650,000 MXN la regla asigna Pickup 4x4 de Trabajo (por ejemplo Ford Ranger Wildtrak), evitando recomendar sedanes bajos que se dañarían en obra o brecha.
