import 'vehiculo.dart';

class VehiculoConsultaInput {
  const VehiculoConsultaInput({
    required this.presupuestoMxn,
    required this.pasajeros,
    required this.usoPrincipal,
    required this.combustiblePreferido,
    required this.terreno,
    required this.prioridad,
  });

  final int presupuestoMxn;
  final int pasajeros;
  final String usoPrincipal;
  final String combustiblePreferido;
  final String terreno;
  final String prioridad;

  Map<String, dynamic> toJson({String? clienteContacto, String? vehiculoCodigo}) {
    final map = <String, dynamic>{
      'presupuesto_mxn': presupuestoMxn,
      'pasajeros': pasajeros,
      'uso_principal': usoPrincipal,
      'combustible_preferido': combustiblePreferido,
      'terreno': terreno,
      'prioridad': prioridad,
    };
    if (clienteContacto != null) {
      map['cliente_contacto'] = clienteContacto;
    }
    if (vehiculoCodigo != null && vehiculoCodigo.isNotEmpty) {
      map['vehiculo_codigo'] = vehiculoCodigo;
    }
    return map;
  }
}

class RecomendacionVehiculoResultado {
  const RecomendacionVehiculoResultado({
    required this.segmentoFinal,
    required this.segmentoEtiqueta,
    required this.segmentoModelo,
    required this.confianza,
    required this.corregidoPorReglas,
    required this.motivo,
    required this.avisoPresupuesto,
    required this.ventajaSegmento,
    required this.colorHex,
    required this.motorIa,
    required this.probabilidades,
    required this.vehiculosSugeridos,
  });

  final String segmentoFinal;
  final String segmentoEtiqueta;
  final String segmentoModelo;
  final double confianza;
  final bool corregidoPorReglas;
  final String motivo;
  final String avisoPresupuesto;
  final String ventajaSegmento;
  final String colorHex;
  final String motorIa;
  final Map<String, double> probabilidades;
  final List<Vehiculo> vehiculosSugeridos;

  factory RecomendacionVehiculoResultado.fromJson(Map<String, dynamic> json) {
    final rawProbs = json['probabilidades'] as Map<String, dynamic>? ?? const {};
    final probs = <String, double>{
      for (final entry in rawProbs.entries)
        entry.key: (entry.value as num).toDouble(),
    };
    final rawCars = (json['vehiculos_sugeridos'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return RecomendacionVehiculoResultado(
      segmentoFinal: json['segmento_final'] as String? ?? 'sedan_ejecutivo',
      segmentoEtiqueta: json['segmento_etiqueta'] as String? ?? 'Sedán Ejecutivo',
      segmentoModelo: json['segmento_modelo'] as String? ?? 'sedan_ejecutivo',
      confianza: (json['confianza'] as num?)?.toDouble() ?? 0.0,
      corregidoPorReglas: json['corregido_por_reglas'] as bool? ?? false,
      motivo: json['motivo'] as String? ?? '',
      avisoPresupuesto: json['aviso_presupuesto'] as String? ?? '',
      ventajaSegmento: json['ventaja_segmento'] as String? ?? '',
      colorHex: json['color_hex'] as String? ?? '#D91418',
      motorIa: json['motor_ia'] as String? ?? 'modelo_vehiculos',
      probabilidades: probs,
      vehiculosSugeridos: rawCars.map(Vehiculo.fromJson).toList(),
    );
  }
}
