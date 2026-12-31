import 'package:flutter/material.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/sendero_repository.dart';
import '../../domain/services/geo_calculator.dart';
import '../viewmodels/sync_viewmodel.dart';
import '../widgets/molecules/app_bar_nombre.dart';
import '../widgets/organisms/trail_canvas.dart';

/// Mapa del sendero: MapLibre (con región offline descargada) o vista Canvas 100 % offline.
class SenderoMapaPage extends StatefulWidget {
  const SenderoMapaPage({super.key, required this.senderoId});
  final String senderoId;

  @override
  State<SenderoMapaPage> createState() => _SenderoMapaPageState();
}

class _SenderoMapaPageState extends State<SenderoMapaPage> {
  Sendero? _sendero;
  bool _permisoUbicacion = false;
  bool? _usarCanvas;
  ml.MapLibreMapController? _ctrl;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final s = await context.read<SenderoRepository>().obtenerPorId(widget.senderoId);
    var permiso = false;
    try {
      permiso = await context.read<UbicacionRepository>().asegurarPermisos();
    } catch (_) {}
    if (!mounted) return;
    final enLinea = context.read<SyncViewModel>().enLinea;
    setState(() {
      _sendero = s;
      _permisoUbicacion = permiso;
      _usarCanvas = !(enLinea || (s?.descargado ?? false));
    });
  }

  Future<void> _dibujarRuta() async {
    final c = _ctrl, s = _sendero;
    if (c == null || s == null) return;
    final puntos = [for (final p in s.puntos) ml.LatLng(p.latitud, p.longitud)];
    await c.addLine(ml.LineOptions(geometry: puntos, lineColor: '#E65100', lineWidth: 5.0, lineOpacity: 0.95));
    await c.addCircle(ml.CircleOptions(
        geometry: puntos.first, circleRadius: 8.0, circleColor: '#2E7D32', circleStrokeColor: '#FFFFFF', circleStrokeWidth: 2.0));
    await c.addCircle(ml.CircleOptions(
        geometry: puntos.last, circleRadius: 8.0, circleColor: '#C62828', circleStrokeColor: '#FFFFFF', circleStrokeWidth: 2.0));
    final l = GeoCalculator.limites(s.puntos);
    await c.animateCamera(ml.CameraUpdate.newLatLngBounds(
      ml.LatLngBounds(southwest: ml.LatLng(l.minLat, l.minLon), northeast: ml.LatLng(l.maxLat, l.maxLon)),
      left: 40,
      right: 40,
      top: 60,
      bottom: 40,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final s = _sendero;
    return Scaffold(
      appBar: AppBarNombre(
        s?.nombre ?? 'Mapa',
        actions: [
          if (s != null)
            IconButton(
              tooltip: _usarCanvas == true ? 'Ver mapa base' : 'Ver vista offline',
              icon: Icon(_usarCanvas == true ? Icons.map : Icons.layers_clear),
              onPressed: () => setState(() => _usarCanvas = !(_usarCanvas ?? false)),
            ),
        ],
      ),
      body: s == null || _usarCanvas == null
          ? const Center(child: CircularProgressIndicator())
          : _usarCanvas!
              ? Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(children: [
                    const Text('Vista sin mapa base (funciona sin Internet). Verde = inicio, rojo = fin.'),
                    const SizedBox(height: 8),
                    Expanded(child: TrailCanvas(sendero: s.puntos, altura: double.infinity)),
                  ]),
                )
              : ml.MapLibreMap(
                  styleString: AppConstants.mapStyleUrl,
                  initialCameraPosition: ml.CameraPosition(
                    target: ml.LatLng(s.centro.latitud, s.centro.longitud),
                    zoom: 13,
                  ),
                  myLocationEnabled: _permisoUbicacion,
                  compassEnabled: true,
                  onMapCreated: (c) => _ctrl = c,
                  onStyleLoadedCallback: _dibujarRuta,
                ),
    );
  }
}
