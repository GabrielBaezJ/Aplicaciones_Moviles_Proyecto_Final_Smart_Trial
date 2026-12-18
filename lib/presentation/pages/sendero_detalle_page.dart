import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/di/injection.dart';
import '../../core/utils/formatters.dart';
import '../viewmodels/sendero_detalle_viewmodel.dart';
import '../widgets/atoms/app_button.dart';
import '../widgets/atoms/difficulty_badge.dart';
import '../widgets/atoms/offline_badge.dart';
import '../widgets/molecules/alerta_banner.dart';
import '../widgets/molecules/stat_tile.dart';
import '../widgets/organisms/elevation_profile.dart';
import '../widgets/organisms/trail_canvas.dart';

class SenderoDetallePage extends StatelessWidget {
  const SenderoDetallePage({super.key, required this.senderoId});
  final String senderoId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SenderoDetalleViewModel>(
      create: (c) => crearDetalleVm(c)..cargar(senderoId),
      child: const _Contenido(),
    );
  }
}

class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SenderoDetalleViewModel>();
    final s = vm.sendero;
    if (s == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: vm.cargando ? const CircularProgressIndicator() : Text(vm.error ?? 'Sendero no encontrado')),
      );
    }
    final t = Theme.of(context).textTheme;
    final c = vm.clima;

    return Scaffold(
      appBar: AppBar(title: Text(s.nombre, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(spacing: 8, children: [DifficultyBadge(s.dificultad), OfflineBadge(disponible: s.descargado)]),
          const SizedBox(height: 8),
          Text('${s.provincia} · Ecuador', style: t.bodySmall),
          const SizedBox(height: 12),
          Text(s.descripcion),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            childAspectRatio: 2.1,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatTile(icono: Icons.straighten, valor: Fmt.km(s.distanciaKm), etiqueta: 'Distancia'),
              StatTile(icono: Icons.trending_up, valor: '+${s.desnivelPositivoM.round()} m', etiqueta: 'Desnivel'),
              StatTile(icono: Icons.terrain, valor: '${s.altitudMaxM.round()} m', etiqueta: 'Altitud máx.'),
              StatTile(icono: Icons.schedule, valor: Fmt.duracionMin(s.duracionEstimadaMin), etiqueta: 'Duración est.'),
            ],
          ),
          const SizedBox(height: 16),
          Text('Perfil de elevación', style: t.titleMedium),
          const SizedBox(height: 8),
          ElevationProfile(puntos: s.puntos),
          const SizedBox(height: 16),
          Text('Trazado del sendero', style: t.titleMedium),
          const SizedBox(height: 8),
          TrailCanvas(sendero: s.puntos, altura: 220),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.wb_cloudy),
              title: Text(c == null
                  ? 'Clima no disponible sin conexión'
                  : '${c.temperaturaC.round()} °C · ${c.descripcion}'),
              subtitle: c == null
                  ? null
                  : Text('Viento ${c.vientoKmh.round()} km/h · Lluvia ${c.precipitacionMm} mm'
                      '${c.desdeCache ? '\nÚltimo dato guardado (${Fmt.fecha(c.consultadoEn)})' : ''}'),
            ),
          ),
          const SizedBox(height: 16),
          if (vm.error != null) ...[AlertaBanner(mensaje: vm.error!), const SizedBox(height: 12)],
          if (vm.descargando) ...[
            LinearProgressIndicator(value: vm.progreso == 0 ? null : vm.progreso),
            const SizedBox(height: 6),
            Text('Descargando mapa… ${(vm.progreso * 100).round()} %', style: t.bodySmall),
            const SizedBox(height: 12),
          ] else if (!s.descargado)
            AppButton(
              etiqueta: 'Descargar mapa y ruta offline',
              icono: Icons.download,
              tipo: AppButtonTipo.tonal,
              onPressed: vm.descargarOffline,
            )
          else
            AppButton(
              etiqueta: 'Quitar descarga',
              icono: Icons.delete_outline,
              tipo: AppButtonTipo.contorno,
              onPressed: vm.quitarDescarga,
            ),
          const SizedBox(height: 4),
          Text(
            'El trazado del sendero siempre está disponible sin conexión. '
            'La descarga añade el mapa base para verlo en la pantalla de mapa.',
            style: t.bodySmall,
          ),
          const SizedBox(height: 12),
          AppButton(
            etiqueta: 'Ver mapa',
            icono: Icons.map,
            tipo: AppButtonTipo.tonal,
            onPressed: () => context.push('/sendero/${s.id}/mapa'),
          ),
          const SizedBox(height: 12),
          AppButton(
            etiqueta: 'Iniciar recorrido',
            icono: Icons.play_arrow,
            onPressed: () => context.push('/grabacion?sendero=${s.id}'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
