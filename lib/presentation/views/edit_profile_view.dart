import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/chat_provider.dart';
import '../theme/app_theme.dart';
import '../utils/chat_ui_utils.dart';

void _mostrarProximamente(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Próximamente'),
      duration: Duration(seconds: 1),
    ),
  );
}

Future<void> _editarTexto({
  required BuildContext context,
  required String titulo,
  required String valorActual,
  required int maxLength,
  required ValueChanged<String> onGuardar,
}) async {
  final controller = TextEditingController(text: valorActual);
  final nuevoValor = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 8,
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            maxLength: maxLength,
            textInputAction: TextInputAction.done,
            onSubmitted: (v) => Navigator.pop(sheetContext, v),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton(
              onPressed: () => Navigator.pop(sheetContext, controller.text),
              child: const Text('Guardar'),
            ),
          ),
        ],
      ),
    ),
  );

  if (nuevoValor != null && nuevoValor.trim().isNotEmpty) {
    onGuardar(nuevoValor.trim());
  }
}

class EditProfileView extends ConsumerWidget {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final yo = ref.watch(usuarioActualProvider);

    if (yo == null) {
      return const Scaffold(body: Center(child: Text('No hay usuario activo')));
    }

    final service = ref.read(firebaseServiceProvider);
    final nombre =
        ref.watch(nombreUsuarioProvider((yo.id, yo.nombre))).value ?? yo.nombre;
    final info = ref.watch(infoUsuarioProvider(yo.id)).value ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          Center(
            child: CircleAvatar(
              radius: 60,
              backgroundColor: avatarColorFor(yo.id),
              child: Text(
                inicialDe(nombre),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => _mostrarProximamente(context),
              child: const Text('Editar'),
            ),
          ),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Nombre'),
            subtitle: Text(nombre),
            onTap: () => _editarTexto(
              context: context,
              titulo: 'Tu nombre',
              valorActual: nombre,
              maxLength: 25,
              onGuardar: (nuevo) => service.actualizarNombre(yo.id, nuevo),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Info.'),
            subtitle: Text(
              info.isEmpty ? 'Completar sección Info.' : info,
              style: info.isEmpty
                  ? const TextStyle(color: kWhatsAppGreenAccent)
                  : null,
            ),
            onTap: () => _editarTexto(
              context: context,
              titulo: 'Info',
              valorActual: info,
              maxLength: 139,
              onGuardar: (nuevo) => service.actualizarInfo(yo.id, nuevo),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: const Text('Teléfono'),
            subtitle: const Text('No disponible en este demo'),
            onTap: () => _mostrarProximamente(context),
          ),
          ListTile(
            leading: const Icon(Icons.link),
            title: const Text('Enlaces'),
            subtitle: const Text('Agregar enlace'),
            onTap: () => _mostrarProximamente(context),
          ),
        ],
      ),
    );
  }
}
