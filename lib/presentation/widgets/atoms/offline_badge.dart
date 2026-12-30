import 'package:flutter/material.dart';

class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key, required this.disponible});
  final bool disponible;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final fondo = disponible ? cs.primaryContainer : cs.surfaceContainerHighest;
    final texto = disponible ? cs.onPrimaryContainer : cs.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(30)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(disponible ? Icons.offline_pin : Icons.cloud_download_outlined, size: 17, color: texto),
        const SizedBox(width: 6),
        Flexible(
          child: Text(disponible ? 'Disponible sin Internet' : 'Sin descargar',
              style: TextStyle(color: texto, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}
