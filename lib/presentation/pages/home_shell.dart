import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/grabacion_viewmodel.dart';
import '../viewmodels/sync_viewmodel.dart';

/// Contenedor con navegación inferior (Senderos, Historial, Emergencia, Perfil).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.read<SyncViewModel>(); // activa la sincronización automática
      final uid = context.read<AuthViewModel>().usuario?.uid;
      if (uid == null) return;
      final g = context.read<GrabacionViewModel>();
      await g.recuperarPendiente(uid);
      if (mounted && g.recuperado) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Se recuperó un recorrido que quedó abierto. Lo encontrarás en el historial.'),
        ));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.shell;
    return Scaffold(
      body: s,
      bottomNavigationBar: NavigationBar(
        selectedIndex: s.currentIndex,
        onDestinationSelected: (i) => s.goBranch(i, initialLocation: i == s.currentIndex),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.terrain_outlined), selectedIcon: Icon(Icons.terrain), label: 'Senderos'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Historial'),
          NavigationDestination(
              icon: Icon(Icons.emergency_outlined), selectedIcon: Icon(Icons.emergency), label: 'Emergencia'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
