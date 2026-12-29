import 'dart:async';
import 'dart:convert';

import '../dominio/contratos.dart';
import '../dominio/entrega.dart';
import '../dominio/operacion.dart';
import '../dominio/ruta.dart';

/// Repositorio que primero guarda en el teléfono y después avisa al servidor.
///
/// Cada cambio sigue el mismo camino, haya o no internet:
///  1. se aplica en la copia local, así la pantalla responde al instante;
///  2. entra a una cola que queda guardada en el dispositivo;
///  3. la cola se envía en orden apenas hay conexión.
class EntregasRepositorioLocal implements EntregasRepositorio {
  EntregasRepositorioLocal({
    required ApiEntregas api,
    required Almacen almacen,
    required Red red,
    DateTime Function() ahora = DateTime.now,
    this.esperaBase = const Duration(milliseconds: 400),
  })  : _api = api,
        _almacen = almacen,
        _red = red,
        _ahora = ahora {
    _escuchaRed = red.cambios.listen((enLinea) {
      if (enLinea) unawaited(sincronizar());
    });
    _escuchaApi = api.cambios.listen((servidor) {
      if (_red.enLinea) _recibir(servidor);
    });
  }

  static const clave = 'telefono';
  static const maxIntentos = 4;

  final ApiEntregas _api;
  final Almacen _almacen;
  final Red _red;
  final DateTime Function() _ahora;
  final Duration esperaBase;
  final _ruta = StreamController<Ruta>.broadcast();

  late final StreamSubscription<bool> _escuchaRed;
  late final StreamSubscription<List<Entrega>> _escuchaApi;

  List<Entrega> _entregas = [];
  List<Operacion> _cola = [];
  bool _sincronizando = false;

  @override
  Ruta get actual =>
      Ruta(entregas: _entregas, cola: _cola, sincronizando: _sincronizando);

  @override
  Stream<Ruta> observar() => _ruta.stream;

  @override
  Future<void> cargar() async {
    final texto = _almacen.leer(clave);
    if (texto != null) {
      final json = jsonDecode(texto) as Map<String, dynamic>;
      _entregas = [
        for (final e in json['entregas'] as List)
          Entrega.fromJson(e as Map<String, dynamic>),
      ];
      _cola = [
        for (final o in json['cola'] as List)
          Operacion.fromJson(o as Map<String, dynamic>),
      ];
      _avisar();
    }
    await sincronizar();
  }

  @override
  Future<void> confirmar(String id,
          {required String recibe, String? foto, Firma firma = const []}) =>
      _registrar(id, EstadoEntrega.entregada,
          recibe: recibe, foto: foto, firma: firma);

  @override
  Future<void> marcarFallida(String id,
          {required String motivo, String? foto}) =>
      _registrar(id, EstadoEntrega.fallida, motivo: motivo, foto: foto);

  @override
  Future<void> sincronizar() async {
    if (_sincronizando || !_red.enLinea) return;
    _sincronizando = true;
    _avisar();

    var completa = false;
    try {
      await _enviarCola();
      _recibir(await _api.obtenerRuta());
      completa = true;
    } on SinConexion {
      // La cola sigue guardada. Se retoma cuando vuelva la señal.
    } on ErrorServidor {
      // Se agotaron los intentos. Se retoma con el próximo cambio.
    } finally {
      _sincronizando = false;
      _avisar();
    }

    // Pudo entrar algo a la cola mientras se pedía la ruta.
    if (completa && _cola.isNotEmpty) await sincronizar();
  }

  @override
  Future<void> cerrar() async {
    await _escuchaRed.cancel();
    await _escuchaApi.cancel();
    await _ruta.close();
  }

  Future<void> _registrar(
    String id,
    EstadoEntrega estado, {
    String? recibe,
    String? motivo,
    String? foto,
    Firma firma = const [],
  }) async {
    final entrega = _entregas.firstWhere((e) => e.id == id);
    if (!entrega.pendiente) return;

    final momento = _ahora();
    _entregas = [
      for (final e in _entregas)
        e.id == id
            ? e.copyWith(
                estado: estado,
                recibe: recibe,
                motivo: motivo,
                foto: foto,
                firma: firma,
                registradaEn: momento,
              )
            : e,
    ];
    _cola = [
      ..._cola,
      Operacion(
        id: '$id-${momento.microsecondsSinceEpoch}',
        entregaId: id,
        estado: estado,
        creadaEn: momento,
        versionBase: entrega.version,
        recibe: recibe,
        motivo: motivo,
        foto: foto,
        firma: firma,
      ),
    ];
    _avisar();
    await _guardar();
    unawaited(sincronizar());
  }

  Future<void> _enviarCola() async {
    var intentos = 0;
    while (_cola.isNotEmpty) {
      try {
        final confirmada = await _api.registrar(_cola.first);
        _cola = _cola.sublist(1);
        _entregas = [
          for (final e in _entregas) e.id == confirmada.id ? confirmada : e,
        ];
        intentos = 0;
        _avisar();
        await _guardar();
      } on ErrorServidor {
        intentos++;
        if (intentos >= maxIntentos) rethrow;
        // Espera cada vez más, para no saturar un servidor con problemas.
        await Future<void>.delayed(esperaBase * (1 << (intentos - 1)));
      }
    }
  }

  void _recibir(List<Entrega> servidor) {
    _entregas = mezclar(servidor: servidor, local: _entregas, cola: _cola);
    _avisar();
    unawaited(_guardar());
  }

  void _avisar() {
    if (!_ruta.isClosed) _ruta.add(actual);
  }

  Future<void> _guardar() async {
    if (_ruta.isClosed) return;
    await _almacen.guardar(
      clave,
      jsonEncode({
        'entregas': [for (final e in _entregas) e.toJson()],
        'cola': [for (final o in _cola) o.toJson()],
      }),
    );
  }
}

/// Manda el servidor, salvo en las entregas con cambios sin enviar: esas
/// conservan lo que hizo el repartidor hasta que el servidor lo reciba.
List<Entrega> mezclar({
  required List<Entrega> servidor,
  required List<Entrega> local,
  required List<Operacion> cola,
}) {
  final sinEnviar = {for (final op in cola) op.entregaId};
  final locales = {for (final e in local) e.id: e};
  return [
    for (final e in servidor) sinEnviar.contains(e.id) ? locales[e.id] ?? e : e,
  ];
}
