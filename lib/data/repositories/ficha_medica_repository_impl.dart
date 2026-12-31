import 'dart:convert';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/ficha_medica.dart';
import '../../domain/repositories/ficha_medica_repository.dart';
import '../datasources/local/preferencias_datasource.dart';

class FichaMedicaRepositoryImpl implements FichaMedicaRepository {
  FichaMedicaRepositoryImpl(this._prefs);
  final PreferenciasDataSource _prefs;

  String _clave(String uid) => '${AppConstants.prefMedicalCard}_$uid';

  @override
  FichaMedica leer(String usuarioId) {
    final raw = _prefs.leerString(_clave(usuarioId));
    if (raw == null) return const FichaMedica();
    final m = jsonDecode(raw) as Map<String, dynamic>;
    String campo(String k) => m[k] as String? ?? '';
    return FichaMedica(
      tipoSangre: campo('tipoSangre'),
      alergias: campo('alergias'),
      condiciones: campo('condiciones'),
      medicamentos: campo('medicamentos'),
      notas: campo('notas'),
    );
  }

  @override
  Future<void> guardar(String usuarioId, FichaMedica f) async => _prefs.guardarString(
        _clave(usuarioId),
        jsonEncode({
          'tipoSangre': f.tipoSangre,
          'alergias': f.alergias,
          'condiciones': f.condiciones,
          'medicamentos': f.medicamentos,
          'notas': f.notas,
        }),
      );
}
