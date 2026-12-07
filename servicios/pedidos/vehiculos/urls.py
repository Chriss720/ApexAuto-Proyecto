from django.urls import path

from . import views

urlpatterns = [
    path("salud/", views.salud, name="vehiculos_salud"),
    path("auth/registro/", views.registro, name="vehiculos_registro"),
    path("auth/login/", views.login_usuario, name="vehiculos_login"),
    path("auth/perfil/", views.perfil, name="vehiculos_perfil"),
    path("catalogo/", views.listar_catalogo, name="vehiculos_catalogo"),
    path("catalogo/<str:codigo>/", views.detalle_vehiculo, name="vehiculos_detalle"),
    path("solicitudes/", views.solicitudes, name="vehiculos_solicitudes"),
    path("solicitudes/<str:folio>/", views.consultar_folio, name="vehiculos_folio"),
    path("eventos/", views.listar_eventos, name="vehiculos_eventos"),
]
