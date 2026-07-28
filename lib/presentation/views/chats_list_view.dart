import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../providers/settings_provider.dart';
import '../utils/chat_ui_utils.dart';
import '../theme/app_theme.dart';
import '../../domain/models/usuario.dart';
import '../../domain/utils/conversation_id.dart';
import 'chat_view.dart';
import 'profile_view.dart';

class ChatsListView extends ConsumerStatefulWidget {
  const ChatsListView({super.key});

  @override
  ConsumerState<ChatsListView> createState() => _ChatsListViewState();
}

class _ChatsListViewState extends ConsumerState<ChatsListView> {
  final _busquedaController = TextEditingController();
  String _busqueda = '';

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _proximamente() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Próximamente'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _abrirChat(Usuario yo, Usuario contacto) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatView(yo: yo, contacto: contacto),
      ),
    );
  }

  void _mostrarSelectorDeContacto(Usuario yo, List<Usuario> contactos) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Text(
                'Nuevo chat',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            for (final contacto in contactos)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: avatarColorFor(contacto.id),
                  child: Text(
                    inicialDe(contacto.nombre),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                title: Text(contacto.nombre),
                onTap: () {
                  Navigator.pop(context);
                  _abrirChat(yo, contacto);
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final yo = ref.watch(usuarioActualProvider);

    if (yo == null) {
      return const Scaffold(body: Center(child: Text('No hay usuario activo')));
    }

    final todosLosContactos = kUsuariosDemo
        .where((u) => u.id != yo.id)
        .toList();
    final contactos = _busqueda.isEmpty
        ? todosLosContactos
        : todosLosContactos
              .where(
                (u) => u.nombre.toLowerCase().contains(_busqueda.toLowerCase()),
              )
              .toList();
    final themeMode = ref.watch(themeModeProvider);
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Text(
          'WhatsChat',
          style: TextStyle(
            color: esOscuro ? kWhatsAppGreenAccent : kWhatsAppGreenAppBar,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: _proximamente,
          ),
          IconButton(
            tooltip: 'Cambiar tema',
            icon: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: () {
              ref
                  .read(themeModeProvider.notifier)
                  .state = themeMode == ThemeMode.dark
                  ? ThemeMode.light
                  : ThemeMode.dark;
            },
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _proximamente,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: Container(
              decoration: BoxDecoration(
                color: esOscuro
                    ? const Color(0xFF202C33)
                    : const Color(0xFFF0F2F5),
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: TextField(
                controller: _busquedaController,
                onChanged: (v) => setState(() => _busqueda = v),
                decoration: const InputDecoration(
                  icon: Icon(Icons.search, color: kWhatsAppIconGrey),
                  hintText: 'Buscar chats',
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: const [
                _ChipEstatico(label: 'Todos', seleccionado: true),
                SizedBox(width: 8),
                _ChipEstatico(label: 'Grupos', seleccionado: false),
                SizedBox(width: 8),
                _ChipEstatico(label: 'Archivados', seleccionado: false),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: contactos.isEmpty
                ? const Center(child: Text('Sin resultados'))
                : ListView.separated(
                    itemCount: contactos.length,
                    separatorBuilder: (_, _) =>
                        const Divider(height: 1, indent: 78),
                    itemBuilder: (_, i) {
                      return _ContactRow(
                        yo: yo,
                        contacto: contactos[i],
                        onTap: () => _abrirChat(yo, contactos[i]),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kWhatsAppGreenAccent,
        onPressed: () => _mostrarSelectorDeContacto(yo, todosLosContactos),
        child: const Icon(Icons.chat, color: Colors.white),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) {
          if (i == 4) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileView()),
            );
          } else if (i != 0) {
            _proximamente();
          }
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          const NavigationDestination(
            icon: Icon(Icons.donut_large_outlined),
            label: 'Novedades',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            label: 'Comunidades',
          ),
          const NavigationDestination(
            icon: Icon(Icons.call_outlined),
            label: 'Llamadas',
          ),
          NavigationDestination(
            icon: CircleAvatar(
              radius: 12,
              backgroundColor: avatarColorFor(yo.id),
              child: Text(
                inicialDe(yo.nombre),
                style: const TextStyle(fontSize: 10, color: Colors.white),
              ),
            ),
            label: 'Tú',
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends ConsumerWidget {
  const _ContactRow({
    required this.yo,
    required this.contacto,
    required this.onTap,
  });

  final Usuario yo;
  final Usuario contacto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversationId = buildConversationId(yo.id, contacto.id);
    final resumen = ref
        .watch(resumenConversacionProvider(conversationId))
        .value;
    final noLeidos =
        ref.watch(noLeidosProvider((conversationId, yo.id))).value ?? 0;
    final nombreContacto =
        ref
            .watch(nombreUsuarioProvider((contacto.id, contacto.nombre)))
            .value ??
        contacto.nombre;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: avatarColorFor(contacto.id),
        child: Text(
          inicialDe(nombreContacto),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      title: Text(
        nombreContacto,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        resumen?.ultimoMensaje ?? 'Di hola 👋',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: noLeidos > 0
            ? TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              )
            : null,
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (resumen != null)
            Text(
              formatHora(resumen.ultimoTimestamp),
              style: TextStyle(
                fontSize: 12,
                color: noLeidos > 0
                    ? kWhatsAppGreenAccent
                    : Theme.of(context).colorScheme.onSurfaceVariant,
                fontWeight: noLeidos > 0 ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          const SizedBox(height: 6),
          if (noLeidos > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              constraints: const BoxConstraints(minWidth: 20),
              decoration: const BoxDecoration(
                color: kWhatsAppGreenAccent,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$noLeidos',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _ChipEstatico extends StatelessWidget {
  const _ChipEstatico({required this.label, required this.seleccionado});

  final String label;
  final bool seleccionado;

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: seleccionado
            ? kWhatsAppGreenAccent.withValues(alpha: esOscuro ? 0.25 : 0.15)
            : Colors.transparent,
        border: Border.all(
          color: seleccionado
              ? kWhatsAppGreenAccent
              : (esOscuro ? Colors.white24 : Colors.black26),
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          color: seleccionado
              ? (esOscuro ? kWhatsAppGreenAccent : kWhatsAppGreenAppBar)
              : (esOscuro ? Colors.white70 : Colors.black87),
          fontWeight: seleccionado ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}
