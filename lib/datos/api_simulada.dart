import 'dart:async';
import 'dart:convert';

import '../dominio/contratos.dart';
import '../dominio/entrega.dart';
import '../dominio/operacion.dart';
import 'semilla.dart';

/// Hace de servidor dentro de la misma app, para que la demo funcione sin
/// instalar nada. Respeta las reglas que tendría uno real: demora en
/// responder, falla sin conexión, ignora duplicados y detecta conflictos.
class ApiSimulada implements ApiEntregas {
  ApiSimulada({
    required Red red,
    required Almacen almacen,
    DateTime Function() ahora = DateTime.now,
    this.demora = const Duration(milliseconds: 700),
  })  : _red = red,
        _almacen = almacen,
        _ahora = ahora {
    _abrir();
  }

  static const clave = 'servidor';

  final Red _red;
  final Almacen _almacen;
  final DateTime Function() _ahora;
  final Duration demora;
  final _cambios = StreamController<List<Entrega>>.broadcast();

  List<Entrega> _ruta = [];
  Set<String> _procesadas = {};

  /// Cuántas de las próximas llamadas van a fallar. Lo usan las pruebas.
  int fallasPendientes = 0;

  List<Entrega> get ruta => List.unmodifiable(_ruta);

  @override
  Stream<List<Entrega>> get cambios => _cambios.stream;

  @override
  Future<List<Entrega>> obtenerRuta() async {
    await _viajar();
    return ruta;
  }

  @override
  Future<Entrega> registrar(Operacion operacion) async {
    await _viajar();
    final actual = _ruta.firstWhere((e) => e.id == operacion.entregaId);
    if (_procesadas.contains(operacion.id)) return actual;

    // Si la versión cambió, alguien más tocó esta entrega mientras el
    // repartidor estaba sin señal. Se conserva lo que pasó en terreno, porque
    // hay una persona que recibió, y se marca para que un humano lo revise.
    final hayConflicto = actual.version != operacion.versionBase;
    final nueva = actual.copyWith(
      estado: operacion.estado,
      recibe: operacion.recibe,
      motivo: operacion.motivo,
      foto: operacion.foto,
      firma: operacion.firma,
      registradaEn: operacion.creadaEn,
      recibidaEn: _ahora(),
      enRevision: hayConflicto,
      version: actual.version + 1,
    );
    _procesadas.add(operacion.id);
    await _reemplazar(nueva);
    return nueva;
  }

  @override
  Future<void> cancelar(String entregaId) async {
    final actual = _ruta.firstWhere((e) => e.id == entregaId);
    if (!actual.pendiente) return;
    final momento = _ahora();
    await _reemplazar(actual.copyWith(
      estado: EstadoEntrega.cancelada,
      registradaEn: momento,
      recibidaEn: momento,
      version: actual.version + 1,
    ));
  }

  Future<void> cerrar() => _cambios.close();

  Future<void> _viajar() async {
    if (!_red.enLinea) throw const SinConexion();
    await Future<void>.delayed(demora);
    if (!_red.enLinea) throw const SinConexion();
    if (fallasPendientes > 0) {
      fallasPendientes--;
      throw const ErrorServidor();
    }
  }

  Future<void> _reemplazar(Entrega nueva) async {
    _ruta = [for (final e in _ruta) e.id == nueva.id ? nueva : e];
    if (_cambios.isClosed) return;
    _cambios.add(ruta);
    await _guardar();
  }

  void _abrir() {
    final texto = _almacen.leer(clave);
    if (texto == null) {
      _ruta = rutaDeEjemplo(_ahora());
      unawaited(_guardar());
      return;
    }
    final json = jsonDecode(texto) as Map<String, dynamic>;
    _ruta = [
      for (final e in json['ruta'] as List)
        Entrega.fromJson(e as Map<String, dynamic>),
    ];
    _procesadas = {...(json['procesadas'] as List).cast<String>()};
  }

  Future<void> _guardar() => _almacen.guardar(
        clave,
        jsonEncode({
          'ruta': [for (final e in _ruta) e.toJson()],
          'procesadas': [..._procesadas],
        }),
      );
}
