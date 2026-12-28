import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../datos/api_simulada.dart';
import '../../dominio/entrega.dart';

class PanelEstado extends Equatable {
  const PanelEstado(this.entregas);

  final List<Entrega> entregas;

  int contar(EstadoEntrega estado) =>
      entregas.where((e) => e.estado == estado).length;

  int get cerradas => entregas.where((e) => !e.pendiente).length;
  int get enRevision => entregas.where((e) => e.enRevision).length;
  int atrasadas(DateTime ahora) =>
      entregas.where((e) => e.atrasada(ahora)).length;

  /// Lo último que supo el servidor, de lo más nuevo a lo más antiguo.
  List<Entrega> get actividad => [
        for (final e in entregas)
          if (e.recibidaEn != null) e,
      ]..sort((a, b) => b.recibidaEn!.compareTo(a.recibidaEn!));

  @override
  List<Object?> get props => [entregas];
}

/// El panel solo ve lo que ya llegó al servidor.
class PanelCubit extends Cubit<PanelEstado> {
  PanelCubit(this._api) : super(PanelEstado(_api.ruta)) {
    _escucha = _api.cambios.listen((ruta) => emit(PanelEstado(ruta)));
  }

  final ApiSimulada _api;
  late final StreamSubscription<List<Entrega>> _escucha;

  Future<void> cancelar(String id) => _api.cancelar(id);

  @override
  Future<void> close() async {
    await _escucha.cancel();
    return super.close();
  }
}
