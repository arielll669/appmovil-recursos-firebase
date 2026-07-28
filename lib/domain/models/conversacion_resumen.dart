class ConversacionResumen {
  final String ultimoMensaje;
  final int ultimoTimestamp;
  final String autorUltimoMensaje;

  ConversacionResumen({
    required this.ultimoMensaje,
    required this.ultimoTimestamp,
    required this.autorUltimoMensaje,
  });

  factory ConversacionResumen.fromJson(Map<dynamic, dynamic> json) {
    return ConversacionResumen(
      ultimoMensaje: json['ultimoMensaje'] ?? '',
      ultimoTimestamp: json['ultimoTimestamp'] ?? 0,
      autorUltimoMensaje: json['autorUltimoMensaje'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ultimoMensaje': ultimoMensaje,
      'ultimoTimestamp': ultimoTimestamp,
      'autorUltimoMensaje': autorUltimoMensaje,
    };
  }
}
