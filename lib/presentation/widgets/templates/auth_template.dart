import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../organisms/mountain_background.dart';

class AuthTemplate extends StatelessWidget {
  const AuthTemplate({super.key, required this.titulo, required this.subtitulo, required this.formulario});
  final String titulo;
  final String subtitulo;
  final Widget formulario;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MountainBackground(
              colores: const [AppTheme.bosqueOscuro, AppTheme.bosque],
              radio: const BorderRadius.vertical(bottom: Radius.circular(36)),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 44),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: const Icon(Icons.hiking, size: 44, color: AppTheme.bosque),
                    ),
                    const SizedBox(height: 12),
                    Text('Smart Trails', style: t.headlineMedium?.copyWith(color: Colors.white)),
                    Text('Senderismo sin conexión', style: t.bodyLarge?.copyWith(color: Colors.white70)),
                  ]),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(titulo, style: t.headlineSmall),
                        const SizedBox(height: 4),
                        Text(subtitulo, style: t.bodyMedium?.copyWith(color: cs.onSurfaceVariant)),
                        const SizedBox(height: 20),
                        formulario,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
