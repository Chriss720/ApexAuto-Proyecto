class Usuario {
  const Usuario({
    required this.id,
    required this.username,
    required this.nombre,
    required this.email,
  });

  final int id;
  final String username;
  final String nombre;
  final String email;

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      nombre: json['nombre'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }
}

class SesionAuth {
  const SesionAuth({
    required this.token,
    required this.usuario,
  });

  final String token;
  final Usuario usuario;

  factory SesionAuth.fromJson(Map<String, dynamic> json) {
    return SesionAuth(
      token: json['token'] as String? ?? '',
      usuario: Usuario.fromJson(
        (json['usuario'] as Map<String, dynamic>?) ?? const {},
      ),
    );
  }
}

class SaludApi {
  const SaludApi({
    required this.servicio,
    required this.baseDatos,
    required this.atendidoPor,
    this.microservicios = const {},
  });

  final String servicio;
  final String baseDatos;
  final String atendidoPor;
  final Map<String, String> microservicios;

  factory SaludApi.fromJson(Map<String, dynamic> json) {
    final rawMs = json['microservicios'] as Map<String, dynamic>? ?? const {};
    final estados = <String, String>{};
    for (final entry in rawMs.entries) {
      if (entry.value is Map<String, dynamic>) {
        estados[entry.key] = (entry.value as Map<String, dynamic>)['estado']?.toString() ?? 'ok';
      } else {
        estados[entry.key] = entry.value.toString();
      }
    }
    return SaludApi(
      servicio: json['servicio'] as String? ?? 'pedidos-api',
      baseDatos: json['base_datos'] as String? ?? 'sqlite3',
      atendidoPor: json['atendido_por'] as String? ?? '-',
      microservicios: estados,
    );
  }
}
