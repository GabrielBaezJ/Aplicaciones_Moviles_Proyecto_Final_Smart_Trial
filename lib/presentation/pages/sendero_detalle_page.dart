import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/di/injection.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/sms.dart';
import '../viewmodels/sendero_detalle_viewmodel.dart';
import '../widgets/atoms/app_button.dart';
import '../widgets/atoms/difficulty_badge.dart';
import '../widgets/atoms/offline_badge.dart';
import '../widgets/molecules/alerta_banner.dart';
import '../widgets/molecules/app_bar_nombre.dart';
import '../widgets/molecules/enviar_sms.dart';
import '../widgets/molecules/section_title.dart';
import '../widgets/molecules/stat_tile.dart';
import '../widgets/organisms/elevation_profile.dart';
import '../widgets/organisms/mountain_background.dart';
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
    final tieneElevacion = s.puntos.length >= 2 && s.puntos.every((p) => p.tieneAltitud);

    return Scaffold(
      appBar: AppBarNombre(s.nombre),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: AppButton(
            etiqueta: 'Iniciar recorrido',
            icono: Icons.play_arrow,
            onPressed: () => context.push('/grabacion?sendero=${s.id}'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MountainBackground(
            colores: [Color.lerp(colorDificultad(s.dificultad), Colors.black, 0.5)!, colorDificultad(s.dificultad)],
            radio: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                DifficultyBadge(s.dificultad, sobreColor: true),
                const SizedBox(height: 14),
                Text(s.nombre, style: t.headlineSmall?.copyWith(color: Colors.white)),
                const SizedBox(height: 4),
                Text('${s.provincia} · Ecuador', style: t.bodyMedium?.copyWith(color: Colors.white70)),
              ]),
            ),
          ),
          const SizedBox(height: 12),
          Align(alignment: Alignment.centerLeft, child: OfflineBadge(disponible: s.descargado)),
          const SizedBox(height: 10),
          Text(s.descripcion, style: t.bodyLarge),
          const SizedBox(height: 14),
          StatRows(
            columnas: 2,
            children: [
              StatTile(icono: Icons.straighten, valor: Fmt.km(s.distanciaKm), etiqueta: 'Distancia'),
              StatTile(
                icono: Icons.trending_up,
                valor: tieneElevacion ? '+${s.desnivelPositivoM.round()} m' : '--',
                etiqueta: 'Desnivel',
              ),
              StatTile(icono: Icons.terrain, valor: tieneElevacion ? '${s.altitudMaxM.round()} m' : '--', etiqueta: 'Altitud máx.'),
              StatTile(icono: Icons.schedule, valor: Fmt.duracionMin(s.duracionEstimadaMin), etiqueta: 'Duración est.'),
            ],
          ),
          const SizedBox(height: 12),
          AppButton(
            etiqueta: 'Avisar antes de salir',
            icono: Icons.sms,
            tipo: AppButtonTipo.contorno,
            onPressed: () => enviarPorSms(
              context,
              Sms.avisoSalida(
                salida: DateTime.now(),
                sendero: s.nombre,
                provincia: s.provincia,
                duracionMin: s.duracionEstimadaMin,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevationProfile(puntos: s.puntos),
          const SectionTitle('Trazado del sendero', icono: Icons.route),
          TrailCanvas(sendero: s.puntos, altura: 220),
          const SectionTitle('Clima', icono: Icons.thermostat),
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 8,
              ),
              textColor: Theme.of(context).colorScheme.onTertiaryContainer,
              iconColor: Theme.of(context).colorScheme.onTertiaryContainer,
              leading: const Icon(Icons.wb_cloudy, size: 34),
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
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
