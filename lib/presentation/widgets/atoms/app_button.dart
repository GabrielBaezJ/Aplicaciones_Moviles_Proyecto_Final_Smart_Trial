import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

enum AppButtonTipo { primario, tonal, peligro, peligroSuave, contorno }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.etiqueta,
    required this.onPressed,
    this.icono,
    this.cargando = false,
    this.tipo = AppButtonTipo.primario,
  });

  final String etiqueta;
  final VoidCallback? onPressed;
  final IconData? icono;
  final bool cargando;
  final AppButtonTipo tipo;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hijo = cargando
        ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) ...[Icon(icono, size: 22), const SizedBox(width: 8)],
              Flexible(child: Text(etiqueta, textAlign: TextAlign.center)),
            ],
          );
    final accion = cargando ? null : onPressed;
    final boton = switch (tipo) {
      AppButtonTipo.primario => FilledButton(onPressed: accion, child: hijo),
      AppButtonTipo.tonal => FilledButton.tonal(onPressed: accion, child: hijo),
      AppButtonTipo.peligro => FilledButton(
          onPressed: accion,
          style: FilledButton.styleFrom(backgroundColor: AppTheme.rojo, foregroundColor: Colors.white),
          child: hijo,
        ),
      AppButtonTipo.peligroSuave => FilledButton(
          onPressed: accion,
          style: FilledButton.styleFrom(backgroundColor: cs.errorContainer, foregroundColor: cs.onErrorContainer),
          child: hijo,
        ),
      AppButtonTipo.contorno => OutlinedButton(onPressed: accion, child: hijo),
    };
    return SizedBox(width: double.infinity, child: boton);
  }
}
