import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pry_smartrial/core/utils/sms.dart';
import 'package:pry_smartrial/data/datasources/local/preferencias_datasource.dart';
import 'package:pry_smartrial/data/repositories/ficha_medica_repository_impl.dart';
import 'package:pry_smartrial/domain/entities/alerta.dart';
import 'package:pry_smartrial/domain/entities/ficha_medica.dart';
import 'package:pry_smartrial/domain/entities/fotografia.dart';
import 'package:pry_smartrial/domain/entities/posicion_gps.dart';
import 'package:pry_smartrial/domain/entities/punto_geografico.dart';
import 'package:pry_smartrial/domain/entities/recorrido.dart';
import 'package:pry_smartrial/domain/entities/sendero.dart';
import 'package:pry_smartrial/domain/repositories/ajustes_repository.dart';
import 'package:pry_smartrial/domain/repositories/dispositivo_repositories.dart';
import 'package:pry_smartrial/domain/repositories/recorrido_repository.dart';
import 'package:pry_smartrial/domain/usecases/recorrido_usecases.dart';
import 'package:pry_smartrial/presentation/viewmodels/ajustes_viewmodel.dart';
import 'package:pry_smartrial/presentation/viewmodels/grabacion_viewmodel.dart';
import 'package:pry_smartrial/presentation/widgets/molecules/recuperar_contrasena_dialog.dart';

void main() {
  group('SMS', () {
    test('el enlace conserva el texto y no convierte espacios en "+"', () {
      final texto = Sms.ubicacion(-0.4911, -78.4822);
      final uri = Sms.uri(texto, telefono: '0991234567');

      expect(uri.toString(), startsWith('sms:0991234567?body=Necesito%20ayuda'));
      expect(uri.toString(), isNot(contains('+')));
      expect(Uri.decodeComponent(uri.query.substring('body='.length)), texto);
      expect(texto, contains('https://maps.google.com/?q=-0.49110,-78.48220'));
    });

    test('el aviso de salida incluye sendero, hora y duración', () {
      final texto = Sms.avisoSalida(
        salida: DateTime(2026, 12, 30, 9, 5),
        sendero: 'Rucu Pichincha',
        provincia: 'Pichincha',
        duracionMin: 240,
      );

      expect(texto, contains('en Rucu Pichincha, Pichincha'));
      expect(texto, contains('a las 09:05'));
      expect(texto, contains('4 h 0 min'));
      expect(Sms.avisoSalida(salida: DateTime(2026)), contains('(recorrido libre)'));
    });
  });

  test('la ficha médica se guarda por usuario y empieza vacía', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = FichaMedicaRepositoryImpl(PreferenciasDataSource(await SharedPreferences.getInstance()));

    expect(repo.leer('ana').vacia, isTrue);
    await repo.guardar('ana', const FichaMedica(tipoSangre: 'O+', alergias: 'Penicilina'));

    expect(repo.leer('ana').datos, [('Tipo de sangre', 'O+'), ('Alergias', 'Penicilina')]);
    expect(repo.leer('otro').vacia, isTrue);
  });

  testWidgets('recuperar contraseña valida el correo y confirma el envío', (tester) async {
    final enviados = <String>[];
    await tester.pumpWidget(MaterialApp(
      home: RecuperarContrasenaDialog(enviar: (correo) async {
        enviados.add(correo);
        return null;
      }),
    ));

    await tester.tap(find.text('Enviar enlace'));
    await tester.pump();
    expect(find.text('Ingresa tu correo'), findsOneWidget);
    expect(enviados, isEmpty);

    await tester.enterText(find.byType(TextFormField), 'ana@correo.com');
    await tester.tap(find.text('Enviar enlace'));
    await tester.pumpAndSettle();
    expect(enviados, ['ana@correo.com']);
    expect(find.text('Revisa tu correo'), findsOneWidget);
  });

  testWidgets('recuerda descansar cada 30 minutos sin contar las pausas', (tester) async {
    // La vibración no tiene quién le responda en las pruebas.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (_) async => null);
    final avisos = _Notificaciones();
    final vm = GrabacionViewModel(
      ubicacion: _Ubicacion(),
      sensores: _Sensores(),
      recorridos: _Recorridos(),
      notificaciones: avisos,
      archivos: _Archivos(),
      evaluarDesviacion: EvaluarDesviacion(),
      calcularEstadisticas: CalcularEstadisticas(),
      ajustes: AjustesViewModel(_Ajustes()),
    );
    // Iniciar y detener esperan respuestas del sistema que el reloj simulado no entrega:
    // se alterna con el reloj real hasta que terminen.
    Future<void> completar(Future<Object?> pendiente) async {
      var listo = false;
      pendiente.whenComplete(() => listo = true);
      for (var i = 0; i < 100 && !listo; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
        await tester.pump();
      }
      expect(listo, isTrue);
    }

    await completar(vm.iniciar(usuarioId: 'ana'));

    await tester.pump(const Duration(minutes: 29));
    expect(avisos.recordatorios, isEmpty);
    vm.pausar();
    await tester.pump(const Duration(minutes: 20));
    vm.reanudar();
    expect(avisos.recordatorios, isEmpty);
    await tester.pump(const Duration(minutes: 1));
    expect(avisos.recordatorios, hasLength(1));
    expect(vm.recordatorio, contains('30 minutos'));
    await tester.pump(const Duration(minutes: 30));
    expect(avisos.recordatorios, hasLength(2));

    await completar(vm.detener());
    expect(vm.recordatorio, isNull);
    vm.dispose();
  });
}

class _Ubicacion implements UbicacionRepository {
  @override
  Future<bool> asegurarPermisos() async => true;
  @override
  Stream<PosicionGps> seguir() => const Stream.empty();
  @override
  Future<PuntoGeografico?> actual() async => null;
}

class _Sensores implements SensoresRepository {
  @override
  Stream<double> rumbo() => const Stream.empty();
  @override
  Stream<MuestraMovimiento> movimiento() => const Stream.empty();
}

class _Notificaciones implements NotificacionesRepository {
  final recordatorios = <String>[];
  @override
  Future<void> inicializar() async {}
  @override
  Future<void> alerta({required int id, required String titulo, required String cuerpo}) async {}
  @override
  Future<void> recordatorio({required int id, required String titulo, required String cuerpo}) async =>
      recordatorios.add(cuerpo);
}

class _Recorridos implements RecorridoRepository {
  @override
  Future<void> iniciar(Recorrido r) async {}
  @override
  Future<void> agregarPuntos(String recorridoId, List<PuntoGeografico> puntos) async {}
  @override
  Future<void> finalizar(Recorrido r) async {}
  @override
  Future<void> guardarAlerta(Alerta a) async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Archivos implements ArchivoRepository {
  @override
  Future<String?> tomarFoto(String recorridoId) async => null;
  @override
  Future<String> guardarRutaOffline(Sendero sendero) async => '';
  @override
  Future<void> eliminarRutaOffline(String senderoId) async {}
  @override
  Future<String> exportarGpx(Recorrido recorrido, List<Fotografia> fotos) async => '';
}

class _Ajustes implements AjustesRepository {
  @override
  double umbralDesvioM() => 60;
  @override
  Future<void> guardarUmbralDesvio(double metros) async {}
  @override
  DateTime? ultimaSincronizacion() => null;
  @override
  Future<void> guardarUltimaSincronizacion(DateTime fecha) async {}
}
