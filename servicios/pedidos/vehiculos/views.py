"""Vistas REST JSON delgadas del microservicio Pedidos (Catálogo, Auth y Cotizaciones)."""

from __future__ import annotations

import json
import secrets
import socket

from django.conf import settings
from django.contrib.auth import authenticate
from django.contrib.auth.models import User
from django.http import JsonResponse
from django.views.decorators.csrf import csrf_exempt
from django.views.decorators.http import require_GET, require_POST

from .cliente_recomendar import verificar_servicio_externo
from .models import EventoAuditoria, UserToken
from .repositorios import CotizacionRepository, VehiculoRepository
from .servicios import confirmar_cotizacion

COPIA = socket.gethostname()

USOS_VALIDOS = {"escuela", "trabajo", "viajes", "ciudad", "familia", "carga"}
COMBUSTIBLES_VALIDOS = {"gasolina", "hibrido", "electrico", "indiferente"}
TERRENOS_VALIDOS = {"ciudad", "carretera", "mixto", "terraceria"}
PRIORIDADES_VALIDAS = {"ahorro", "espacio", "potencia", "tecnologia"}


def _leer_json(request) -> dict | None:
    try:
        if not request.body:
            return {}
        data = json.loads(request.body.decode("utf-8"))
        return data if isinstance(data, dict) else None
    except (ValueError, UnicodeDecodeError):
        return None


def _usuario_desde_token(request) -> User | None:
    auth = request.headers.get("Authorization", "")
    if not auth.startswith("Bearer "):
        return None
    clave = auth[7:].strip()
    if not clave:
        return None
    token = UserToken.objects.select_related("user").filter(key=clave).first()
    return token.user if token else None


def _emitir_token(user: User) -> str:
    token, _ = UserToken.objects.get_or_create(
        user=user,
        defaults={"key": secrets.token_hex(24)},
    )
    return token.key


def _validar_payload_vehiculo(data: dict) -> tuple[dict | None, str | None]:
    try:
        presupuesto = int(float(data.get("presupuesto_mxn")))
        pasajeros = int(float(data.get("pasajeros", 5)))
    except (TypeError, ValueError):
        return None, "presupuesto_mxn y pasajeros deben ser valores numéricos válidos."

    if presupuesto < 150_000 or presupuesto > 15_000_000:
        return None, "El presupuesto debe ubicarse entre $150,000 y $15,000,000 MXN."
    if pasajeros < 2 or pasajeros > 8:
        return None, "El número de pasajeros debe estar entre 2 y 8."

    uso = str(data.get("uso_principal", "ciudad")).strip().lower()
    if uso not in USOS_VALIDOS:
        return None, f"uso_principal inválido. Permitidos: {', '.join(sorted(USOS_VALIDOS))}"

    combustible = str(data.get("combustible_preferido", "indiferente")).strip().lower()
    if combustible not in COMBUSTIBLES_VALIDOS:
        combustible = "indiferente"

    terreno = str(data.get("terreno", "ciudad")).strip().lower()
    if terreno not in TERRENOS_VALIDOS:
        terreno = "ciudad"

    prioridad = str(data.get("prioridad", "ahorro")).strip().lower()
    if prioridad not in PRIORIDADES_VALIDAS:
        prioridad = "ahorro"

    return {
        "presupuesto_mxn": presupuesto,
        "pasajeros": pasajeros,
        "uso_principal": uso,
        "combustible_preferido": combustible,
        "terreno": terreno,
        "prioridad": prioridad,
    }, None


@require_GET
def salud(request):
    engine = settings.DATABASES["default"]["ENGINE"].split(".")[-1]
    incluir_red = request.GET.get("completo", "1") == "1"
    servicios = {"pedidos": {"estado": "ok", "base_datos": engine}}
    if incluir_red:
        servicios["recomendar"] = verificar_servicio_externo(f"{settings.RECOMENDAR_URL}/salud")
        servicios["asistente"] = verificar_servicio_externo(f"{settings.ASISTENTE_URL}/salud")

    return JsonResponse(
        {
            "servicio": "pedidos-api",
            "arquitectura": "microservicios-gateway",
            "version": 1,
            "base_datos": engine,
            "atendido_por": COPIA,
            "microservicios": servicios,
        }
    )


@csrf_exempt
@require_POST
def registro(request):
    data = _leer_json(request)
    if data is None:
        return JsonResponse({"error": "JSON inválido"}, status=400)

    username = str(data.get("username", "")).strip()
    email = str(data.get("email", "")).strip()
    password = str(data.get("password", ""))
    nombre = str(data.get("nombre", "")).strip()

    if len(username) < 3 or len(password) < 4:
        return JsonResponse(
            {"error": "El usuario debe tener al menos 3 caracteres y la contraseña 4."},
            status=400,
        )

    if User.objects.filter(username__iexact=username).exists():
        return JsonResponse({"error": "Ese nombre de usuario ya está registrado."}, status=409)

    user = User.objects.create_user(
        username=username,
        email=email,
        password=password,
        first_name=nombre or username,
    )
    token = _emitir_token(user)
    return JsonResponse(
        {
            "token": token,
            "usuario": {
                "id": user.id,
                "username": user.username,
                "nombre": user.first_name or user.username,
                "email": user.email,
            },
        },
        status=201,
    )


@csrf_exempt
@require_POST
def login_usuario(request):
    data = _leer_json(request)
    if data is None:
        return JsonResponse({"error": "JSON inválido"}, status=400)

    username = str(data.get("username", "")).strip()
    password = str(data.get("password", ""))
    if not username or not password:
        return JsonResponse({"error": "Ingresa usuario y contraseña."}, status=400)

    user = authenticate(username=username, password=password)
    if user is None:
        return JsonResponse({"error": "Credenciales incorrectas."}, status=401)

    token = _emitir_token(user)
    return JsonResponse(
        {
            "token": token,
            "usuario": {
                "id": user.id,
                "username": user.username,
                "nombre": user.first_name or user.username,
                "email": user.email,
            },
        }
    )


@require_GET
def perfil(request):
    user = _usuario_desde_token(request)
    if user is None:
        return JsonResponse({"error": "No autenticado"}, status=401)

    cotizaciones = [s.to_dict() for s in CotizacionRepository.listar_recientes(usuario=user, limite=20)]
    return JsonResponse(
        {
            "usuario": {
                "id": user.id,
                "username": user.username,
                "nombre": user.first_name or user.username,
                "email": user.email,
            },
            "total_solicitudes": len(cotizaciones),
            "solicitudes": cotizaciones,
        }
    )


@require_GET
def listar_catalogo(request):
    items = [
        v.to_dict()
        for v in VehiculoRepository.listar(
            q=request.GET.get("q", "").strip(),
            marca=request.GET.get("marca", "").strip(),
            tipo=request.GET.get("tipo", "").strip(),
            segmento=request.GET.get("segmento", "").strip(),
            popular=request.GET.get("popular", "").strip(),
            destacado=request.GET.get("destacado", "").strip(),
        )
    ]
    return JsonResponse({"total": len(items), "items": items})


@require_GET
def detalle_vehiculo(request, codigo):
    vehiculo = VehiculoRepository.obtener_por_codigo(codigo)
    if vehiculo is None:
        return JsonResponse({"error": f"Vehículo '{codigo}' no encontrado."}, status=404)
    return JsonResponse(vehiculo.to_dict())


@csrf_exempt
def solicitudes(request):
    if request.method == "GET":
        user = _usuario_desde_token(request)
        items = [s.to_dict() for s in CotizacionRepository.listar_recientes(usuario=user)]
        return JsonResponse({"total": len(items), "items": items})

    if request.method != "POST":
        return JsonResponse({"error": "Método no permitido"}, status=405)

    data = _leer_json(request)
    if data is None:
        return JsonResponse({"error": "JSON inválido"}, status=400)

    cliente_contacto = str(data.get("cliente_contacto", "")).strip()
    if len(cliente_contacto) < 4:
        return JsonResponse(
            {"error": "Ingresa nombre o ciudad/contacto válido (mín. 4 caracteres)."},
            status=400,
        )

    normalizado, error = _validar_payload_vehiculo(data)
    if error:
        return JsonResponse({"error": error}, status=400)

    clave_idempotencia = (
        request.headers.get("Idempotency-Key")
        or str(data.get("clave_idempotencia", "")).strip()
        or None
    )

    cotizacion, fue_creada = confirmar_cotizacion(
        datos_normalizados=normalizado,
        cliente_contacto=cliente_contacto,
        vehiculo_codigo=str(data.get("vehiculo_codigo", "")).strip(),
        usuario=_usuario_desde_token(request),
        clave_idempotencia=clave_idempotencia,
    )

    return JsonResponse(
        {
            **cotizacion.to_dict(),
            "registrado_por": COPIA,
            "idempotente": not fue_creada,
        },
        status=201 if fue_creada else 200,
    )


@require_GET
def consultar_folio(request, folio):
    cotizacion = CotizacionRepository.buscar_por_folio(folio)
    if cotizacion is None:
        return JsonResponse(
            {"error": f"No se encontró ninguna cotización con folio '{folio.strip().upper()}'."},
            status=404,
        )
    return JsonResponse({**cotizacion.to_dict(), "atendido_por": COPIA})


@require_GET
def listar_eventos(request):
    """Expone los eventos recientes del patrón Observer para verificación y demo."""
    eventos = [e.to_dict() for e in EventoAuditoria.objects.all()[:20]]
    return JsonResponse({"total": len(eventos), "items": eventos})
