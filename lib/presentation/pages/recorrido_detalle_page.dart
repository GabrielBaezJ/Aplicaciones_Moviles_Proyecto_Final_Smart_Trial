import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/di/injection.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/punto_geografico.dart';
import '../viewmodels/historial_viewmodel.dart';
import '../widgets/atoms/app_button.dart';
import '../widgets/molecules/stat_tile.dart';
import '../widgets/organisms/elevation_profile.dart';
import '../widgets/organisms/trail_canvas.dart';

class RecorridoDetallePage extends StatelessWidget {
  const RecorridoDetallePage({super.key, required this.recorridoId});
  final String recorridoId;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider<RecorridoDetalleViewModel>(
        create: (c) => crearRecorridoDetalleVm(c)..cargar(recorridoId),
        child: const _Contenido(),
      );
}

class _Contenido extends StatelessWidget {
  const _Contenido();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecorridoDetalleViewModel>();
    final r = vm.recorrido;
    if (r == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: vm.cargando ? const CircularProgressIndicator() : const Text('Recorrido no encontrado')));
    }
    final t = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(r.senderoNombre, overflow: TextOverflow.ellipsis)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(Fmt.fecha(r.inicio), style: t.bodyMedium),
          const SizedBox(height: 4),
          Chip(
            avatar: Icon(r.sincronizado ? Icons.cloud_done : Icons.cloud_off, size: 18),
            label: Text(r.sincronizado ? 'Sincronizado' : 'Pendiente de sincronizar'),
          ),
          const SizedBox(height: 8),
          TrailCanvas(
            recorrido: r.puntos,
            fotos: [
              for (final f in vm.fotos)
                if (f.latitud != null && f.longitud != null) PuntoGeografico(latitud: f.latitud!, longitud: f.longitud!),
            ],
            altura: 260,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 3,
            childAspectRatio: 1.1,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              StatTile(icono: Icons.straighten, valor: Fmt.distancia(r.distanciaM), etiqueta: 'Distancia'),
              StatTile(icono: Icons.timer, valor: Fmt.duracion(r.duracionSeg), etiqueta: 'Tiempo'),
              StatTile(icono: Icons.speed, valor: Fmt.velocidad(r.velocidadMediaKmh), etiqueta: 'Vel. media'),
              StatTile(icono: Icons.trending_up, valor: '+${r.desnivelPositivo.round()} m', etiqueta: 'Desnivel'),
              StatTile(icono: Icons.terrain, valor: Fmt.altitud(r.altitudMax), etiqueta: 'Alt. máx.'),
              StatTile(icono: Icons.south, valor: Fmt.altitud(r.altitudMin), etiqueta: 'Alt. mín.'),
            ],
          ),
          const SizedBox(height: 16),
          Text('Perfil de elevación', style: t.titleMedium),
          const SizedBox(height: 8),
          ElevationProfile(puntos: r.puntos),
          if (vm.alertas.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Alertas (${vm.alertas.length})', style: t.titleMedium),
            for (final a in vm.alertas)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(a.tipo.name == 'desviacion' ? Icons.alt_route : Icons.person_off),
                title: Text(a.mensaje),
                subtitle: Text(Fmt.fecha(a.fecha)),
              ),
          ],
          if (vm.fotos.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('Fotografías (${vm.fotos.length})', style: t.titleMedium),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3, crossAxisSpacing: 6, mainAxisSpacing: 6),
              itemCount: vm.fotos.length,
              itemBuilder: (_, i) {
                final f = vm.fotos[i];
                return GestureDetector(
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => Dialog(
                      child: Column(mainAxisSize: MainAxisSize.min, children: [
                        InteractiveViewer(child: Image.file(File(f.rutaLocal))),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            '${Fmt.fecha(f.fecha)}'
                            '${f.latitud != null ? '\n${Fmt.coordenadas(f.latitud!, f.longitud!)}' : ''}',
                          ),
                        ),
                      ]),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(File(f.rutaLocal), fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image)),
                  ),
                );
              },
            ),
          ],
          const SizedBox(height: 20),
          AppButton(
            etiqueta: 'Exportar GPX',
            icono: Icons.file_download,
            tipo: AppButtonTipo.tonal,
            cargando: vm.cargando,
            onPressed: () async {
              await vm.exportarGpx();
              if (context.mounted && vm.rutaExportada != null) {
                showDialog<void>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('GPX exportado'),
                    content: SelectableText(vm.rutaExportada!),
                    actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cerrar'))],
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
