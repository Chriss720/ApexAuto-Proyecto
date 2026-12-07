import 'package:app_vehiculos/data/models/chat_mensaje.dart';
import 'package:app_vehiculos/data/models/cotizacion.dart';
import 'package:app_vehiculos/data/models/recomendacion.dart';
import 'package:app_vehiculos/data/models/usuario.dart';
import 'package:app_vehiculos/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ApexAutoApp renderiza portada Hero Roadster y barra superior', (tester) async {
    await tester.pumpWidget(const ApexAutoApp());
    await tester.pump();
    expect(find.text('APEXAUTO'), findsOneWidget);
    expect(find.text('ROADSTER'), findsOneWidget);
    expect(find.text('CONSULTAR AL CHATBOT IA'), findsOneWidget);
  });

  test('RecomendacionVehiculoResultado deserializa JSON correctamente', () {
    final rec = RecomendacionVehiculoResultado.fromJson({
      'segmento_final': 'compacto_urbano',
      'segmento_etiqueta': 'Compacto Urbano & Estudiantil',
      'segmento_modelo': 'suv_familiar',
      'confianza': 0.91,
      'corregido_por_reglas': true,
      'motivo': 'Regla Presupuesto aplicada',
      'aviso_presupuesto': '',
      'ventaja_segmento': 'Bajo consumo',
      'color_hex': '#94A3B8',
      'motor_ia': 'modelo_vehiculos.joblib',
      'probabilidades': {'compacto_urbano': 0.91},
      'vehiculos_sugeridos': [
        {
          'id': 1,
          'codigo': 'nissan_versa',
          'marca': 'Nissan',
          'modelo': 'Pulsar / Versa Advance',
          'anio': 2025,
          'tipo': 'Compacto',
          'segmento_clave': 'compacto_urbano',
          'segmento_etiqueta': 'Compacto Urbano',
          'precio_mxn': 349900,
          'pasajeros': 5,
          'motor': '1.6L 118 HP',
          'transmision': 'CVT',
          'combustible': 'Gasolina',
          'rendimiento': '18.8 km/L',
          'usos_ideales': 'Escuela, ciudad',
          'descripcion': 'Compacto accesible',
          'imagen_clave': 'nissan_versa',
        },
      ],
    });

    expect(rec.corregidoPorReglas, isTrue);
    expect(rec.segmentoFinal, 'compacto_urbano');
    expect(rec.vehiculosSugeridos.length, 1);
    expect(rec.vehiculosSugeridos.first.marca, 'Nissan');
  });

  test('ChatRespuesta, CotizacionSolicitud (Plan B) y SaludApi (microservicios)', () {
    final chat = ChatRespuesta.fromJson({
      'intencion': 'politicas_garantia',
      'respuesta': 'La garantía se pausa mientras el vehículo está en taller.',
      'contexto': {},
      'vehiculos_sugeridos': [],
      'fuentes_rag': [
        {
          'archivo': '02_garantias_derechos_profeco_nom160.md',
          'seccion': 'Pausa de la garantía',
          'fuente': 'PROFECO',
          'score': 0.72,
        }
      ],
      'motor_asistente': 'modelo_asistente.joblib + RAG',
    });
    expect(chat.fuentesRag.length, 1);
    expect(chat.fuentesRag.first.archivo, '02_garantias_derechos_profeco_nom160.md');

    final cot = CotizacionSolicitud.fromJson({
      'folio': 'VEH-2026-PLANB1',
      'plan_b': true,
      'corregido_por_reglas': true,
      'segmento_final': 'compacto_urbano',
      'estado': 'cotizado',
    });
    expect(cot.planB, isTrue);

    final salud = SaludApi.fromJson({
      'servicio': 'pedidos-api',
      'base_datos': 'postgresql',
      'atendido_por': 'apexauto-pedidos',
      'microservicios': {
        'pedidos': {'estado': 'ok'},
        'recomendar': {'estado': 'caido'},
        'asistente': {'estado': 'ok'},
      },
    });
    expect(salud.microservicios['recomendar'], 'caido');
  });
}
