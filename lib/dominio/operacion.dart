import 'package:equatable/equatable.dart';

import 'entrega.dart';

/// Un cambio hecho en el teléfono que todavía no llega al servidor.
class Operacion extends Equatable {
  const Operacion({
    required this.id,
    required this.entregaId,
    required this.estado,
    required this.creadaEn,
    required this.versionBase,
    this.recibe,
    this.motivo,
    this.foto,
    this.firma = const [],
  });

  factory Operacion.fromJson(Map<String, dynamic> j) => Operacion(
        id: j['id'] as String,
        entregaId: j['entregaId'] as String,
        estado: EstadoEntrega.values.byName(j['estado'] as String),
        creadaEn: DateTime.parse(j['creadaEn'] as String),
        versionBase: j['versionBase'] as int,
        recibe: j['recibe'] as String?,
        motivo: j['motivo'] as String?,
        foto: j['foto'] as String?,
        firma: firmaDesdeJson(j['firma']),
      );

  /// Identificador único. Si la misma operación llega dos veces, el servidor
  /// la reconoce y no la aplica de nuevo.
  final String id;
  final String entregaId;
  final EstadoEntrega estado;
  final DateTime creadaEn;

  /// Versión de la entrega que veía el repartidor al hacer el cambio.
  final int versionBase;
  final String? recibe;
  final String? motivo;
  final String? foto;
  final Firma firma;

  Map<String, dynamic> toJson() => {
        'id': id,
        'entregaId': entregaId,
        'estado': estado.name,
        'creadaEn': creadaEn.toIso8601String(),
        'versionBase': versionBase,
        'recibe': recibe,
        'motivo': motivo,
        'foto': foto,
        'firma': firma,
      };

  @override
  List<Object?> get props => [id];
}
