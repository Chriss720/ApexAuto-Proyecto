import 'vehiculo.dart';

class FuenteRag {
  const FuenteRag({
    required this.archivo,
    required this.seccion,
    required this.fuente,
    required this.score,
  });

  final String archivo;
  final String seccion;
  final String fuente;
  final double score;

  factory FuenteRag.fromJson(Map<String, dynamic> json) {
    return FuenteRag(
      archivo: json['archivo'] as String? ?? '',
      seccion: json['seccion'] as String? ?? '',
      fuente: json['fuente'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class ChatMensaje {
  const ChatMensaje({
    required this.esUsuario,
    required this.texto,
    this.intencion,
    this.vehiculos = const [],
    this.fuentesRag = const [],
  });

  final bool esUsuario;
  final String texto;
  final String? intencion;
  final List<Vehiculo> vehiculos;
  final List<FuenteRag> fuentesRag;
}

class ChatRespuesta {
  const ChatRespuesta({
    required this.intencion,
    required this.respuesta,
    required this.contexto,
    required this.vehiculosSugeridos,
    required this.fuentesRag,
    required this.motorAsistente,
  });

  final String intencion;
  final String respuesta;
  final Map<String, dynamic> contexto;
  final List<Vehiculo> vehiculosSugeridos;
  final List<FuenteRag> fuentesRag;
  final String motorAsistente;

  factory ChatRespuesta.fromJson(Map<String, dynamic> json) {
    final rawCars = (json['vehiculos_sugeridos'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    final rawRag = (json['fuentes_rag'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>();
    return ChatRespuesta(
      intencion: json['intencion'] as String? ?? '',
      respuesta: json['respuesta'] as String? ?? '',
      contexto: json['contexto'] is Map
          ? Map<String, dynamic>.from(json['contexto'] as Map)
          : const {},
      vehiculosSugeridos: rawCars.map(Vehiculo.fromJson).toList(),
      fuentesRag: rawRag.map(FuenteRag.fromJson).toList(),
      motorAsistente: json['motor_asistente'] as String? ?? 'modelo_asistente',
    );
  }
}
