import 'package:equatable/equatable.dart';

enum EstadoEntrega { pendiente, entregada, fallida, cancelada }

/// Firma como lista de trazos. Cada trazo guarda [x, y, x, y...] entre 0 y 1,
/// así se dibuja igual en cualquier tamaño de pantalla.
typedef Firma = List<List<double>>;

/// Una parada de la ruta.
class Entrega extends Equatable {
  const Entrega({
    required this.id,
    required this.orden,
    required this.cliente,
    required this.direccion,
    required this.comuna,
    required this.bultos,
    required this.limite,
    this.estado = EstadoEntrega.pendiente,
    this.recibe,
    this.motivo,
    this.foto,
    this.firma = const [],
    this.registradaEn,
    this.recibidaEn,
    this.enRevision = false,
    this.version = 1,
  });

  factory Entrega.fromJson(Map<String, dynamic> j) => Entrega(
        id: j['id'] as String,
        orden: j['orden'] as int,
        cliente: j['cliente'] as String,
        direccion: j['direccion'] as String,
        comuna: j['comuna'] as String,
        bultos: j['bultos'] as int,
        limite: DateTime.parse(j['limite'] as String),
        estado: EstadoEntrega.values.byName(j['estado'] as String),
        recibe: j['recibe'] as String?,
        motivo: j['motivo'] as String?,
        foto: j['foto'] as String?,
        firma: firmaDesdeJson(j['firma']),
        registradaEn: _fecha(j['registradaEn']),
        recibidaEn: _fecha(j['recibidaEn']),
        enRevision: j['enRevision'] as bool,
        version: j['version'] as int,
      );

  final String id;
  final int orden;
  final String cliente;
  final String direccion;
  final String comuna;
  final int bultos;

  /// Hora comprometida con el cliente.
  final DateTime limite;

  final EstadoEntrega estado;
  final String? recibe;
  final String? motivo;

  /// Dónde quedó la foto del comprobante.
  final String? foto;
  final Firma firma;

  /// Hora en que el repartidor la cerró en su teléfono.
  final DateTime? registradaEn;

  /// Hora en que el servidor se enteró. Sin señal, puede ser mucho después.
  final DateTime? recibidaEn;

  /// El servidor detectó dos cambios distintos sobre la misma parada.
  final bool enRevision;

  /// Sube en uno con cada cambio en el servidor. Sirve para detectar conflictos.
  final int version;

  bool get pendiente => estado == EstadoEntrega.pendiente;

  bool atrasada(DateTime ahora) => pendiente && ahora.isAfter(limite);

  /// Se registró sin señal y el servidor lo supo después.
  bool get hechaSinSenal => desfase.inSeconds >= 2;

  /// Cuánto tardó el servidor en enterarse.
  Duration get desfase => registradaEn == null || recibidaEn == null
      ? Duration.zero
      : recibidaEn!.difference(registradaEn!);

  Entrega copyWith({
    EstadoEntrega? estado,
    String? recibe,
    String? motivo,
    String? foto,
    Firma? firma,
    DateTime? registradaEn,
    DateTime? recibidaEn,
    bool? enRevision,
    int? version,
  }) =>
      Entrega(
        id: id,
        orden: orden,
        cliente: cliente,
        direccion: direccion,
        comuna: comuna,
        bultos: bultos,
        limite: limite,
        estado: estado ?? this.estado,
        recibe: recibe ?? this.recibe,
        motivo: motivo ?? this.motivo,
        foto: foto ?? this.foto,
        firma: firma ?? this.firma,
        registradaEn: registradaEn ?? this.registradaEn,
        recibidaEn: recibidaEn ?? this.recibidaEn,
        enRevision: enRevision ?? this.enRevision,
        version: version ?? this.version,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'orden': orden,
        'cliente': cliente,
        'direccion': direccion,
        'comuna': comuna,
        'bultos': bultos,
        'limite': limite.toIso8601String(),
        'estado': estado.name,
        'recibe': recibe,
        'motivo': motivo,
        'foto': foto,
        'firma': firma,
        'registradaEn': registradaEn?.toIso8601String(),
        'recibidaEn': recibidaEn?.toIso8601String(),
        'enRevision': enRevision,
        'version': version,
      };

  @override
  List<Object?> get props => [
        id,
        estado,
        recibe,
        motivo,
        foto,
        firma,
        registradaEn,
        recibidaEn,
        enRevision,
        version,
        limite,
      ];
}

Firma firmaDesdeJson(Object? json) => [
      for (final trazo in json as List? ?? const [])
        [for (final n in trazo as List) (n as num).toDouble()],
    ];

DateTime? _fecha(Object? valor) =>
    valor == null ? null : DateTime.parse(valor as String);
