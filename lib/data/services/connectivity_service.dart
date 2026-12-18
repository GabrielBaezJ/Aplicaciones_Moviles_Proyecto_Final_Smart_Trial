import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/repositories/dispositivo_repositories.dart';

class ConnectivityService implements ConectividadRepository {
  final _c = Connectivity();

  bool _enLinea(List<ConnectivityResult> r) => r.any((e) => e != ConnectivityResult.none);

  @override
  Stream<bool> get cambios => _c.onConnectivityChanged.map(_enLinea).distinct();

  @override
  Future<bool> estaEnLinea() async => _enLinea(await _c.checkConnectivity());
}
