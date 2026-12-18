import 'package:flutter/material.dart';

class AuthTemplate extends StatelessWidget {
  const AuthTemplate({super.key, required this.titulo, required this.subtitulo, required this.formulario});
  final String titulo;
  final String subtitulo;
  final Widget formulario;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.hiking, size: 72, color: cs.primary),
                  const SizedBox(height: 8),
                  Text('Smart Trails',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                  Text('Senderismo sin conexión', textAlign: TextAlign.center, style: TextStyle(color: cs.outline)),
                  const SizedBox(height: 28),
                  Text(titulo, style: Theme.of(context).textTheme.titleLarge),
                  Text(subtitulo, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 20),
                  formulario,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
