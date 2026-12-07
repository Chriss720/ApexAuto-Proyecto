String formatearMxn(int precio) {
  final s = precio.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(s[i]);
  }
  return '\$${buf.toString()} MXN';
}

class Vehiculo {
  const Vehiculo({
    required this.id,
    required this.codigo,
    required this.marca,
    required this.modelo,
    required this.anio,
    required this.tipo,
    required this.segmentoClave,
    required this.segmentoEtiqueta,
    required this.precioMxn,
    required this.mensualidadEstimada,
    required this.pasajeros,
    required this.motor,
    required this.transmision,
    required this.combustible,
    required this.rendimiento,
    required this.aceleracion,
    required this.cajuela,
    required this.usosIdeales,
    required this.descripcion,
    required this.imagenClave,
    required this.esPopular,
    required this.esDestacado,
    required this.colorHex,
  });

  final int id;
  final String codigo;
  final String marca;
  final String modelo;
  final int anio;
  final String tipo;
  final String segmentoClave;
  final String segmentoEtiqueta;
  final int precioMxn;
  final int mensualidadEstimada;
  final int pasajeros;
  final String motor;
  final String transmision;
  final String combustible;
  final String rendimiento;
  final String aceleracion;
  final String cajuela;
  final String usosIdeales;
  final String descripcion;
  final String imagenClave;
  final bool esPopular;
  final bool esDestacado;
  final String colorHex;

  String get assetImagen => 'assets/cars/$imagenClave.png';

  String get assetLogo {
    final m = marca.toLowerCase();
    if (m.contains('mercedes')) return 'assets/logos/mercedes.png';
    if (m.contains('toyota')) return 'assets/logos/toyota.png';
    if (m.contains('nissan')) return 'assets/logos/nissan.png';
    if (m.contains('mazda')) return 'assets/logos/mazda.png';
    if (m.contains('ford')) return 'assets/logos/ford.png';
    if (m.contains('bmw')) return 'assets/logos/bmw.png';
    if (m.contains('audi')) return 'assets/logos/audi.png';
    return 'assets/logos/tesla.png';
  }

  factory Vehiculo.fromJson(Map<String, dynamic> json) {
    final precio = (json['precio_mxn'] as num?)?.toInt() ?? 0;
    return Vehiculo(
      id: (json['id'] as num?)?.toInt() ?? 0,
      codigo: json['codigo'] as String? ?? '',
      marca: json['marca'] as String? ?? '',
      modelo: json['modelo'] as String? ?? '',
      anio: (json['anio'] as num?)?.toInt() ?? 2025,
      tipo: json['tipo'] as String? ?? 'Sedán',
      segmentoClave: json['segmento_clave'] as String? ?? 'sedan_ejecutivo',
      segmentoEtiqueta: json['segmento_etiqueta'] as String? ?? 'Sedán',
      precioMxn: precio,
      mensualidadEstimada:
          (json['mensualidad_estimada'] as num?)?.toInt() ?? ((precio * 0.8) ~/ 48),
      pasajeros: (json['pasajeros'] as num?)?.toInt() ?? 5,
      motor: json['motor'] as String? ?? '',
      transmision: json['transmision'] as String? ?? 'Automática',
      combustible: json['combustible'] as String? ?? 'Gasolina',
      rendimiento: json['rendimiento'] as String? ?? '',
      aceleracion: json['aceleracion'] as String? ?? '',
      cajuela: json['cajuela'] as String? ?? '',
      usosIdeales: json['usos_ideales'] as String? ?? '',
      descripcion: json['descripcion'] as String? ?? '',
      imagenClave: json['imagen_clave'] as String? ?? 'tesla_roadster',
      esPopular: json['es_popular'] as bool? ?? false,
      esDestacado: json['es_destacado'] as bool? ?? false,
      colorHex: json['color_hex'] as String? ?? '#D91418',
    );
  }
}
