import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../viewmodels/sync_viewmodel.dart';

/// Indica el modo sin conexión (la app sigue 100 % funcional).
class ConnectionBanner extends StatelessWidget {
  const ConnectionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final sync = context.watch<SyncViewModel>();
    if (sync.enLinea) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: cs.tertiaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(children: [
        Icon(Icons.airplanemode_active, size: 18, color: cs.onTertiaryContainer),
        const SizedBox(width: 8),
        Expanded(
          child: Text('Modo sin conexión: tus datos se guardan en el teléfono y se sincronizarán después.',
              style: TextStyle(color: cs.onTertiaryContainer, fontSize: 12)),
        ),
      ]),
    );
  }
}
