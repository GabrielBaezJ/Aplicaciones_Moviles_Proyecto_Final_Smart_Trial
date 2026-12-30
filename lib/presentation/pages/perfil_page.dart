import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../viewmodels/ajustes_viewmodel.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/sync_viewmodel.dart';
import '../widgets/atoms/app_button.dart';
import '../widgets/organisms/mountain_background.dart';
import '../widgets/templates/seccion_template.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final sync = context.watch<SyncViewModel>();
    final ajustes = context.watch<AjustesViewModel>();
    final u = auth.usuario;
    final t = Theme.of(context).textTheme;

    return SeccionTemplate(
      titulo: 'Perfil',
      cuerpo: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MountainBackground(
            colores: const [AppTheme.bosqueOscuro, AppTheme.bosque],
            radio: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 26),
              child: Row(children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.bosque,
                  child: Text(
                    (u?.nombre.trim().isNotEmpty ?? false) ? u!.nombre.trim()[0].toUpperCase() : '?',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(u?.nombre ?? '—', style: t.titleLarge?.copyWith(color: Colors.white)),
                    Text(u?.email ?? '', style: t.bodyMedium?.copyWith(color: Colors.white70)),
                  ]),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Icon(sync.enLinea ? Icons.cloud_done : Icons.cloud_off),
                  const SizedBox(width: 8),
                  Text(sync.enLinea ? 'Con conexión' : 'Sin conexión', style: t.titleSmall),
                ]),
                const SizedBox(height: 6),
                Text('Última sincronización: ${sync.ultimaSync == null ? 'nunca' : Fmt.fecha(sync.ultimaSync!)}'),
                if (sync.mensaje != null) ...[const SizedBox(height: 6), Text(sync.mensaje!, style: t.bodySmall)],
                const SizedBox(height: 12),
                AppButton(
                  etiqueta: 'Sincronizar ahora',
                  icono: Icons.sync,
                  tipo: AppButtonTipo.tonal,
                  cargando: sync.sincronizando,
                  onPressed: sync.enLinea ? sync.sincronizar : null,
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Alerta de desviación', style: t.titleSmall),
                Text('Avisar si me alejo más de ${ajustes.umbralDesvioM.round()} m del sendero', style: t.bodySmall),
                Slider(
                  min: 30,
                  max: 200,
                  divisions: 17,
                  value: ajustes.umbralDesvioM.clamp(30, 200).toDouble(),
                  label: '${ajustes.umbralDesvioM.round()} m',
                  onChanged: ajustes.cambiarUmbral,
                ),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.cloud_upload),
              title: const Text('Publicar senderos de ejemplo en Firestore'),
              subtitle: const Text('Carga inicial del catálogo (requiere Internet y reglas de escritura).'),
              onTap: sync.enLinea ? sync.publicarCatalogo : null,
            ),
          ),
          const SizedBox(height: 20),
          AppButton(
            etiqueta: 'Cerrar sesión',
            icono: Icons.logout,
            tipo: AppButtonTipo.peligroSuave,
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('¿Cerrar sesión?'),
                  content: const Text('Tus recorridos guardados en el teléfono se conservarán.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cerrar sesión')),
                  ],
                ),
              );
              if (ok == true) auth.cerrarSesion();
            },
          ),
          const SizedBox(height: 12),
          Center(child: Text('Smart Trails v1.0.0', style: t.bodySmall)),
        ],
      ),
    );
  }
}
