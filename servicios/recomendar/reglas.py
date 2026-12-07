"""Reglas deterministas de negocio que protegen presupuesto, capacidad y terreno (Strategy)."""

from __future__ import annotations

from estrategias import crear_estrategia_segmento


def aplicar_reglas(segmento_modelo: str, datos: dict) -> dict:
    """Evalúa restricciones obligatorias sobre la predicción del modelo ML."""
    presupuesto = int(datos["presupuesto_mxn"])
    pasajeros = int(datos["pasajeros"])
    uso = str(datos["uso_principal"]).lower()
    combustible = str(datos.get("combustible_preferido", "indiferente")).lower()
    terreno = str(datos.get("terreno", "ciudad")).lower()

    segmento_final = segmento_modelo
    corregido = False
    razones: list[str] = []
    aviso_presupuesto = ""

    # 1. Regla de Carga / Terracería -> requiere Pickup 4x4
    if uso == "carga" or terreno == "terraceria":
        if presupuesto >= 650_000:
            corregido = segmento_final != "pickup_trabajo"
            segmento_final = "pickup_trabajo"
            razones.append(
                "Regla Trabajo/Terreno: carga o terracería requiere chasis alto y tracción 4x4 (Pickup)."
            )
        else:
            corregido = segmento_final != "compacto_urbano"
            segmento_final = "compacto_urbano"
            aviso_presupuesto = (
                "Aviso de Presupuesto: una pickup 4x4 nueva parte desde $650,000 MXN; se ajusta a compacto utilitario."
            )
            razones.append(aviso_presupuesto)

    # 2. Regla de Capacidad (>= 6 pasajeros requiere SUV 3 filas)
    elif pasajeros >= 6:
        if presupuesto >= 620_000:
            corregido = segmento_final != "suv_familiar"
            segmento_final = "suv_familiar"
            razones.append(
                f"Regla Capacidad: para {pasajeros} pasajeros se descartan sedanes/compactos y se asigna SUV de 3 filas."
            )
        else:
            destino = "sedan_ejecutivo" if presupuesto >= 460_000 else "compacto_urbano"
            corregido = segmento_final != destino
            segmento_final = destino
            aviso_presupuesto = (
                f"Aviso de Presupuesto: una SUV para {pasajeros} pasajeros inicia desde $620,000 MXN."
            )
            razones.append(aviso_presupuesto)

    # 3. Regla de Techo Presupuestal (< $460,000 MXN -> Compacto Urbano)
    elif presupuesto < 460_000:
        if segmento_final != "compacto_urbano":
            corregido = True
            razones.append(
                f"Regla Presupuesto: con ${presupuesto:,} MXN se protege tu economía redirigiendo a Compacto Urbano."
            )
        segmento_final = "compacto_urbano"
        if combustible == "electrico":
            corregido = True
            aviso_presupuesto = (
                "Aviso de Presupuesto: los modelos 100% eléctricos en catálogo parten desde $879,000 MXN; "
                "se redirige a Compacto Urbano para cuidar tu presupuesto."
            )
            if aviso_presupuesto not in razones:
                razones.append(aviso_presupuesto)

    # 4. Protección para Eléctrico/Deportivo (< $850,000 MXN)
    elif presupuesto < 850_000 and segmento_final == "electrico_deportivo":
        corregido = True
        segmento_final = "suv_familiar" if presupuesto >= 650_000 and uso == "familia" else "sedan_ejecutivo"
        aviso_presupuesto = (
            "Regla Presupuesto: el segmento Eléctrico/Deportivo inicia en $879,000 MXN; "
            "se recomienda Sedán Híbrido/Ejecutivo."
        )
        razones.append(aviso_presupuesto)

    # 5. Preferencia 100% Eléctrica dentro de presupuesto
    elif combustible == "electrico" and presupuesto >= 860_000 and pasajeros <= 5:
        if segmento_final != "electrico_deportivo":
            corregido = True
            razones.append(
                "Regla Cero Emisiones: preferencia eléctrica dentro de presupuesto asigna gama 100% Eléctrica."
            )
        segmento_final = "electrico_deportivo"

    estrategia = crear_estrategia_segmento(segmento_final)
    motivo = (
        " ".join(razones)
        if razones
        else f"Coincide con el modelo entrenado para uso '{uso}' y presupuesto de ${presupuesto:,} MXN."
    )

    return {
        "segmento_final": estrategia.clave,
        "segmento_etiqueta": estrategia.etiqueta,
        "color_hex": estrategia.color_hex,
        "ventaja_segmento": estrategia.ventaja,
        "corregido_por_reglas": corregido,
        "motivo": motivo,
        "aviso_presupuesto": aviso_presupuesto,
    }
