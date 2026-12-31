import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../domain/entities/alerta.dart';
import '../../domain/entities/fotografia.dart';
import '../../domain/entities/posicion_gps.dart';
import '../../domain/entities/punto_geografico.dart';
import '../../domain/entities/recorrido.dart';
import '../../domain/entities/sendero.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/recorrido_repository.dart';
import '../../domain/services/geo_calculator.dart';
import '../../domain/usecases/recorrido_usecases.dart';
import 'ajustes_viewmodel.dart';
import 'base_viewmodel.dart';

enum EstadoGrabacion { inactivo, grabando, pausado }

/// Registro del recorrido por GPS + alertas de desviación + inactividad + fotos.
class GrabacionViewModel extends BaseViewModel {
  GrabacionViewModel({
    required UbicacionRepository ubicacion,
    required SensoresRepository sensores,
    required RecorridoRepository recorridos,
    required NotificacionesRepository notificaciones,
    required ArchivoRepository archivos,
    required EvaluarDesviacion evaluarDesviacion,
    required CalcularEstadisticas calcularEstadisticas,
    required AjustesViewModel ajustes,
  })  : _ubicacion = ubicacion,
        _sensores = sensores,
        _recorridos = recorridos,
        _notificaciones = notificaciones,
        _archivos = archivos,
        _evaluarDesviacion = evaluarDesviacion,
        _calcular = calcularEstadisticas,
        _ajustes = ajustes;

  final UbicacionRepository _ubicacion;
  final SensoresRepository _sensores;
  final RecorridoRepository _recorridos;
  final NotificacionesRepository _notificaciones;
  final ArchivoRepository _archivos;
  final EvaluarDesviacion _evaluarDesviacion;
  final CalcularEstadisticas _calcular;
  final AjustesViewModel _ajustes;
  static const _uuid = Uuid();
  static const _idRecordatorio = 1001; // fijo: cada aviso reemplaza al anterior

  EstadoGrabacion estado = EstadoGrabacion.inactivo;
  Sendero? sendero;
  String? recorridoId;
  String? _usuarioId;
  DateTime? _inicio;

  final List<PuntoGeografico> puntos = [];
  final List<PuntoGeografico> _buffer = [];
  final List<Alerta> alertas = [];
  final List<Fotografia> fotos = [];

  double distanciaM = 0;
  int segundos = 0;
  double velocidadKmh = 0;
  double? altitudActual, altMax, altMin, precisionM, _altRef;
  double desnivel = 0;
  int pasos = 0;
  PuntoGeografico? posicion;
  PuntoGeografico? _ultimo;
  EvaluacionDesviacion? evaluacion;
  bool recuperado = false;
  /// Aviso de descanso pendiente de leer.
  String? recordatorio;

  StreamSubscription<PosicionGps>? _subGps;
  StreamSubscription<MuestraMovimiento>? _subMov;
  Timer? _timer;
  DateTime _ultimoMovimiento = DateTime.now();
  DateTime? _ultAlertaDesvio, _ultAlertaInactividad;

  bool get activo => estado != EstadoGrabacion.inactivo;
  bool get desviado => evaluacion?.fueraDeSendero ?? false;

  // ---------------- ciclo de vida ----------------
  Future<bool> iniciar({required String usuarioId, Sendero? sendero}) async {
    error = null;
    try {
      if (!await _ubicacion.asegurarPermisos()) {
        error = 'Necesitamos el permiso de ubicación para registrar tu recorrido.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      error = mensajeDe(e);
      notifyListeners();
      return false;
    }
    await _notificaciones.inicializar();

    _reiniciarContadores();
    this.sendero = sendero;
    _usuarioId = usuarioId;
    recorridoId = _uuid.v4();
    _inicio = DateTime.now();
    await _recorridos.iniciar(Recorrido(
      id: recorridoId!,
      usuarioId: usuarioId,
      senderoId: sendero?.id,
      senderoNombre: sendero?.nombre ?? 'Recorrido libre',
      inicio: _inicio!,
    ));

    try {
      await WakelockPlus.enable();
    } catch (_) {}

    estado = EstadoGrabacion.grabando;
    _ultimoMovimiento = DateTime.now();
    _subGps = _ubicacion.seguir().listen(_alPosicion, onError: (Object e) {
      error = mensajeDe(e);
      notifyListeners();
    });
    _subMov = _sensores.movimiento().listen((m) {
      pasos = m.pasos;
      if (m.enMovimiento) _ultimoMovimiento = DateTime.now();
    }, onError: (_) {});
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (estado == EstadoGrabacion.grabando) {
        segundos++;
        _revisarInactividad();
        // [segundos] no avanza en pausa: cuenta solo el tiempo caminado.
        if (segundos % AppConstants.restReminderInterval.inSeconds == 0) _recordarDescanso();
        notifyListeners();
      }
    });
    notifyListeners();
    return true;
  }

  void pausar() {
    if (estado != EstadoGrabacion.grabando) return;
    estado = EstadoGrabacion.pausado;
    notifyListeners();
  }

  void reanudar() {
    if (estado != EstadoGrabacion.pausado) return;
    _ultimo = null; // evita sumar el salto de distancia durante la pausa
    _ultimoMovimiento = DateTime.now();
    estado = EstadoGrabacion.grabando;
    notifyListeners();
  }

  Future<Recorrido?> detener() async {
    if (!activo || recorridoId == null) return null;
    _timer?.cancel();
    await _subGps?.cancel();
    await _subMov?.cancel();
    await _vaciarBuffer();
    final r = Recorrido(
      id: recorridoId!,
      usuarioId: _usuarioId!,
      senderoId: sendero?.id,
      senderoNombre: sendero?.nombre ?? 'Recorrido libre',
      inicio: _inicio!,
      fin: DateTime.now(),
      distanciaM: distanciaM,
      duracionSeg: segundos,
      altitudMax: altMax ?? 0,
      altitudMin: altMin ?? 0,
      desnivelPositivo: desnivel,
    );
    await _recorridos.finalizar(r);
    try {
      await WakelockPlus.disable();
    } catch (_) {}
    estado = EstadoGrabacion.inactivo;
    recordatorio = null;
    notifyListeners();
    return r;
  }

  /// Si la app se cerró durante un recorrido, lo cierra con los puntos ya guardados.
  Future<void> recuperarPendiente(String usuarioId) async {
    if (activo) return;
    final r = await _recorridos.enCurso(usuarioId);
    if (r == null) return;
    final det = await _recorridos.detalle(r.id);
    final pts = det?.puntos ?? const <PuntoGeografico>[];
    final e = _calcular(pts);
    final fin = pts.isNotEmpty && pts.last.tiempo != null ? pts.last.tiempo! : DateTime.now();
    await _recorridos.finalizar(Recorrido(
      id: r.id,
      usuarioId: r.usuarioId,
      senderoId: r.senderoId,
      senderoNombre: r.senderoNombre,
      inicio: r.inicio,
      fin: fin,
      distanciaM: e.distanciaM,
      duracionSeg: fin.difference(r.inicio).inSeconds,
      altitudMax: e.altitudMax,
      altitudMin: e.altitudMin,
      desnivelPositivo: e.desnivelPositivo,
    ));
    recuperado = true;
    notifyListeners();
  }

  // ---------------- GPS ----------------
  void _alPosicion(PosicionGps g) {
    posicion = g.punto;
    precisionM = g.precisionM;
    altitudActual = g.punto.altitud;
    if (estado != EstadoGrabacion.grabando || g.precisionM > AppConstants.maxAccuracyM) {
      notifyListeners();
      return;
    }
    velocidadKmh = g.velocidadMs * 3.6;
    final prev = _ultimo;
    if (prev != null) {
      final d = GeoCalculator.distancia(prev, g.punto);
      if (d < AppConstants.minPointDistanceM) {
        _evaluar(g.punto);
        notifyListeners();
        return;
      }
      distanciaM += d;
    }
    _ultimo = g.punto;
    puntos.add(g.punto);
    _buffer.add(g.punto);

    final alt = g.punto.altitud;
    altMax = math.max(altMax ?? alt, alt);
    altMin = math.min(altMin ?? alt, alt);
    final ref = _altRef;
    if (ref == null) {
      _altRef = alt;
    } else if (alt - ref > 3) {
      desnivel += alt - ref;
      _altRef = alt;
    } else if (ref - alt > 3) {
      _altRef = alt;
    }

    _evaluar(g.punto);
    if (_buffer.length >= AppConstants.flushEveryPoints) _vaciarBuffer();
    notifyListeners();
  }

  Future<void> _vaciarBuffer() async {
    final id = recorridoId;
    if (id == null || _buffer.isEmpty) return;
    final lote = List<PuntoGeografico>.from(_buffer);
    _buffer.clear();
    try {
      await _recorridos.agregarPuntos(id, lote);
    } catch (_) {
      _buffer.insertAll(0, lote);
    }
  }

  // ---------------- alertas ----------------
  void _evaluar(PuntoGeografico p) {
    final s = sendero;
    if (s == null) return;
    final ev = _evaluarDesviacion(posicion: p, sendero: s, umbralM: _ajustes.umbralDesvioM);
    evaluacion = ev;
    if (ev != null && ev.fueraDeSendero) {
      final ahora = DateTime.now();
      if (_ultAlertaDesvio == null || ahora.difference(_ultAlertaDesvio!) > AppConstants.alertCooldown) {
        _ultAlertaDesvio = ahora;
        _emitirAlerta(
          TipoAlerta.desviacion,
          'Se desvió ${ev.distanciaM.round()} m del sendero. Regrese hacia el ${Fmt.direccion(ev.rumboHaciaSendero)}.',
          p,
          ev.distanciaM,
        );
      }
    }
  }

  void _revisarInactividad() {
    final ahora = DateTime.now();
    if (ahora.difference(_ultimoMovimiento) < AppConstants.inactivityLimit) return;
    if (_ultAlertaInactividad != null &&
        ahora.difference(_ultAlertaInactividad!) < AppConstants.inactivityLimit) {
      return;
    }
    _ultAlertaInactividad = ahora;
    _emitirAlerta(
      TipoAlerta.inactividad,
      'No detectamos movimiento hace ${AppConstants.inactivityLimit.inMinutes} minutos. ¿Estás bien?',
      posicion,
      0,
    );
  }

  Future<void> _recordarDescanso() async {
    final texto = 'Llevas ${segundos ~/ 60} minutos. Descansa un momento y toma agua.';
    recordatorio = texto;
    notifyListeners();
    try {
      await HapticFeedback.vibrate();
      await _notificaciones.recordatorio(id: _idRecordatorio, titulo: '💧 Hora de descansar', cuerpo: texto);
    } catch (_) {}
  }

  void cerrarRecordatorio() {
    recordatorio = null;
    notifyListeners();
  }

  Future<void> _emitirAlerta(TipoAlerta tipo, String mensaje, PuntoGeografico? p, double distancia) async {
    final id = recorridoId;
    if (id == null) return;
    final a = Alerta(
      id: _uuid.v4(),
      recorridoId: id,
      tipo: tipo,
      mensaje: mensaje,
      fecha: DateTime.now(),
      latitud: p?.latitud,
      longitud: p?.longitud,
      distanciaDesvioM: distancia,
    );
    alertas.add(a);
    notifyListeners();
    try {
      await HapticFeedback.vibrate();
      await _recorridos.guardarAlerta(a);
      await _notificaciones.alerta(
        id: a.id.hashCode & 0x7fffffff,
        titulo: tipo == TipoAlerta.desviacion ? '⚠️ Desviación del sendero' : '🆘 Sin movimiento',
        cuerpo: mensaje,
      );
    } catch (_) {}
  }

  // ---------------- fotografías ----------------
  Future<bool> tomarFoto() async {
    final id = recorridoId;
    if (id == null) return false;
    try {
      final ruta = await _archivos.tomarFoto(id);
      if (ruta == null) return false;
      final p = posicion ?? await _ubicacion.actual();
      final f = Fotografia(
        id: _uuid.v4(),
        recorridoId: id,
        rutaLocal: ruta,
        fecha: DateTime.now(),
        latitud: p?.latitud,
        longitud: p?.longitud,
        altitud: p?.altitud,
      );
      await _recorridos.guardarFoto(f);
      fotos.add(f);
      notifyListeners();
      return true;
    } catch (e) {
      error = 'No se pudo abrir la cámara.';
      notifyListeners();
      return false;
    }
  }

  void _reiniciarContadores() {
    puntos.clear();
    _buffer.clear();
    alertas.clear();
    fotos.clear();
    distanciaM = 0;
    segundos = 0;
    velocidadKmh = 0;
    altitudActual = altMax = altMin = _altRef = precisionM = null;
    desnivel = 0;
    pasos = 0;
    posicion = null;
    _ultimo = null;
    evaluacion = null;
    recordatorio = null;
    _ultAlertaDesvio = _ultAlertaInactividad = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _subGps?.cancel();
    _subMov?.cancel();
    super.dispose();
  }
}

