import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatters.dart';
import '../../core/utils/sms.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/sendero_repository.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/brujula_viewmodel.dart';
import '../viewmodels/grabacion_viewmodel.dart';
import '../widgets/atoms/app_button.dart';
import '../widgets/molecules/alerta_banner.dart';
import '../widgets/molecules/app_bar_nombre.dart';
import '../widgets/molecules/connection_banner.dart';
import '../widgets/molecules/enviar_sms.dart';
import '../widgets/molecules/recordatorio_card.dart';
import '../widgets/organisms/compass_dial.dart';
import '../widgets/organisms/stats_grid.dart';
import '../widgets/organisms/trail_canvas.dart';

class GrabacionPage extends StatefulWidget {
  const GrabacionPage({super.key, this.senderoId});
  final String? senderoId;

  @override
  State<GrabacionPage> createState() => _GrabacionPageState();
}

class _GrabacionPageState extends State<GrabacionPage> {
  Sendero? _sendero;

  @override
  void initState() {
    super.initState();
    _cargarSendero();
  }

  Future<void> _cargarSendero() async {
    if (widget.senderoId == null) return;
    final s = await context.read<SenderoRepository>().obtenerPorId(widget.senderoId!);
    if (mounted) setState(() => _sendero = s);
  }

  Future<void> _iniciar() async {
    final uid = context.read<AuthViewModel>().usuario?.uid;
    if (uid == null) return;
    final vm = context.read<GrabacionViewModel>();
    final ok = await vm.iniciar(usuarioId: uid, sendero: _sendero);
    if (!ok && mounted && vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(vm.error!)));
    }
  }

  Future<void> _detener() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('¿Finalizar recorrido?'),
        content: const Text('Se guardará en tu historial.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Continuar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Finalizar')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final r = await context.read<GrabacionViewModel>().detener();
    if (r != null && mounted) context.pushReplacement('/recorrido/${r.id}');
  }

  Future<void> _avisarSalida() {
    final s = _sendero;
    return enviarPorSms(
      context,
      Sms.avisoSalida(
        salida: DateTime.now(),
        sendero: s?.nombre,
        provincia: s?.provincia,
        duracionMin: s?.duracionEstimadaMin,
      ),
    );
  }

  Future<void> _enviarUbicacion() async {
    final vm = context.read<GrabacionViewModel>();
    final p = vm.posicion ?? await context.read<UbicacionRepository>().actual();
    if (!mounted) return;
    if (p == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Todavía no hay señal GPS.')));
      return;
    }
    await enviarPorSms(context, Sms.ubicacion(p.latitud, p.longitud));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<GrabacionViewModel>();
    final sendero = vm.activo ? vm.sendero : _sendero;

    return ChangeNotifierProvider<BrujulaViewModel>(
      create: (c) => BrujulaViewModel(c.read<SensoresRepository>())..iniciar(),
      child: PopScope(
        canPop: !vm.activo,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Finaliza el recorrido antes de salir.')));
          }
        },
        child: Scaffold(
          appBar: AppBarNombre(
            sendero?.nombre ?? 'Recorrido libre',
            automaticallyImplyLeading: !vm.activo,
          ),
          body: Column(
            children: [
              const ConnectionBanner(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (vm.error != null) ...[AlertaBanner(mensaje: vm.error!), const SizedBox(height: 12)],
                    if (vm.activo && vm.recordatorio != null) ...[
                      RecordatorioCard(mensaje: vm.recordatorio!, onCerrar: vm.cerrarRecordatorio),
                      const SizedBox(height: 12),
                    ],
                    if (vm.desviado && vm.evaluacion != null) ...[
                      AlertaBanner(
                        mensaje: 'Fuera del sendero: ${Fmt.distancia(vm.evaluacion!.distanciaM)}. '
                            'Regrese hacia el ${Fmt.direccion(vm.evaluacion!.rumboHaciaSendero)}.',
                      ),
                      const SizedBox(height: 12),
                    ],
                    TrailCanvas(
                      sendero: sendero?.puntos ?? const [],
                      recorrido: vm.puntos,
                      posicion: vm.posicion,
                      fotos: [
                        for (final f in vm.fotos)
                          if (f.latitud != null && f.longitud != null)
                            PuntoGeografico(latitud: f.latitud!, longitud: f.longitud!),
                      ],
                      altura: 260,
                    ),
                    const SizedBox(height: 12),
                    if (vm.activo) ...[
                      Consumer<BrujulaViewModel>(
                        builder: (_, b, __) => Center(
                          child: CompassDial(
                            rumbo: b.rumbo,
                            objetivo: vm.desviado ? vm.evaluacion?.rumboHaciaSendero : null,
                            tamano: 150,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    StatsGrid(vm: vm),
                    const SizedBox(height: 16),
                    if (!vm.activo) ...[
                      AppButton(etiqueta: 'Iniciar recorrido', icono: Icons.play_arrow, onPressed: _iniciar),
                      const SizedBox(height: 12),
                      AppButton(
                        etiqueta: 'Avisar antes de salir',
                        icono: Icons.sms,
                        tipo: AppButtonTipo.contorno,
                        onPressed: _avisarSalida,
                      ),
                    ] else ...[
                      Row(children: [
                        Expanded(
                          child: AppButton(
                            etiqueta: vm.estado == EstadoGrabacion.pausado ? 'Reanudar' : 'Pausar',
                            icono: vm.estado == EstadoGrabacion.pausado ? Icons.play_arrow : Icons.pause,
                            tipo: AppButtonTipo.tonal,
                            onPressed: vm.estado == EstadoGrabacion.pausado ? vm.reanudar : vm.pausar,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppButton(
                            etiqueta: 'Foto (${vm.fotos.length})',
                            icono: Icons.photo_camera,
                            tipo: AppButtonTipo.tonal,
                            onPressed: vm.tomarFoto,
                          ),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      AppButton(
                        etiqueta: 'Enviar mi ubicación por SMS',
                        icono: Icons.sms,
                        tipo: AppButtonTipo.contorno,
                        onPressed: _enviarUbicacion,
                      ),
                      const SizedBox(height: 12),
                      AppButton(
                        etiqueta: 'Finalizar recorrido',
                        icono: Icons.stop,
                        tipo: AppButtonTipo.peligro,
                        onPressed: _detener,
                      ),
                    ],
                    if (vm.alertas.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text('Alertas (${vm.alertas.length})', style: Theme.of(context).textTheme.titleSmall),
                      for (final a in vm.alertas.reversed.take(3))
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.warning_amber),
                          title: Text(a.mensaje),
                          subtitle: Text(Fmt.fecha(a.fecha)),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
