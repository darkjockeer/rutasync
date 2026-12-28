import 'package:shared_preferences/shared_preferences.dart';

import '../dominio/contratos.dart';

class AlmacenPreferencias implements Almacen {
  AlmacenPreferencias(this._prefs);

  static Future<AlmacenPreferencias> abrir() async =>
      AlmacenPreferencias(await SharedPreferences.getInstance());

  final SharedPreferences _prefs;

  @override
  String? leer(String clave) => _prefs.getString(clave);

  @override
  Future<void> guardar(String clave, String valor) =>
      _prefs.setString(clave, valor);

  @override
  Future<void> borrar(String clave) => _prefs.remove(clave);
}

/// Para las pruebas.
class AlmacenMemoria implements Almacen {
  final Map<String, String> datos = {};

  @override
  String? leer(String clave) => datos[clave];

  @override
  Future<void> guardar(String clave, String valor) async =>
      datos[clave] = valor;

  @override
  Future<void> borrar(String clave) async => datos.remove(clave);
}
