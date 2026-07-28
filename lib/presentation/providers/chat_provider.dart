import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../data/services/firebase_service.dart';
import '../../domain/models/mensajes.dart';
import '../../domain/models/conversacion_resumen.dart';
import '../../domain/models/usuario.dart';

final firebaseServiceProvider = Provider<FirebaseService>(
  (ref) => FirebaseService(),
);

final mensajesProvider = StreamProvider.autoDispose
    .family<List<Mensaje>, String>((ref, conversationId) {
      final service = ref.read(firebaseServiceProvider);
      return service.recibirMensajes(conversationId);
    });

final resumenConversacionProvider = StreamProvider.autoDispose
    .family<ConversacionResumen?, String>((ref, conversationId) {
      final service = ref.read(firebaseServiceProvider);
      return service.observarResumen(conversationId);
    });

final usuarioActualProvider = StateProvider<Usuario?>((ref) => null);

final noLeidosProvider = StreamProvider.autoDispose
    .family<int, (String conversationId, String usuarioId)>((ref, args) {
      final service = ref.read(firebaseServiceProvider);
      return service.observarNoLeidos(args.$1, args.$2);
    });

final nombreUsuarioProvider = StreamProvider.autoDispose
    .family<String, (String usuarioId, String nombrePorDefecto)>((ref, args) {
      final service = ref.read(firebaseServiceProvider);
      return service.observarNombre(args.$1, args.$2);
    });

final infoUsuarioProvider = StreamProvider.autoDispose.family<String, String>((
  ref,
  usuarioId,
) {
  final service = ref.read(firebaseServiceProvider);
  return service.observarInfo(usuarioId);
});
