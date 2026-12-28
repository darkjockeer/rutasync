import 'package:equatable/equatable.dart';

import 'entrega.dart';
import 'operacion.dart';

/// Lo que el repartidor ve en su teléfono: sus paradas y lo que falta enviar.
class Ruta extends Equatable {
  const Ruta({
    this.entregas = const [],
    this.cola = const [],
    this.sincronizando = false,
  });

  final List<Entrega> entregas;
  final List<Operacion> cola;
  final bool sincronizando;

  int get cerradas => entregas.where((e) => !e.pendiente).length;

  Entrega? get siguiente {
    for (final e in entregas) {
      if (e.pendiente) return e;
    }
    return null;
  }

  Entrega? buscar(String id) {
    for (final e in entregas) {
      if (e.id == id) return e;
    }
    return null;
  }

  bool porEnviar(String entregaId) =>
      cola.any((op) => op.entregaId == entregaId);

  @override
  List<Object?> get props => [entregas, cola, sincronizando];
}
