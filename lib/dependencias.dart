import 'datos/api_simulada.dart';
import 'datos/entregas_repositorio_local.dart';
import 'datos/red_simulada.dart';
import 'dominio/contratos.dart';

/// Arma la app con sus piezas. Para usar un servidor real basta con cambiar
/// [ApiSimulada] y [RedSimulada] aquí; las pantallas no se enteran.
class Dependencias {
  Dependencias._(this.red, this.api, this.repositorio);

  factory Dependencias.crear({
    required Almacen almacen,
    DateTime Function() ahora = DateTime.now,
    Duration demora = const Duration(milliseconds: 700),
  }) {
    final red = RedSimulada();
    final api =
        ApiSimulada(red: red, almacen: almacen, ahora: ahora, demora: demora);
    final repositorio = EntregasRepositorioLocal(
        api: api, almacen: almacen, red: red, ahora: ahora);
    return Dependencias._(red, api, repositorio);
  }

  final RedSimulada red;
  final ApiSimulada api;
  final EntregasRepositorio repositorio;

  static const _claveJornada = 'jornada';

  /// Empieza una ruta nueva si la guardada es de otro turno.
  static Future<void> prepararJornada(Almacen almacen, DateTime ahora) async {
    final guardada = DateTime.tryParse(almacen.leer(_claveJornada) ?? '');
    final vigente = guardada != null && ahora.difference(guardada).inHours < 6;
    if (!vigente) await reiniciarJornada(almacen, ahora);
  }

  static Future<void> reiniciarJornada(Almacen almacen, DateTime ahora) async {
    await almacen.borrar(ApiSimulada.clave);
    await almacen.borrar(EntregasRepositorioLocal.clave);
    await almacen.guardar(_claveJornada, ahora.toIso8601String());
  }

  Future<void> cerrar() async {
    await repositorio.cerrar();
    await api.cerrar();
    await red.cerrar();
  }
}
