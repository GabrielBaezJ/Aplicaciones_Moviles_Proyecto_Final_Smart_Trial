import 'package:flutter/material.dart';

import '../molecules/connection_banner.dart';

/// Plantilla de pantalla con barra, banner de conexión y cuerpo.
class SeccionTemplate extends StatelessWidget {
  const SeccionTemplate({
    super.key,
    required this.titulo,
    required this.cuerpo,
    this.acciones = const [],
    this.fab,
    this.mostrarBanner = true,
  });
  final String titulo;
  final Widget cuerpo;
  final List<Widget> acciones;
  final Widget? fab;
  final bool mostrarBanner;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo), actions: acciones),
      floatingActionButton: fab,
      body: Column(children: [
        if (mostrarBanner) const ConnectionBanner(),
        Expanded(child: cuerpo),
      ]),
    );
  }
}
