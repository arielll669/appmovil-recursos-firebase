String buildConversationId(String usuarioIdA, String usuarioIdB) {
  final ids = [usuarioIdA, usuarioIdB]..sort();
  return ids.join('_');
}
