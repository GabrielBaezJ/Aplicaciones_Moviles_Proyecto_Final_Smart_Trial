import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/grabacion_viewmodel.dart';
import '../viewmodels/historial_viewmodel.dart';
import '../widgets/molecules/stat_tile.dart';
import '../widgets/templates/seccion_template.dart';

class HistorialPage extends StatefulWidget {
  const HistorialPage({super.key});
  @override
  State<HistorialPage> createState() => _HistorialPageState();
}

class _HistorialPageState extends State<HistorialPage> {
  EstadoGrabacion? _previo;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
  }

  void _cargar() {
    final uid = context.read<AuthViewModel>().usuario?.uid;
    if (uid != null) context.read<HistorialViewModel>().cargar(uid);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HistorialViewModel>();
    final estado = context.select<GrabacionViewModel, EstadoGrabacion>((g) => g.estado);
    if (_previo != null && _previo != estado && estado == EstadoGrabacion.inactivo) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _cargar());
    }
    _previo = estado;

    return SeccionTemplate(
      titulo: 'Historial',
      cuerpo: vm.cargando && vm.recorridos.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : vm.recorridos.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Aún no tienes recorridos. ¡Inicia uno desde Senderos!', textAlign: TextAlign.center),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => _cargar(),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Row(children: [
                        Expanded(child: StatTile(icono: Icons.route, valor: '${vm.recorridos.length}', etiqueta: 'Recorridos')),
                        const SizedBox(width: 8),
                        Expanded(child: StatTile(icono: Icons.straighten, valor: Fmt.distancia(vm.distanciaTotalM), etiqueta: 'Distancia')),
                        const SizedBox(width: 8),
                        Expanded(child: StatTile(icono: Icons.timer, valor: Fmt.duracion(vm.tiempoTotalSeg), etiqueta: 'Tiempo')),
                      ]),
                      const SizedBox(height: 12),
                      for (final r in vm.recorridos)
                        Dismissible(
                          key: ValueKey(r.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Theme.of(context).colorScheme.error,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (_) async =>
                              await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text('¿Eliminar recorrido?'),
                                  content: const Text('Se borrarán también sus fotos y alertas.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
                                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Eliminar')),
                                  ],
                                ),
                              ) ??
                              false,
                          onDismissed: (_) => vm.eliminar(r.id),
                          child: Card(
                            child: ListTile(
                              onTap: () => context.push('/recorrido/${r.id}'),
                              leading: Icon(r.sincronizado ? Icons.cloud_done : Icons.cloud_off),
                              title: Text(r.senderoNombre),
                              subtitle: Text('${Fmt.fecha(r.inicio)}\n${Fmt.distancia(r.distanciaM)} · '
                                  '${Fmt.duracion(r.duracionSeg)} · +${r.desnivelPositivo.round()} m'),
                              isThreeLine: true,
                              trailing: const Icon(Icons.chevron_right),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
