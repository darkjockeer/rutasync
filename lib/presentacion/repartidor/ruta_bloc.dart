import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/contratos.dart';
import '../../dominio/entrega.dart';
import '../../dominio/ruta.dart';

sealed class RutaEvento {
  const RutaEvento();
}

final class RutaIniciada extends RutaEvento {
  const RutaIniciada();
}

final class EntregaConfirmada extends RutaEvento {
  const EntregaConfirmada(this.id,
      {required this.recibe, required this.firma, this.foto});

  final String id;
  final String recibe;
  final String? foto;
  final Firma firma;
}

final class EntregaFallida extends RutaEvento {
  const EntregaFallida(this.id, {required this.motivo, this.foto});

  final String id;
  final String motivo;
  final String? foto;
}

/// La pantalla envía eventos y dibuja el estado. No sabe si hay internet:
/// de eso se encarga el repositorio.
class RutaBloc extends Bloc<RutaEvento, Ruta> {
  RutaBloc(this._repositorio) : super(_repositorio.actual) {
    on<RutaIniciada>((_, emit) async {
      final escucha = emit.forEach(_repositorio.observar(), onData: (r) => r);
      await _repositorio.cargar();
      await escucha;
    });
    on<EntregaConfirmada>((e, _) => _repositorio.confirmar(e.id,
        recibe: e.recibe, foto: e.foto, firma: e.firma));
    on<EntregaFallida>((e, _) =>
        _repositorio.marcarFallida(e.id, motivo: e.motivo, foto: e.foto));
  }

  final EntregasRepositorio _repositorio;
}
