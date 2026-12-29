import 'dart:ui';

/// Las calles de la ruta sobre `assets/mapa/santiago.webp`: un tramo por
/// parada, con puntos x,y en diezmilésimas del ancho y del alto del mapa.
const _calles = [
  '654,8598 1173,8554 1159,8241 1155,7917 1170,7548 1317,7540 '
      '1317,7401',
  '1317,7401 1309,6858 1647,6856 1914,7014 2024,6010 1971,5855 '
      '1917,5572 1936,5558 1958,5622 2043,5642',
  '2043,5642 2056,5645 2052,5709 2056,5711 2079,5456 2155,5398 '
      '2154,5273 2219,5251 2439,5272 2461,5263 2488,5208 2503,5198 '
      '2598,5200 2626,5224 2710,5349 2965,5065 3010,5237 3026,5342 '
      '3115,5324 3205,5263 3235,5262 3506,5508 3511,5482',
  '3511,5482 3565,5250 3778,5435 3792,5476 3853,5537 4064,4914 '
      '4249,4465 4403,4587 4503,4550 4543,4567 4571,4596 4653,4773 '
      '4900,5215 4934,5307 5066,5553 5112,5619 5190,5237 5535,5556 '
      '5529,5608 5532,5659 5546,5711 5568,5747 6041,6108 6042,6100',
  '6042,6100 6049,6053 6041,6048 6050,6059 6041,6108 6152,6193 '
      '6382,4177 6401,4033 6436,4048',
  '6436,4048 6703,4175 6683,3661 6670,2886 7402,2697 7592,2607 '
      '7922,2506 7912,2179 7918,2096 7925,2088 8132,2121 8160,1727 '
      '8338,1769 8359,1451',
  '8359,1451 8361,1414 8532,1459 8694,1526 9134,1580 9151,1591 '
      '9194,1657 9319,1706 9278,2197 9308,2206 9304,2259 9329,2266 '
      '9325,2317 9365,2330',
  '9365,2330 9325,2317 9329,2266 9304,2259 9308,2206 9278,2197 '
      '9235,2694 9167,3325 9130,3334 9113,3356 9105,3397 9075,3413 '
      '8954,3382 8919,4041 8758,4027 8739,4785 8718,4836 8692,4784 '
      '8687,4998',
];

/// La ruta dibujada para un tamaño de mapa.
class Trazado {
  Trazado(Size mapa) : tramos = [for (final c in _calles) _camino(c, mapa)] {
    _medidas = [for (final t in tramos) t.computeMetrics().first];
  }

  final List<Path> tramos;
  late final List<PathMetric> _medidas;

  static Path _camino(String calles, Size mapa) {
    final puntos = [
      for (final punto in calles.split(' '))
        if (punto.split(',') case [final x, final y])
          Offset(
            int.parse(x) / 10000 * mapa.width,
            int.parse(y) / 10000 * mapa.height,
          ),
    ];
    return Path()..addPolygon(puntos, false);
  }

  /// La parte de un tramo ya recorrida, con [avance] entre 0 y 1.
  Path recorrido(int tramo, double avance) =>
      _medidas[tramo].extractPath(0, _medidas[tramo].length * avance);

  /// Punto de la ruta para un [avance] contado en paradas: 2.5 es a medio
  /// camino entre la segunda y la tercera.
  Offset posicion(double avance) {
    final tramo = avance.floor().clamp(0, tramos.length - 1);
    final medida = _medidas[tramo];
    final parte = (avance - tramo).clamp(0.0, 1.0);
    return medida.getTangentForOffset(medida.length * parte)!.position;
  }

  Offset parada(int orden) => posicion(orden.toDouble());
}
