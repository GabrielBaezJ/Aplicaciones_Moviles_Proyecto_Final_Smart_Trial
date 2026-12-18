import 'package:shared_preferences/shared_preferences.dart';

class PreferenciasDataSource {
  PreferenciasDataSource(this._prefs);
  final SharedPreferences _prefs;

  double? leerDouble(String k) => _prefs.getDouble(k);
  Future<bool> guardarDouble(String k, double v) => _prefs.setDouble(k, v);
  String? leerString(String k) => _prefs.getString(k);
  Future<bool> guardarString(String k, String v) => _prefs.setString(k, v);
  int? leerInt(String k) => _prefs.getInt(k);
  Future<bool> guardarInt(String k, int v) => _prefs.setInt(k, v);
}
