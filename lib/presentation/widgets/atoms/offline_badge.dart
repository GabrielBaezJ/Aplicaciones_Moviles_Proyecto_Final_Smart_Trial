import 'package:flutter/material.dart';

class OfflineBadge extends StatelessWidget {
  const OfflineBadge({super.key, required this.disponible});
  final bool disponible;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(disponible ? Icons.offline_pin : Icons.cloud_download_outlined, size: 18,
          color: disponible ? cs.primary : cs.outline),
      label: Text(disponible ? 'Disponible offline' : 'Sin descargar'),
      visualDensity: VisualDensity.compact,
    );
  }
}
