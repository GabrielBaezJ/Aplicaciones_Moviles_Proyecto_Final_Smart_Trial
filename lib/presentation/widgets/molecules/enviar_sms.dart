import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/utils/sms.dart';
import '../../../domain/entities/contacto_emergencia.dart';
import '../../../domain/repositories/emergencia_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';

/// Pregunta a quién escribir y abre la app de mensajes con [texto] ya escrito.
Future<void> enviarPorSms(BuildContext context, String texto) async {
  final uid = context.read<AuthViewModel>().usuario?.uid;
  final repo = context.read<EmergenciaRepository>();
  final mensajes = ScaffoldMessenger.of(context);
  var contactos = <ContactoEmergencia>[];
  if (uid != null) {
    try {
      contactos = await repo.contactos(uid);
    } catch (_) {} // sin contactos se elige el número en la app de mensajes
  }
  if (!context.mounted) return;

  var telefono = '';
  if (contactos.isNotEmpty) {
    final elegido = await elegirDestinatario(context, contactos);
    if (elegido == null) return;
    telefono = elegido;
  }

  var abierto = false;
  try {
    abierto = await launchUrl(Sms.uri(texto, telefono: telefono));
  } catch (_) {}
  if (!abierto) {
    mensajes.showSnackBar(const SnackBar(content: Text('No se pudo abrir la app de mensajes.')));
  }
}

/// Devuelve el teléfono elegido, '' para otro número, o null si se cierra.
Future<String?> elegirDestinatario(BuildContext context, List<ContactoEmergencia> contactos) {
  return showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (c) => SafeArea(
      child: ListView(shrinkWrap: true, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text('¿A quién se lo envías?', style: Theme.of(c).textTheme.titleMedium),
        ),
        for (final x in contactos)
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(x.nombre),
            subtitle: Text(x.telefono),
            onTap: () => Navigator.pop(c, x.telefono),
          ),
        ListTile(
          leading: const Icon(Icons.dialpad),
          title: const Text('Otro número'),
          subtitle: const Text('Lo eliges en la app de mensajes'),
          onTap: () => Navigator.pop(c, ''),
        ),
      ]),
    ),
  );
}
