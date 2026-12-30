import 'package:flutter/material.dart';

class StatText extends StatelessWidget {
  const StatText({super.key, required this.valor, required this.etiqueta, this.grande = false});
  final String valor;
  final String etiqueta;
  final bool grande;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(valor, style: (grande ? t.headlineMedium : t.titleLarge)?.copyWith(fontWeight: FontWeight.w800)),
        ),
        Text(etiqueta,
            textAlign: TextAlign.center,
            style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }
}
