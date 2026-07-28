import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../../data/services/firebase_service.dart';
import '../../domain/models/mensajes.dart';
import '../../domain/models/usuario.dart';
import '../../domain/utils/conversation_id.dart';
import '../theme/app_theme.dart';
import '../utils/chat_ui_utils.dart';
import '../widgets/chat_wallpaper_painter.dart';

void _mostrarProximamente(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Próximamente'),
      duration: Duration(seconds: 1),
    ),
  );
}

const _emojisComunes = [
  '😀',
  '😁',
  '😂',
  '🤣',
  '😊',
  '😍',
  '😘',
  '😜',
  '🤔',
  '😎',
  '😴',
  '😭',
  '😡',
  '👍',
  '👎',
  '👏',
  '🙏',
  '💪',
  '❤️',
  '💔',
  '🔥',
  '🎉',
  '✅',
  '❌',
  '😅',
  '🥳',
  '😇',
  '🤯',
  '🥺',
  '😱',
  '🙌',
  '🤝',
  '👀',
  '💯',
  '🎂',
  '🍕',
  '☕',
  '🐶',
  '🐱',
  '🌟',
];

void _mostrarSelectorEmojis(
  BuildContext context,
  TextEditingController controller,
) {
  showModalBottomSheet(
    context: context,
    showDragHandle: true,
    builder: (_) => SizedBox(
      height: 260,
      child: GridView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
        ),
        itemCount: _emojisComunes.length,
        itemBuilder: (_, i) {
          final emoji = _emojisComunes[i];
          return InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              final texto = controller.text + emoji;
              controller.value = TextEditingValue(
                text: texto,
                selection: TextSelection.collapsed(offset: texto.length),
              );
              Navigator.pop(context);
            },
            child: Center(
              child: Text(emoji, style: const TextStyle(fontSize: 26)),
            ),
          );
        },
      ),
    ),
  );
}

class ChatView extends ConsumerWidget {
  ChatView({super.key, required this.yo, required this.contacto});

  final TextEditingController controller = TextEditingController();
  final Usuario yo;
  final Usuario contacto;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationId = buildConversationId(yo.id, contacto.id);
    final mensajesAsync = ref.watch(mensajesProvider(conversationId));
    final service = ref.read(firebaseServiceProvider);
    final chatColors = Theme.of(context).extension<ChatColors>()!;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    final nombreContacto =
        ref
            .watch(nombreUsuarioProvider((contacto.id, contacto.nombre)))
            .value ??
        contacto.nombre;

    return Scaffold(
      backgroundColor: chatColors.chatBackground,
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: avatarColorFor(contacto.id),
              child: Text(
                inicialDe(nombreContacto),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  nombreContacto,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'en línea',
                  style: TextStyle(
                    fontSize: 12,
                    color: kWhatsAppIconGrey.withValues(
                      alpha: esOscuro ? 0.8 : 1,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.videocam_outlined),
            onPressed: () => _mostrarProximamente(context),
          ),
          IconButton(
            icon: const Icon(Icons.call_outlined),
            onPressed: () => _mostrarProximamente(context),
          ),
        ],
      ),
      body: Column(
        children: [
          //  MENSAJES
          Expanded(
            child: CustomPaint(
              painter: ChatWallpaperPainter(
                color: esOscuro
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.black.withValues(alpha: 0.04),
              ),
              child: mensajesAsync.when(
                data: (mensajes) => _MessageList(
                  key: ValueKey(conversationId),
                  mensajes: mensajes,
                  yo: yo,
                  contacto: contacto,
                  nombreContacto: nombreContacto,
                  chatColors: chatColors,
                  conversationId: conversationId,
                  service: service,
                ),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
              ),
            ),
          ),

          // INPUT DE MENSAJE
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(Icons.add, color: kWhatsAppIconGrey),
                    onPressed: () => _mostrarProximamente(context),
                  ),
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: esOscuro
                            ? const Color(0xFF2A3942)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.only(left: 4, right: 4),
                      child: TextField(
                        controller: controller,
                        minLines: 1,
                        maxLines: 5,
                        decoration: InputDecoration(
                          hintText: 'Escribe un mensaje...',
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 12,
                          ),
                          prefixIcon: IconButton(
                            icon: Icon(
                              Icons.emoji_emotions_outlined,
                              color: kWhatsAppIconGrey,
                            ),
                            onPressed: () =>
                                _mostrarSelectorEmojis(context, controller),
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.camera_alt_outlined,
                      color: kWhatsAppIconGrey,
                    ),
                    onPressed: () => _mostrarProximamente(context),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, child) {
                      final habilitado = value.text.trim().isNotEmpty;
                      return Material(
                        color: kWhatsAppGreenAccent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            if (!habilitado) {
                              _mostrarProximamente(context);
                              return;
                            }
                            service.enviarMensaje(
                              conversationId,
                              Mensaje(
                                texto: controller.text.trim(),
                                autorId: yo.id,
                                timestamp:
                                    DateTime.now().millisecondsSinceEpoch,
                              ),
                            );
                            controller.clear();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Icon(
                              habilitado ? Icons.send : Icons.mic,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

bool _esMismoDia(int a, int b) {
  final da = DateTime.fromMillisecondsSinceEpoch(a);
  final db = DateTime.fromMillisecondsSinceEpoch(b);
  return da.year == db.year && da.month == db.month && da.day == db.day;
}

String _etiquetaFecha(int timestamp) {
  final hoy = DateTime.now().millisecondsSinceEpoch;
  final ayer = DateTime.now()
      .subtract(const Duration(days: 1))
      .millisecondsSinceEpoch;
  if (_esMismoDia(timestamp, hoy)) return 'Hoy';
  if (_esMismoDia(timestamp, ayer)) return 'Ayer';
  final fecha = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
}

class _MessageList extends StatefulWidget {
  const _MessageList({
    required Key key,
    required this.mensajes,
    required this.yo,
    required this.contacto,
    required this.nombreContacto,
    required this.chatColors,
    required this.conversationId,
    required this.service,
  }) : super(key: key);

  final List<Mensaje> mensajes;
  final Usuario yo;
  final Usuario contacto;
  final String nombreContacto;
  final ChatColors chatColors;
  final String conversationId;
  final FirebaseService service;

  @override
  State<_MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<_MessageList> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _scrollController = ScrollController();
  late final List<Mensaje> _mensajes;
  bool _mostrarBotonAbajo = false;

  @override
  void initState() {
    super.initState();
    _mensajes = List.of(widget.mensajes);
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollToBottom(animar: false);
      _marcarComoLeidosSiHaceFalta(_mensajes);
    });
  }

  @override
  void didUpdateWidget(covariant _MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final nuevos = widget.mensajes;
    if (nuevos.length > _mensajes.length) {
      final estabaAbajo = _cercaDelFinal();
      for (var i = _mensajes.length; i < nuevos.length; i++) {
        _mensajes.add(nuevos[i]);
        _listKey.currentState?.insertItem(
          i,
          duration: const Duration(milliseconds: 250),
        );
      }
      if (estabaAbajo) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
      }
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _marcarComoLeidosSiHaceFalta(_mensajes),
      );
    }
  }

  void _marcarComoLeidosSiHaceFalta(List<Mensaje> mensajes) {
    final pendientes = mensajes
        .where(
          (m) => m.autorId == widget.contacto.id && m.id != null && !m.leido,
        )
        .map((m) => m.id!)
        .toList();
    if (pendientes.isNotEmpty) {
      widget.service.marcarComoLeidos(widget.conversationId, pendientes);
    }
    widget.service.reiniciarNoLeidos(widget.conversationId, widget.yo.id);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  bool _cercaDelFinal() {
    if (!_scrollController.hasClients) return true;
    final pos = _scrollController.position;
    return pos.maxScrollExtent - pos.pixels < 120;
  }

  void _onScroll() {
    final mostrar = !_cercaDelFinal();
    if (mostrar != _mostrarBotonAbajo) {
      setState(() => _mostrarBotonAbajo = mostrar);
    }
  }

  void _scrollToBottom({bool animar = true}) {
    if (!_scrollController.hasClients) return;
    final destino = _scrollController.position.maxScrollExtent;
    if (animar) {
      _scrollController.animateTo(
        destino,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      _scrollController.jumpTo(destino);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            const _BannerCifrado(),
            Expanded(
              child: AnimatedList(
                key: _listKey,
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
                initialItemCount: _mensajes.length,
                itemBuilder: (context, index, animation) {
                  final m = _mensajes[index];
                  final esMio = m.autorId == widget.yo.id;
                  final mostrarFecha =
                      index == 0 ||
                      !_esMismoDia(m.timestamp, _mensajes[index - 1].timestamp);

                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: animation.drive(
                        Tween<Offset>(
                          begin: const Offset(0, 0.12),
                          end: Offset.zero,
                        ).chain(CurveTween(curve: Curves.easeOut)),
                      ),
                      child: Column(
                        children: [
                          if (mostrarFecha)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        Theme.of(context).brightness ==
                                            Brightness.dark
                                        ? Colors.white12
                                        : Colors.black12,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    _etiquetaFecha(m.timestamp),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: widget.chatColors.timestampText,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          _Burbuja(
                            mensaje: m,
                            esMio: esMio,
                            nombreContacto: widget.nombreContacto,
                            chatColors: widget.chatColors,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        if (_mostrarBotonAbajo)
          Positioned(
            right: 12,
            bottom: 12,
            child: FloatingActionButton.small(
              heroTag: 'scrollToBottom',
              backgroundColor: kWhatsAppGreenAccent,
              onPressed: () => _scrollToBottom(),
              child: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
            ),
          ),
      ],
    );
  }
}

class _Burbuja extends StatelessWidget {
  const _Burbuja({
    required this.mensaje,
    required this.esMio,
    required this.nombreContacto,
    required this.chatColors,
  });

  final Mensaje mensaje;
  final bool esMio;
  final String nombreContacto;
  final ChatColors chatColors;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.fromLTRB(10, 8, 8, 6),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: esMio ? chatColors.bubbleMine : chatColors.bubbleOther,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(10),
            topRight: const Radius.circular(10),
            bottomLeft: Radius.circular(esMio ? 10 : 0),
            bottomRight: Radius.circular(esMio ? 0 : 10),
          ),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!esMio)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  nombreContacto,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: chatColors.authorNameText,
                  ),
                ),
              ),
            Text(
              mensaje.texto,
              style: TextStyle(color: chatColors.messageText, fontSize: 16),
            ),
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.bottomRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    formatHora(mensaje.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: chatColors.timestampText,
                    ),
                  ),
                  if (esMio) ...[
                    const SizedBox(width: 3),
                    _IconoEstado(
                      mensaje: mensaje,
                      colorPorDefecto: chatColors.timestampText,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconoEstado extends StatelessWidget {
  const _IconoEstado({required this.mensaje, required this.colorPorDefecto});

  final Mensaje mensaje;
  final Color colorPorDefecto;

  static const _azulLeido = Color(0xFF53BDEB);

  @override
  Widget build(BuildContext context) {
    if (mensaje.leido) {
      return const Icon(Icons.done_all, size: 15, color: _azulLeido);
    }
    if (mensaje.entregado) {
      return Icon(Icons.done_all, size: 15, color: colorPorDefecto);
    }
    return Icon(Icons.done, size: 15, color: colorPorDefecto);
  }
}

class _BannerCifrado extends StatelessWidget {
  const _BannerCifrado();

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 4),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: esOscuro ? const Color(0xFF2A2416) : const Color(0xFFFFF3CB),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.lock_outline,
              size: 14,
              color: esOscuro ? Colors.amber.shade200 : const Color(0xFF7A6A2E),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                'Los mensajes están cifrados de extremo a extremo. Nadie fuera de este chat, ni siquiera WhatsChat, puede leerlos.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: esOscuro
                      ? Colors.amber.shade100
                      : const Color(0xFF7A6A2E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
