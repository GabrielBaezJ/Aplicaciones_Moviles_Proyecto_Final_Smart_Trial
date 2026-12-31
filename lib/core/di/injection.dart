import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/assets/sendero_asset_datasource.dart';
import '../../data/datasources/local/app_database.dart';
import '../../data/datasources/local/emergencia_local_datasource.dart';
import '../../data/datasources/local/preferencias_datasource.dart';
import '../../data/datasources/local/recorrido_local_datasource.dart';
import '../../data/datasources/local/sendero_local_datasource.dart';
import '../../data/datasources/remote/auth_remote_datasource.dart';
import '../../data/datasources/remote/clima_remote_datasource.dart';
import '../../data/datasources/remote/recorrido_remote_datasource.dart';
import '../../data/datasources/remote/sendero_remote_datasource.dart';
import '../../data/repositories/ajustes_repository_impl.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/clima_repository_impl.dart';
import '../../data/repositories/emergencia_repository_impl.dart';
import '../../data/repositories/ficha_medica_repository_impl.dart';
import '../../data/repositories/recorrido_repository_impl.dart';
import '../../data/repositories/sendero_repository_impl.dart';
import '../../data/services/connectivity_service.dart';
import '../../data/services/file_service.dart';
import '../../data/services/location_service.dart';
import '../../data/services/notification_service.dart';
import '../../data/services/offline_map_service.dart';
import '../../data/services/sensor_service.dart';
import '../../domain/repositories/ajustes_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/clima_repository.dart';
import '../../domain/repositories/dispositivo_repositories.dart';
import '../../domain/repositories/emergencia_repository.dart';
import '../../domain/repositories/ficha_medica_repository.dart';
import '../../domain/repositories/recorrido_repository.dart';
import '../../domain/repositories/sendero_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/recorrido_usecases.dart';
import '../../domain/usecases/sendero_usecases.dart';
import '../../presentation/viewmodels/ajustes_viewmodel.dart';
import '../../presentation/viewmodels/auth_viewmodel.dart';
import '../../presentation/viewmodels/catalogo_viewmodel.dart';
import '../../presentation/viewmodels/emergencia_viewmodel.dart';
import '../../presentation/viewmodels/ficha_medica_viewmodel.dart';
import '../../presentation/viewmodels/grabacion_viewmodel.dart';
import '../../presentation/viewmodels/historial_viewmodel.dart';
import '../../presentation/viewmodels/sendero_detalle_viewmodel.dart';
import '../../presentation/viewmodels/sync_viewmodel.dart';

/// Composición de dependencias (data -> domain -> presentation) con Provider.
List<SingleChildWidget> buildProviders(SharedPreferences prefs) => [
      // ---- Infraestructura ----
      Provider<AppDatabase>.value(value: AppDatabase.instance),
      Provider<PreferenciasDataSource>.value(value: PreferenciasDataSource(prefs)),
      Provider<Dio>(create: (_) => Dio()),

      // ---- Servicios de dispositivo ----
      Provider<UbicacionRepository>(create: (_) => LocationService()),
      Provider<SensoresRepository>(create: (_) => SensorService()),
      Provider<NotificacionesRepository>(create: (_) => NotificationService()),
      Provider<MapaOfflineRepository>(create: (_) => OfflineMapService()),
      Provider<ConectividadRepository>(create: (_) => ConnectivityService()),
      Provider<ArchivoRepository>(create: (_) => FileService()),

      // ---- Repositorios ----
      Provider<AuthRepository>(
        create: (_) => AuthRepositoryImpl(
          AuthRemoteDataSource(FirebaseAuth.instance, FirebaseFirestore.instance),
        ),
      ),
      Provider<SenderoRepository>(
        create: (c) => SenderoRepositoryImpl(
          SenderoLocalDataSource(c.read<AppDatabase>()),
          SenderoAssetDataSource(),
          SenderoRemoteDataSource(FirebaseFirestore.instance),
        ),
      ),
      Provider<RecorridoRepository>(
        create: (c) => RecorridoRepositoryImpl(
          RecorridoLocalDataSource(c.read<AppDatabase>()),
          RecorridoRemoteDataSource(FirebaseFirestore.instance),
        ),
      ),
      Provider<EmergenciaRepository>(
        create: (c) => EmergenciaRepositoryImpl(EmergenciaLocalDataSource(c.read<AppDatabase>())),
      ),
      Provider<ClimaRepository>(
        create: (c) => ClimaRepositoryImpl(
          ClimaRemoteDataSource(c.read<Dio>()),
          c.read<PreferenciasDataSource>(),
        ),
      ),
      Provider<AjustesRepository>(
        create: (c) => AjustesRepositoryImpl(c.read<PreferenciasDataSource>()),
      ),

      Provider<FichaMedicaRepository>(
        create: (c) => FichaMedicaRepositoryImpl(c.read<PreferenciasDataSource>()),
      ),

      // ---- Casos de uso ----
      Provider<ObtenerSenderos>(create: (c) => ObtenerSenderos(c.read<SenderoRepository>())),
      Provider<DescargarSendero>(
        create: (c) => DescargarSendero(
          c.read<SenderoRepository>(),
          c.read<MapaOfflineRepository>(),
          c.read<ArchivoRepository>(),
        ),
      ),
      Provider<EliminarDescarga>(
        create: (c) => EliminarDescarga(
          c.read<SenderoRepository>(),
          c.read<MapaOfflineRepository>(),
          c.read<ArchivoRepository>(),
        ),
      ),
      Provider<EvaluarDesviacion>(create: (_) => EvaluarDesviacion()),
      Provider<CalcularEstadisticas>(create: (_) => CalcularEstadisticas()),

      // ---- ViewModels globales (MVVM) ----
      ChangeNotifierProvider<AuthViewModel>(
        create: (c) => AuthViewModel(
          IniciarSesion(c.read<AuthRepository>()),
          RegistrarUsuario(c.read<AuthRepository>()),
          CerrarSesion(c.read<AuthRepository>()),
          RecuperarContrasena(c.read<AuthRepository>()),
          c.read<AuthRepository>(),
        ),
      ),
      ChangeNotifierProvider<AjustesViewModel>(
        create: (c) => AjustesViewModel(c.read<AjustesRepository>()),
      ),
      ChangeNotifierProvider<FichaMedicaViewModel>(
        create: (c) => FichaMedicaViewModel(c.read<FichaMedicaRepository>()),
      ),
      ChangeNotifierProvider<SyncViewModel>(
        create: (c) => SyncViewModel(
          c.read<ConectividadRepository>(),
          c.read<SenderoRepository>(),
          c.read<RecorridoRepository>(),
          c.read<AjustesRepository>(),
          c.read<AuthViewModel>(),
        ),
      ),
      ChangeNotifierProvider<CatalogoViewModel>(
        create: (c) => CatalogoViewModel(c.read<ObtenerSenderos>(), c.read<SyncViewModel>()),
      ),
      ChangeNotifierProvider<HistorialViewModel>(
        create: (c) => HistorialViewModel(c.read<RecorridoRepository>(), c.read<SyncViewModel>()),
      ),
      ChangeNotifierProvider<EmergenciaViewModel>(
        create: (c) => EmergenciaViewModel(c.read<EmergenciaRepository>(), c.read<UbicacionRepository>()),
      ),
      ChangeNotifierProvider<GrabacionViewModel>(
        create: (c) => GrabacionViewModel(
          ubicacion: c.read<UbicacionRepository>(),
          sensores: c.read<SensoresRepository>(),
          recorridos: c.read<RecorridoRepository>(),
          notificaciones: c.read<NotificacionesRepository>(),
          archivos: c.read<ArchivoRepository>(),
          evaluarDesviacion: c.read<EvaluarDesviacion>(),
          calcularEstadisticas: c.read<CalcularEstadisticas>(),
          ajustes: c.read<AjustesViewModel>(),
        ),
      ),
    ];

/// ViewModels con ciclo de vida por pantalla (se crean en la página).
SenderoDetalleViewModel crearDetalleVm(BuildContext ctx) => SenderoDetalleViewModel(
      ctx.read<SenderoRepository>(),
      ctx.read<ClimaRepository>(),
      ctx.read<DescargarSendero>(),
      ctx.read<EliminarDescarga>(),
    );

RecorridoDetalleViewModel crearRecorridoDetalleVm(BuildContext ctx) =>
    RecorridoDetalleViewModel(ctx.read<RecorridoRepository>(), ctx.read<ArchivoRepository>());
