import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../datos/red_simulada.dart';

/// Verdadero cuando el teléfono del repartidor tiene internet.
class ConexionCubit extends Cubit<bool> {
  ConexionCubit(this._red) : super(_red.enLinea) {
    _escucha = _red.cambios.listen(emit);
  }

  final RedSimulada _red;
  late final StreamSubscription<bool> _escucha;

  void alternar() => _red.cambiar(enLinea: !state);

  @override
  Future<void> close() async {
    await _escucha.cancel();
    return super.close();
  }
}
