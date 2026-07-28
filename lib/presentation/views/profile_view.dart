import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../providers/settings_provider.dart';
import '../theme/app_theme.dart';
import '../utils/chat_ui_utils.dart';
import 'edit_profile_view.dart';

void _mostrarProximamente(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Próximamente'),
      duration: Duration(seconds: 1),
    ),
  );
}

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  void _cerrarSesion(BuildContext context, WidgetRef ref) {
    ref.read(usuarioActualProvider.notifier).state = null;
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yo = ref.watch(usuarioActualProvider);
    final themeMode = ref.watch(themeModeProvider);

    if (yo == null) {
      return const Scaffold(body: Center(child: Text('No hay usuario activo')));
    }

    final nombre =
        ref.watch(nombreUsuarioProvider((yo.id, yo.nombre))).value ?? yo.nombre;
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code),
            onPressed: () => _mostrarProximamente(context),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _mostrarProximamente(context),
          ),
        ],
      ),
      body: ListView(
        children: [
          InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileView()),
            ),
            child: Container(
              padding: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: esOscuro ? const Color(0xFF202C33) : kWhatsAppBackground,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  CircleAvatar(
                    radius: 42,
                    backgroundColor: avatarColorFor(yo.id),
                    child: Text(
                      inicialDe(nombre),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        nombre,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.expand_more, size: 20),
                      const SizedBox(width: 6),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: kWhatsAppGreenAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ajustes',
                style: TextStyle(
                  fontSize: 13,
                  color: kWhatsAppIconGrey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.vpn_key_outlined),
            title: const Text('Cuenta'),
            subtitle: const Text('Notificaciones de seguridad, cambiar número'),
            onTap: () => _mostrarProximamente(context),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Privacidad'),
            subtitle: const Text('Bloquear contactos, mensajes temporales'),
            onTap: () => _mostrarProximamente(context),
          ),
          ListTile(
            leading: const Icon(Icons.face_retouching_natural_outlined),
            title: const Text('Avatar'),
            subtitle: const Text('Crear, editar, administrar foto del perfil'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const EditProfileView()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.perm_contact_cal_outlined),
            title: const Text('Listas'),
            subtitle: const Text('Administrar personas y grupos'),
            onTap: () => _mostrarProximamente(context),
          ),
          const Divider(height: 24),
          ListTile(
            leading: Icon(
              themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: const Text('Tema'),
            subtitle: Text(themeMode == ThemeMode.dark ? 'Oscuro' : 'Claro'),
            trailing: Switch(
              value: themeMode == ThemeMode.dark,
              onChanged: (activo) {
                ref.read(themeModeProvider.notifier).state = activo
                    ? ThemeMode.dark
                    : ThemeMode.light;
              },
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: const Text(
              'Cerrar sesión',
              style: TextStyle(color: Colors.redAccent),
            ),
            onTap: () => _cerrarSesion(context, ref),
          ),
        ],
      ),
    );
  }
}
