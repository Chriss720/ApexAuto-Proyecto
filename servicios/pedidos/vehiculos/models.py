"""Modelos ORM de Django del microservicio Pedidos (PostgreSQL 16 / SQLite)."""

from django.contrib.auth.models import User
from django.db import models


class UserToken(models.Model):
    """Token simple de sesión persistido en PostgreSQL / SQLite."""

    user = models.OneToOneField(User, on_delete=models.CASCADE, related_name="vehiculos_token")
    key = models.CharField(max_length=64, unique=True, db_index=True)
    creado = models.DateTimeField(auto_now_add=True)

    def __str__(self):
        return f"Token({self.user.username})"


class VehiculoCatalogo(models.Model):
    """Catálogo real de vehículos en venta."""

    codigo = models.CharField(max_length=50, unique=True)
    marca = models.CharField(max_length=60, db_index=True)
    modelo = models.CharField(max_length=120)
    anio = models.IntegerField(default=2025)
    tipo = models.CharField(max_length=50, db_index=True)
    segmento_clave = models.CharField(max_length=40, db_index=True)
    segmento_etiqueta = models.CharField(max_length=80)
    precio_mxn = models.IntegerField()
    pasajeros = models.IntegerField(default=5)
    motor = models.CharField(max_length=100)
    transmision = models.CharField(max_length=80)
    combustible = models.CharField(max_length=40)
    rendimiento = models.CharField(max_length=60)
    aceleracion = models.CharField(max_length=40, default="7.5 s")
    cajuela = models.CharField(max_length=60, default="450 L")
    usos_ideales = models.CharField(max_length=220)
    descripcion = models.TextField()
    imagen_clave = models.CharField(max_length=60)
    es_popular = models.BooleanField(default=False)
    es_destacado = models.BooleanField(default=False)
    color_hex = models.CharField(max_length=10, default="#D91418")

    class Meta:
        ordering = ["-es_destacado", "-es_popular", "precio_mxn"]

    def to_dict(self):
        mensualidad_estimada = int(round((self.precio_mxn * 0.8) / 48))
        return {
            "id": self.id,
            "codigo": self.codigo,
            "marca": self.marca,
            "modelo": self.modelo,
            "anio": self.anio,
            "tipo": self.tipo,
            "segmento_clave": self.segmento_clave,
            "segmento_etiqueta": self.segmento_etiqueta,
            "precio_mxn": self.precio_mxn,
            "mensualidad_estimada": mensualidad_estimada,
            "pasajeros": self.pasajeros,
            "motor": self.motor,
            "transmision": self.transmision,
            "combustible": self.combustible,
            "rendimiento": self.rendimiento,
            "aceleracion": self.aceleracion,
            "cajuela": self.cajuela,
            "usos_ideales": self.usos_ideales,
            "descripcion": self.descripcion,
            "imagen_clave": self.imagen_clave,
            "es_popular": self.es_popular,
            "es_destacado": self.es_destacado,
            "color_hex": self.color_hex,
        }

    def __str__(self):
        return f"{self.marca} {self.modelo} (${self.precio_mxn:,})"


class CotizacionSolicitud(models.Model):
    """Cotización / apartado de vehículo registrado con folio único."""

    folio = models.CharField(max_length=24, unique=True, db_index=True)
    clave_idempotencia = models.CharField(
        max_length=64, unique=True, null=True, blank=True, db_index=True
    )
    usuario = models.ForeignKey(
        User,
        on_delete=models.SET_NULL,
        null=True,
        blank=True,
        related_name="cotizaciones_vehiculos",
    )
    cliente_contacto = models.CharField(max_length=200)
    presupuesto_mxn = models.IntegerField()
    pasajeros = models.IntegerField(default=5)
    uso_principal = models.CharField(max_length=30, default="ciudad")
    combustible_preferido = models.CharField(max_length=30, default="indiferente")
    terreno = models.CharField(max_length=30, default="ciudad")
    prioridad = models.CharField(max_length=30, default="ahorro")

    segmento_final = models.CharField(max_length=40)
    segmento_etiqueta = models.CharField(max_length=80)
    segmento_modelo = models.CharField(max_length=40)
    vehiculo_codigo = models.CharField(max_length=50, blank=True, default="")
    vehiculo_nombre = models.CharField(max_length=160, blank=True, default="")
    confianza = models.FloatField(default=0.0)
    corregido_por_reglas = models.BooleanField(default=False)
    plan_b = models.BooleanField(default=False)
    motivo = models.TextField()
    aviso_presupuesto = models.TextField(blank=True, default="")
    estado = models.CharField(max_length=30, default="cotizado")
    creado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-creado"]

    def to_dict(self):
        return {
            "folio": self.folio,
            "usuario": self.usuario.username if self.usuario else None,
            "cliente_contacto": self.cliente_contacto,
            "presupuesto_mxn": self.presupuesto_mxn,
            "pasajeros": self.pasajeros,
            "uso_principal": self.uso_principal,
            "combustible_preferido": self.combustible_preferido,
            "terreno": self.terreno,
            "prioridad": self.prioridad,
            "segmento_final": self.segmento_final,
            "segmento_etiqueta": self.segmento_etiqueta,
            "segmento_modelo": self.segmento_modelo,
            "vehiculo_codigo": self.vehiculo_codigo,
            "vehiculo_nombre": self.vehiculo_nombre,
            "confianza": self.confianza,
            "corregido_por_reglas": self.corregido_por_reglas,
            "plan_b": self.plan_b,
            "motivo": self.motivo,
            "aviso_presupuesto": self.aviso_presupuesto,
            "estado": self.estado,
            "creado": self.creado.isoformat(),
        }

    def __str__(self):
        return f"{self.folio} -> {self.vehiculo_nombre or self.segmento_etiqueta}"


class EventoAuditoria(models.Model):
    """Bitácora de eventos desacoplados emitidos por el patrón Observer."""

    tipo_evento = models.CharField(max_length=50, db_index=True)
    folio = models.CharField(max_length=24, db_index=True)
    detalle = models.TextField()
    creado = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ["-creado"]

    def to_dict(self):
        return {
            "id": self.id,
            "tipo_evento": self.tipo_evento,
            "folio": self.folio,
            "detalle": self.detalle,
            "creado": self.creado.isoformat(),
        }
