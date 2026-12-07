class CotizacionSolicitud {
  const CotizacionSolicitud({
    required this.folio,
    required this.usuario,
    required this.clienteContacto,
    required this.presupuestoMxn,
    required this.pasajeros,
    required this.usoPrincipal,
    required this.combustiblePreferido,
    required this.terreno,
    required this.prioridad,
    required this.segmentoFinal,
    required this.segmentoEtiqueta,
    required this.segmentoModelo,
    required this.vehiculoCodigo,
    required this.vehiculoNombre,
    required this.confianza,
    required this.corregidoPorReglas,
    this.planB = false,
    required this.motivo,
    required this.avisoPresupuesto,
    required this.estado,
    required this.creado,
  });

  final String folio;
  final String? usuario;
  final String clienteContacto;
  final int presupuestoMxn;
  final int pasajeros;
  final String usoPrincipal;
  final String combustiblePreferido;
  final String terreno;
  final String prioridad;
  final String segmentoFinal;
  final String segmentoEtiqueta;
  final String segmentoModelo;
  final String vehiculoCodigo;
  final String vehiculoNombre;
  final double confianza;
  final bool corregidoPorReglas;
  final bool planB;
  final String motivo;
  final String avisoPresupuesto;
  final String estado;
  final String creado;

  factory CotizacionSolicitud.fromJson(Map<String, dynamic> json) {
    return CotizacionSolicitud(
      folio: json['folio'] as String? ?? '',
      usuario: json['usuario'] as String?,
      clienteContacto: json['cliente_contacto'] as String? ?? '',
      presupuestoMxn: (json['presupuesto_mxn'] as num?)?.toInt() ?? 0,
      pasajeros: (json['pasajeros'] as num?)?.toInt() ?? 5,
      usoPrincipal: json['uso_principal'] as String? ?? 'ciudad',
      combustiblePreferido: json['combustible_preferido'] as String? ?? 'indiferente',
      terreno: json['terreno'] as String? ?? 'ciudad',
      prioridad: json['prioridad'] as String? ?? 'ahorro',
      segmentoFinal: json['segmento_final'] as String? ?? '',
      segmentoEtiqueta: json['segmento_etiqueta'] as String? ?? '',
      segmentoModelo: json['segmento_modelo'] as String? ?? '',
      vehiculoCodigo: json['vehiculo_codigo'] as String? ?? '',
      vehiculoNombre: json['vehiculo_nombre'] as String? ?? '',
      confianza: (json['confianza'] as num?)?.toDouble() ?? 0.0,
      corregidoPorReglas: json['corregido_por_reglas'] as bool? ?? false,
      planB: json['plan_b'] as bool? ?? false,
      motivo: json['motivo'] as String? ?? '',
      avisoPresupuesto: json['aviso_presupuesto'] as String? ?? '',
      estado: json['estado'] as String? ?? 'cotizado',
      creado: json['creado'] as String? ?? '',
    );
  }
}
