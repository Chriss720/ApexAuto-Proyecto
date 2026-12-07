import 'package:app_vehiculos/data/models/chat_mensaje.dart';
import 'package:app_vehiculos/data/repositories/vehiculos_repository.dart';
import 'package:flutter/foundation.dart';

class ChatbotViewModel extends ChangeNotifier {
  ChatbotViewModel({required VehiculosRepository repository})
      : _repository = repository {
    _mensajes.add(
      const ChatMensaje(
        esUsuario: false,
        intencion: 'saludo',
        texto:
            '¡Hola! Soy el Asesor Inteligente de ApexAuto AI.\n'
            'Cuéntame sobre tu presupuesto, para qué usarás el vehículo '
            '(escuela, trabajo, viajes, familia o carga) y cuántos pasajeros viajarán. '
            'Con esos datos buscaré en nuestro catálogo el modelo ideal para ti.',
      ),
    );
  }

  final VehiculosRepository _repository;

  final List<ChatMensaje> _mensajes = [];
  List<ChatMensaje> get mensajes => List.unmodifiable(_mensajes);

  Map<String, dynamic> _contexto = {};
  Map<String, dynamic> get contexto => Map.unmodifiable(_contexto);

  bool _enviando = false;
  bool get enviando => _enviando;

  Future<void> enviar(String textoRaw) async {
    final texto = textoRaw.trim();
    if (texto.isEmpty || _enviando) return;

    _mensajes.add(ChatMensaje(esUsuario: true, texto: texto));
    _enviando = true;
    notifyListeners();

    try {
      final res = await _repository.enviarMensajeAsistente(
        mensaje: texto,
        contexto: _contexto,
      );
      _contexto = Map<String, dynamic>.from(res.contexto);
      _mensajes.add(
        ChatMensaje(
          esUsuario: false,
          texto: res.respuesta,
          intencion: res.intencion,
          vehiculos: res.vehiculosSugeridos,
          fuentesRag: res.fuentesRag,
        ),
      );
    } catch (e) {
      _mensajes.add(
        ChatMensaje(
          esUsuario: false,
          intencion: 'error_red',
          texto:
              'No pude conectarme con el servidor del asistente ($e). '
              'Verifica que Django esté corriendo en el puerto 8000 e intenta de nuevo.',
        ),
      );
    } finally {
      _enviando = false;
      notifyListeners();
    }
  }

  void reiniciarConversacion() {
    _contexto = {};
    _mensajes
      ..clear()
      ..add(
        const ChatMensaje(
          esUsuario: false,
          intencion: 'saludo',
          texto:
              'Conversación reiniciada. Indícame tu presupuesto en MXN, uso principal '
              '(escuela, trabajo, viajes, familia) y número de pasajeros.',
        ),
      );
    notifyListeners();
  }
}
