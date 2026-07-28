import 'package:firebase_database/firebase_database.dart';

import '../../domain/models/mensajes.dart';
import '../../domain/models/conversacion_resumen.dart';

class FirebaseService {
  final DatabaseReference _raiz = FirebaseDatabase.instance.ref(
    'conversaciones',
  );
  final DatabaseReference _usuarios = FirebaseDatabase.instance.ref('usuarios');

  //  Nombre visible de un usuario (con override editable por el propio usuario)
  Stream<String> observarNombre(String usuarioId, String nombrePorDefecto) {
    return _usuarios.child(usuarioId).child('nombre').onValue.map((event) {
      final valor = event.snapshot.value as String?;
      return (valor == null || valor.trim().isEmpty) ? nombrePorDefecto : valor;
    });
  }

  Future<void> actualizarNombre(String usuarioId, String nombre) async {
    await _usuarios.child(usuarioId).child('nombre').set(nombre);
  }

  //  Info/estado del usuario (texto corto tipo "Disponible")
  Stream<String> observarInfo(String usuarioId) {
    return _usuarios.child(usuarioId).child('info').onValue.map((event) {
      return (event.snapshot.value as String?) ?? '';
    });
  }

  Future<void> actualizarInfo(String usuarioId, String info) async {
    await _usuarios.child(usuarioId).child('info').set(info);
  }

  //  Enviar mensaje a una conversación específica
  Future<void> enviarMensaje(String conversationId, Mensaje mensaje) async {
    final conversacionRef = _raiz.child(conversationId);
    await conversacionRef.child('mensajes').push().set(mensaje.toJson());
    await conversacionRef
        .child('metadata')
        .set(
          ConversacionResumen(
            ultimoMensaje: mensaje.texto,
            ultimoTimestamp: mensaje.timestamp,
            autorUltimoMensaje: mensaje.autorId,
          ).toJson(),
        );

    final receptorId = conversationId
        .split('_')
        .firstWhere(
          (id) => id != mensaje.autorId,
          orElse: () => mensaje.autorId,
        );
    await conversacionRef
        .child('noLeidos')
        .child(receptorId)
        .set(ServerValue.increment(1));
  }

  //  Stream con la cantidad de mensajes no leídos que tiene un usuario en una conversación
  Stream<int> observarNoLeidos(String conversationId, String usuarioId) {
    return _raiz
        .child(conversationId)
        .child('noLeidos')
        .child(usuarioId)
        .onValue
        .map((event) {
          return (event.snapshot.value as num?)?.toInt() ?? 0;
        });
  }

  //  Reinicia el contador de no leídos de un usuario en una conversación
  Future<void> reiniciarNoLeidos(
    String conversationId,
    String usuarioId,
  ) async {
    await _raiz.child(conversationId).child('noLeidos').child(usuarioId).set(0);
  }

  //  Stream de mensajes en tiempo real de una conversación
  Stream<List<Mensaje>> recibirMensajes(String conversationId) {
    return _raiz.child(conversationId).child('mensajes').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;

      if (data == null) return [];

      final mensajes = data.entries
          .map(
            (e) => Mensaje.fromJson(
              e.value as Map<dynamic, dynamic>,
              id: e.key as String,
            ),
          )
          .toList();

      mensajes.sort((a, b) => a.timestamp.compareTo(b.timestamp));
      return mensajes;
    });
  }

  //  Marca como leídos los mensajes indicados (el destinatario los acaba de ver)
  Future<void> marcarComoLeidos(
    String conversationId,
    List<String> mensajeIds,
  ) async {
    if (mensajeIds.isEmpty) return;
    final updates = <String, dynamic>{
      for (final id in mensajeIds) 'mensajes/$id/leido': true,
    };
    await _raiz.child(conversationId).update(updates);
  }

  //  Stream de la vista previa (último mensaje) de una conversación
  Stream<ConversacionResumen?> observarResumen(String conversationId) {
    return _raiz.child(conversationId).child('metadata').onValue.map((event) {
      final data = event.snapshot.value as Map<dynamic, dynamic>?;
      if (data == null) return null;
      return ConversacionResumen.fromJson(data);
    });
  }
}
