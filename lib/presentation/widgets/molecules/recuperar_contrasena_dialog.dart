import 'package:flutter/material.dart';

import '../../../core/utils/validators.dart';

/// Pide el correo y envía el enlace para crear una contraseña nueva.
class RecuperarContrasenaDialog extends StatefulWidget {
  const RecuperarContrasenaDialog({super.key, required this.enviar, this.correoInicial = ''});

  /// Devuelve null si se envió, o el mensaje de error.
  final Future<String?> Function(String correo) enviar;
  final String correoInicial;

  @override
  State<RecuperarContrasenaDialog> createState() => _RecuperarContrasenaDialogState();
}

class _RecuperarContrasenaDialogState extends State<RecuperarContrasenaDialog> {
  final _key = GlobalKey<FormState>();
  late final _correo = TextEditingController(text: widget.correoInicial.trim());
  bool _enviando = false;
  bool _enviado = false;
  String? _error;

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    if (_enviando || !_key.currentState!.validate()) return;
    setState(() {
      _enviando = true;
      _error = null;
    });
    final error = await widget.enviar(_correo.text);
    if (!mounted) return;
    setState(() {
      _enviando = false;
      _error = error;
      _enviado = error == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(_enviado ? 'Revisa tu correo' : 'Recuperar contraseña'),
      content: _enviado
          ? Text('Si ${_correo.text.trim()} está registrado, recibirás un enlace para crear '
              'una contraseña nueva. Mira también la carpeta de correo no deseado.')
          : Form(
              key: _key,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Text('Escribe tu correo y te enviaremos un enlace.'),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _correo,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Correo electrónico'),
                  validator: Validators.email,
                  onFieldSubmitted: (_) => _enviar(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                ],
              ]),
            ),
      actions: _enviado
          ? [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Entendido'))]
          : [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
              FilledButton(
                onPressed: _enviando ? null : _enviar,
                child: Text(_enviando ? 'Enviando…' : 'Enviar enlace'),
              ),
            ],
    );
  }
}
