import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../utils/chat_ui_utils.dart';
import '../../domain/models/usuario.dart';
import 'chats_list_view.dart';

class UserSelectView extends ConsumerWidget {
  const UserSelectView({super.key});

  void _entrar(BuildContext context, WidgetRef ref, Usuario usuario) {
    ref.read(usuarioActualProvider.notifier).state = usuario;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatsListView()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('¿Quién eres?'), centerTitle: true),
      body: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: kUsuariosDemo.length,
        separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
        itemBuilder: (_, i) {
          final usuario = kUsuariosDemo[i];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 24,
              backgroundColor: avatarColorFor(usuario.id),
              child: Text(
                inicialDe(usuario.nombre),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            title: Text(
              usuario.nombre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            subtitle: const Text('Toca para entrar al chat'),
            trailing: const Icon(Icons.chevron_right, color: Colors.black38),
            onTap: () => _entrar(context, ref, usuario),
          );
        },
      ),
    );
  }
}
