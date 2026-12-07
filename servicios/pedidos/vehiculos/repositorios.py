"""Patrón Repository: encapsula el acceso a PostgreSQL/SQLite para catálogo y cotizaciones."""

from __future__ import annotations

from django.db.models import Q

from .catalogo_seed import asegurar_catalogo
from .models import CotizacionSolicitud, VehiculoCatalogo


class VehiculoRepository:
    """Acceso limpio al catálogo sin mezclar consultas ORM en las vistas."""

    @staticmethod
    def listar(
        *,
        q: str = "",
        marca: str = "",
        tipo: str = "",
        segmento: str = "",
        popular: str = "",
        destacado: str = "",
    ) -> list[VehiculoCatalogo]:
        asegurar_catalogo()
        qs = VehiculoCatalogo.objects.all()
        if marca:
            qs = qs.filter(marca__iexact=marca)
        if tipo:
            qs = qs.filter(tipo__iexact=tipo)
        if segmento:
            qs = qs.filter(segmento_clave=segmento)
        if popular == "1":
            qs = qs.filter(es_popular=True)
        if destacado == "1":
            qs = qs.filter(es_destacado=True)
        if q:
            qs = qs.filter(
                Q(marca__icontains=q)
                | Q(modelo__icontains=q)
                | Q(tipo__icontains=q)
                | Q(usos_ideales__icontains=q)
                | Q(combustible__icontains=q)
                | Q(descripcion__icontains=q)
            )
        return list(qs)

    @staticmethod
    def obtener_por_codigo(codigo: str) -> VehiculoCatalogo | None:
        asegurar_catalogo()
        if not codigo:
            return None
        return VehiculoCatalogo.objects.filter(codigo__iexact=codigo.strip()).first()

    @staticmethod
    def buscar_compatibles(
        *,
        segmento: str,
        presupuesto_mxn: int,
        pasajeros: int,
        combustible: str = "indiferente",
        uso_principal: str = "ciudad",
        limite: int = 3,
    ) -> list[VehiculoCatalogo]:
        asegurar_catalogo()
        candidatos = list(VehiculoCatalogo.objects.all())

        def puntuar(v: VehiculoCatalogo) -> tuple[int, int, int]:
            score = 0
            if v.segmento_clave == segmento:
                score += 60
            if v.precio_mxn <= presupuesto_mxn:
                score += 40
            else:
                exceso = (v.precio_mxn - presupuesto_mxn) / max(presupuesto_mxn, 1)
                score -= int(min(exceso * 100, 90))
            if v.pasajeros >= pasajeros:
                score += 25
            else:
                score -= 50
            if combustible != "indiferente" and combustible in v.combustible.lower():
                score += 18
            if uso_principal in v.usos_ideales.lower():
                score += 15
            return (-score, abs(presupuesto_mxn - v.precio_mxn), v.precio_mxn)

        return sorted(candidatos, key=puntuar)[:limite]


class CotizacionRepository:
    """Acceso a cotizaciones / pedidos por folio, usuario o clave de idempotencia."""

    @staticmethod
    def buscar_por_folio(folio: str) -> CotizacionSolicitud | None:
        return CotizacionSolicitud.objects.filter(folio__iexact=folio.strip().upper()).first()

    @staticmethod
    def buscar_por_idempotencia(clave: str | None) -> CotizacionSolicitud | None:
        if not clave:
            return None
        return CotizacionSolicitud.objects.filter(clave_idempotencia=clave.strip()).first()

    @staticmethod
    def listar_recientes(usuario=None, limite: int = 30) -> list[CotizacionSolicitud]:
        qs = CotizacionSolicitud.objects.all()
        if usuario is not None:
            qs = qs.filter(usuario=usuario)
        return list(qs[:limite])

    @staticmethod
    def crear(**campos) -> CotizacionSolicitud:
        return CotizacionSolicitud.objects.create(**campos)
