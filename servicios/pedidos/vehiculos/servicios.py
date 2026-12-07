"""Patrón Facade + Service Layer + Unit of Work (transaction.atomic) + Idempotencia.

Orquesta la confirmación de una cotización en una sola entrada clara para `views.py`.
"""

from __future__ import annotations

import uuid
from datetime import datetime

from django.db import transaction

from .cliente_recomendar import pedir_recomendacion
from .eventos import publicador
from .models import CotizacionSolicitud
from .repositorios import CotizacionRepository, VehiculoRepository


def _nuevo_folio() -> str:
    anio = datetime.now().year
    sufijo = uuid.uuid4().hex[:6].upper()
    return f"VEH-{anio}-{sufijo}"


def confirmar_cotizacion(
    *,
    datos_normalizados: dict,
    cliente_contacto: str,
    vehiculo_codigo: str = "",
    usuario=None,
    clave_idempotencia: str | None = None,
) -> tuple[CotizacionSolicitud, bool]:
    """Orquesta idempotencia -> servicio-recomendar (o Plan B) -> BD atómica -> Observer.

    Devuelve `(cotizacion, fue_creada)`. Si la clave de idempotencia ya existía,
    devuelve el registro previo con `fue_creada=False` (evita duplicados por doble clic).
    """
    existente = CotizacionRepository.buscar_por_idempotencia(clave_idempotencia)
    if existente is not None:
        return existente, False

    # 1. Pedir recomendación por HTTP al microservicio Recomendar (con Plan B si cae)
    resultado = pedir_recomendacion(datos_normalizados)

    # 2. Resolver vehículo real del catálogo en PostgreSQL/SQLite
    vehiculo_obj = VehiculoRepository.obtener_por_codigo(vehiculo_codigo)
    if vehiculo_obj is None:
        compatibles = VehiculoRepository.buscar_compatibles(
            segmento=resultado["segmento_final"],
            presupuesto_mxn=datos_normalizados["presupuesto_mxn"],
            pasajeros=datos_normalizados["pasajeros"],
            combustible=datos_normalizados["combustible_preferido"],
            uso_principal=datos_normalizados["uso_principal"],
            limite=1,
        )
        vehiculo_obj = compatibles[0] if compatibles else None

    # 3. Unit of Work (transaction.atomic): guardar cotización y programar aviso Observer
    with transaction.atomic():
        cotizacion = CotizacionRepository.crear(
            folio=_nuevo_folio(),
            clave_idempotencia=clave_idempotencia.strip() if clave_idempotencia else None,
            usuario=usuario,
            cliente_contacto=cliente_contacto,
            presupuesto_mxn=datos_normalizados["presupuesto_mxn"],
            pasajeros=datos_normalizados["pasajeros"],
            uso_principal=datos_normalizados["uso_principal"],
            combustible_preferido=datos_normalizados["combustible_preferido"],
            terreno=datos_normalizados["terreno"],
            prioridad=datos_normalizados["prioridad"],
            segmento_final=resultado["segmento_final"],
            segmento_etiqueta=resultado["segmento_etiqueta"],
            segmento_modelo=resultado["segmento_modelo"],
            vehiculo_codigo=vehiculo_obj.codigo if vehiculo_obj else "",
            vehiculo_nombre=f"{vehiculo_obj.marca} {vehiculo_obj.modelo}" if vehiculo_obj else "",
            confianza=float(resultado.get("confianza", 0.0)),
            corregido_por_reglas=bool(resultado.get("corregido_por_reglas", False)),
            plan_b=bool(resultado.get("plan_b", False)),
            motivo=resultado.get("motivo", ""),
            aviso_presupuesto=resultado.get("aviso_presupuesto", ""),
            estado="cotizado",
        )
        datos_evento = cotizacion.to_dict()
        # Observer solo se dispara cuando la transacción se confirmó con éxito
        transaction.on_commit(lambda: publicador.publicar("cotizacion_creada", datos_evento))

    return cotizacion, True
