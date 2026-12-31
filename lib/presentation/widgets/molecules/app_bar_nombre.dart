import 'package:flutter/material.dart';

/// Barra superior para nombres largos: el nombre pasa a otra línea en lugar de cortarse.
class AppBarNombre extends StatelessWidget implements PreferredSizeWidget {
  const AppBarNombre(this.nombre, {super.key, this.actions, this.automaticallyImplyLeading = true});

  final String nombre;
  final List<Widget>? actions;
  final bool automaticallyImplyLeading;

  static const _altura = 80.0;

  @override
  Size get preferredSize => const Size.fromHeight(_altura);

  @override
  Widget build(BuildContext context) {
    final estilo = Theme.of(context).appBarTheme.titleTextStyle;
    return AppBar(
      toolbarHeight: _altura,
      automaticallyImplyLeading: automaticallyImplyLeading,
      actions: actions,
      titleSpacing: 4,
      // Con letra muy grande en el celular, un tope mayor haría que el nombre no quepa.
      title: MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.1,
        child: Text(
          nombre,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: estilo?.copyWith(fontSize: 19, height: 1.15),
        ),
      ),
    );
  }
}
