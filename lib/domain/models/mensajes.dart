class Mensaje {
  final String? id;
  final String texto;
  final String autorId;
  final int timestamp;
  final bool entregado;
  final bool leido;

  Mensaje({
    this.id,
    required this.texto,
    required this.autorId,
    required this.timestamp,
    this.entregado = true,
    this.leido = false,
  });

  factory Mensaje.fromJson(Map<dynamic, dynamic> json, {String? id}) {
    return Mensaje(
      id: id,
      texto: json['texto'] ?? '',
      autorId: json['autorId'] ?? '',
      timestamp: json['timestamp'] ?? 0,
      entregado: json['entregado'] ?? false,
      leido: json['leido'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'texto': texto,
      'autorId': autorId,
      'timestamp': timestamp,
      'entregado': entregado,
      'leido': leido,
    };
  }
}
