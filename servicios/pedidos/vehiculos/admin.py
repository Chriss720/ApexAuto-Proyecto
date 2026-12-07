from django.contrib import admin

from .models import CotizacionSolicitud, EventoAuditoria, UserToken, VehiculoCatalogo

admin.site.register(UserToken)
admin.site.register(VehiculoCatalogo)
admin.site.register(CotizacionSolicitud)
admin.site.register(EventoAuditoria)
