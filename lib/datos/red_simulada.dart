import 'dart:async';

import '../dominio/contratos.dart';

/// Conexión que se corta y vuelve con un botón. En una app real, esta clase
/// se reemplaza por una que consulte la red del teléfono.
class RedSimulada implements Red {
  final _cambios = StreamController<bool>.broadcast();
  bool _enLinea = true;

  @override
  bool get enLinea => _enLinea;

  @override
  Stream<bool> get cambios => _cambios.stream;

  void cambiar({required bool enLinea}) {
    if (_enLinea == enLinea) return;
    _enLinea = enLinea;
    _cambios.add(enLinea);
  }

  Future<void> cerrar() => _cambios.close();
}
