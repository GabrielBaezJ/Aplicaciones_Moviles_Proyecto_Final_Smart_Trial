import 'package:flutter/material.dart';

class AlertaBanner extends StatelessWidget {
  const AlertaBanner({super.key, required this.mensaje, this.icono = Icons.warning_amber_rounded});
  final String mensaje;
  final IconData icono;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: cs.errorContainer, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(icono, color: cs.onErrorContainer),
        const SizedBox(width: 10),
        Expanded(child: Text(mensaje, style: TextStyle(color: cs.onErrorContainer, fontWeight: FontWeight.w600))),
      ]),
    );
  }
}
