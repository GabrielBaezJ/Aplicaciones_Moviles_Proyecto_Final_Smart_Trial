import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/entities/fotografia.dart';
import '../../domain/entities/recorrido.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import 'geo_format_service.dart';

/// Cámara y archivos locales (fotos, rutas GeoJSON, exportación GPX).
class FileService implements ArchivoRepository {
  final _picker = ImagePicker();

  Future<Directory> _carpeta(String nombre) async {
    final base = await getApplicationDocumentsDirectory();
    final d = Directory(p.join(base.path, nombre));
    if (!await d.exists()) await d.create(recursive: true);
    return d;
  }

  @override
  Future<String?> tomarFoto(String recorridoId) async {
    final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 80, maxWidth: 1920);
    if (x == null) return null;
    final dir = await _carpeta('fotos/$recorridoId');
    final destino = p.join(dir.path, '${DateTime.now().millisecondsSinceEpoch}.jpg');
    await File(x.path).copy(destino);
    return destino;
  }

  @override
  Future<String> guardarRutaOffline(Sendero s) async {
    final dir = await _carpeta('rutas');
    final f = File(p.join(dir.path, '${s.id}.geojson'));
    await f.writeAsString(GeoFormatService.senderoAGeoJson(s));
    return f.path;
  }

  @override
  Future<void> eliminarRutaOffline(String senderoId) async {
    final dir = await _carpeta('rutas');
    final f = File(p.join(dir.path, '$senderoId.geojson'));
    if (await f.exists()) await f.delete();
  }

  @override
  Future<String> exportarGpx(Recorrido r, List<Fotografia> fotos) async {
    final dir = await _carpeta('exportaciones');
    final f = File(p.join(dir.path, 'recorrido_${r.inicio.millisecondsSinceEpoch}.gpx'));
    await f.writeAsString(GeoFormatService.recorridoAGpx(r, fotos));
    return f.path;
  }
}
