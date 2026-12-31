import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/pages/brujula_page.dart';
import '../../presentation/pages/catalogo_page.dart';
import '../../presentation/pages/emergencia_page.dart';
import '../../presentation/pages/ficha_medica_page.dart';
import '../../presentation/pages/grabacion_page.dart';
import '../../presentation/pages/historial_page.dart';
import '../../presentation/pages/home_shell.dart';
import '../../presentation/pages/login_page.dart';
import '../../presentation/pages/perfil_page.dart';
import '../../presentation/pages/recorrido_detalle_page.dart';
import '../../presentation/pages/registro_page.dart';
import '../../presentation/pages/sendero_detalle_page.dart';
import '../../presentation/pages/sendero_mapa_page.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';

/// Navegación declarativa con GoRouter y guardia de autenticación.
GoRouter crearRouter(AuthViewModel auth) => GoRouter(
      initialLocation: '/',
      refreshListenable: auth,
      redirect: (context, state) {
        final loc = state.matchedLocation;
        final publica = loc == '/login' || loc == '/registro';
        if (!auth.autenticado) return publica ? null : '/login';
        if (publica) return '/';
        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
        GoRoute(path: '/registro', builder: (_, __) => const RegistroPage()),
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => HomeShell(shell: shell),
          branches: [
            StatefulShellBranch(routes: [GoRoute(path: '/', builder: (_, __) => const CatalogoPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/historial', builder: (_, __) => const HistorialPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/emergencia', builder: (_, __) => const EmergenciaPage())]),
            StatefulShellBranch(routes: [GoRoute(path: '/perfil', builder: (_, __) => const PerfilPage())]),
          ],
        ),
        GoRoute(
          path: '/sendero/:id',
          builder: (_, s) => SenderoDetallePage(senderoId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/sendero/:id/mapa',
          builder: (_, s) => SenderoMapaPage(senderoId: s.pathParameters['id']!),
        ),
        GoRoute(
          path: '/grabacion',
          builder: (_, s) => GrabacionPage(senderoId: s.uri.queryParameters['sendero']),
        ),
        GoRoute(
          path: '/recorrido/:id',
          builder: (_, s) => RecorridoDetallePage(recorridoId: s.pathParameters['id']!),
        ),
        GoRoute(path: '/brujula', builder: (_, __) => const BrujulaPage()),
        GoRoute(path: '/ficha-medica', builder: (_, __) => const FichaMedicaPage()),
      ],
      errorBuilder: (_, state) => Scaffold(body: Center(child: Text('Ruta no encontrada: ${state.uri}'))),
    );
