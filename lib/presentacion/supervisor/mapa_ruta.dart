import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/entrega.dart';
import '../comun/punto_parada.dart';
import '../comun/tema.dart';
import '../demo/conexion_cubit.dart';
import 'ficha_parada.dart';
import 'panel_cubit.dart';
import 'trazado.dart';

/// Parte del alto del mapa que siempre queda a la vista: la que usa la ruta.
const _altoMinimo = .76;

/// El mapa de Santiago con la ruta y el camión en su última posición conocida.
/// Al tocar una parada se abre su ficha.
class MapaRuta extends StatefulWidget {
  const MapaRuta({
    super.key,
    required this.entregas,
    this.altoDisponible = double.infinity,
    this.compacto = false,
    this.encima = const [],
  });

  final List<Entrega> entregas;

  /// Si el mapa completo no cabe, se recortan sus bordes de arriba y abajo.
  final double altoDisponible;
  final bool compacto;

  /// Lo que va sobre el mapa, pero debajo de la ficha.
  final List<Widget> encima;

  @override
  State<MapaRuta> createState() => _MapaRutaState();
}

class _MapaRutaState extends State<MapaRuta> {
  String? _elegida;

  void _cerrar() => setState(() => _elegida = null);

  void _tocar(Entrega e) {
    if (widget.compacto) {
      _abrirAbajo(e.id);
    } else {
      setState(() => _elegida = _elegida == e.id ? null : e.id);
    }
  }

  /// En el teléfono no hay espacio sobre el mapa: la ficha sube desde abajo.
  void _abrirAbajo(String id) {
    final panel = context.read<PanelCubit>();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      builder: (context) => SafeArea(
        child: BlocBuilder<PanelCubit, PanelEstado>(
          bloc: panel,
          builder: (context, estado) => FichaParada(
            entrega: estado.entregas.firstWhere((e) => e.id == id),
            alCerrar: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entregas = widget.entregas;
    final compacto = widget.compacto;
    final enLinea = context.watch<ConexionCubit>().state;
    final cortadaEn = context.read<ConexionCubit>().cortadaEn;
    final cerradas = entregas.where((e) => !e.pendiente).length;
    final diametro = compacto ? 22.0 : 30.0;
    final elegida = entregas.where((e) => e.id == _elegida).firstOrNull;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label:
          'Mapa de la ruta: $cerradas de ${entregas.length} paradas cerradas',
      child: LayoutBuilder(builder: (context, limites) {
        final completo = Size(limites.maxWidth, limites.maxWidth / 2);
        final alto = widget.altoDisponible
            .clamp(completo.height * _altoMinimo, completo.height);
        // Algo menos arriba, donde la parada 6 queda cerca del borde.
        final corte = (completo.height - alto) * .46;
        final visible = Size(completo.width, alto);
        final trazado = Trazado(completo);
        Offset parada(Entrega e) =>
            trazado.parada(e.orden).translate(0, -corte);
        Widget entero(Widget child) => Positioned(
              left: 0,
              top: -corte,
              width: completo.width,
              height: completo.height,
              child: child,
            );

        return SizedBox.fromSize(
          size: visible,
          child: Material(
            type: MaterialType.transparency,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: _avance(entregas)),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeInOutCubic,
              child: _Fondo(enLinea: enLinea),
              builder: (_, avance, fondo) => Stack(children: [
                entero(GestureDetector(onTap: _cerrar, child: fondo)),
                entero(IgnorePointer(
                  child: CustomPaint(
                    painter: _PintorRuta(
                        trazado, entregas, avance, compacto ? .65 : 1),
                  ),
                )),
                for (final e in entregas)
                  Positioned.fromRect(
                    rect: Rect.fromCircle(
                        center: parada(e), radius: diametro / 2 + 6),
                    child: Semantics(
                      button: true,
                      label: 'Parada ${e.orden}, ${e.cliente}',
                      excludeSemantics: true,
                      child: InkWell(
                        key: Key('punto-${e.id}'),
                        customBorder: const CircleBorder(),
                        onTap: () => _tocar(e),
                        child: Center(
                          child: PuntoParada(
                            entrega: e,
                            diametro: diametro,
                            elegida: e.id == _elegida,
                          ),
                        ),
                      ),
                    ),
                  ),
                _Camion(
                  punta: trazado.posicion(avance).translate(0, -corte),
                  mapa: visible,
                  tamano: compacto ? 32 : 46,
                  aviso: enLinea || cortadaEn == null
                      ? null
                      : 'Sin contacto desde las ${hora(cortadaEn)}',
                ),
                ...widget.encima,
                if (elegida != null)
                  Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _JuntoAlPunto(parada(elegida), diametro / 2),
                      child: _Globo(
                        child: FichaParada(
                          key: ValueKey(elegida.id),
                          entrega: elegida,
                          alCerrar: _cerrar,
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
        );
      }),
    );
  }
}

/// Ubica la ficha al lado de su parada, sin salirse del mapa.
class _JuntoAlPunto extends SingleChildLayoutDelegate {
  const _JuntoAlPunto(this.punto, this.radio);

  final Offset punto;
  final double radio;

  static const _margen = 12.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints limites) =>
      BoxConstraints(maxWidth: 304, maxHeight: limites.maxHeight - _margen * 2);

  @override
  Offset getPositionForChild(Size mapa, Size ficha) {
    final derecha = punto.dx + radio + _margen;
    final cabe = derecha + ficha.width + _margen <= mapa.width;
    return Offset(
      cabe ? derecha : punto.dx - radio - _margen - ficha.width,
      (punto.dy - ficha.height / 2)
          .clamp(_margen, mapa.height - ficha.height - _margen),
    );
  }

  @override
  bool shouldRelayout(_JuntoAlPunto anterior) =>
      anterior.punto != punto || anterior.radio != radio;
}

class _Globo extends StatelessWidget {
  const _Globo({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: Paleta.tinta.withValues(alpha: .28),
              blurRadius: 34,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      );
}

/// Índice de la última parada cerrada, contando desde 1.
double _avance(List<Entrega> entregas) {
  final i = entregas.lastIndexWhere((e) =>
      e.estado == EstadoEntrega.entregada || e.estado == EstadoEntrega.fallida);
  return i + 1.0;
}

/// Sin contacto con el repartidor, el mapa pierde color.
class _Fondo extends StatelessWidget {
  const _Fondo({required this.enLinea});

  final bool enLinea;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(end: enLinea ? 1 : .3),
        duration: const Duration(milliseconds: 700),
        child: Image.asset('assets/mapa/santiago.webp',
            fit: BoxFit.fill, filterQuality: FilterQuality.medium),
        builder: (_, color, mapa) => ColorFiltered(
          colorFilter: ColorFilter.matrix(_saturacion(color)),
          child: mapa,
        ),
      );
}

List<double> _saturacion(double s) {
  final r = .2126 * (1 - s);
  final g = .7152 * (1 - s);
  final b = .0722 * (1 - s);
  return [
    ...[r + s, g, b, 0, 0],
    ...[r, g + s, b, 0, 0],
    ...[r, g, b + s, 0, 0],
    ...[0, 0, 0, 1, 0],
  ];
}

class _PintorRuta extends CustomPainter {
  _PintorRuta(this.trazado, this.entregas, this.avance, this.escala);

  final Trazado trazado;
  final List<Entrega> entregas;
  final double avance;
  final double escala;

  @override
  void paint(Canvas canvas, Size size) {
    Paint linea(Color color, double ancho) => Paint()
      ..color = color
      ..strokeWidth = ancho * escala
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final tramo in trazado.tramos) {
      canvas.drawPath(tramo, linea(Colors.white, 9));
    }
    for (final tramo in trazado.tramos) {
      canvas.drawPath(tramo, linea(Paleta.rutaPendiente, 5));
    }
    for (var i = 0; i < avance && i < entregas.length; i++) {
      final color = entregas[i].hechaSinSenal ? Paleta.sinSenal : Paleta.ruta;
      final parte = (avance - i).clamp(0.0, 1.0);
      canvas.drawPath(trazado.recorrido(i, parte), linea(color, 5));
    }
  }

  @override
  bool shouldRepaint(_PintorRuta anterior) =>
      anterior.avance != avance ||
      anterior.entregas != entregas ||
      anterior.trazado != trazado;
}

/// El camión sobre su punto del mapa. Con [aviso], se pone amarillo y lo dice.
class _Camion extends StatelessWidget {
  const _Camion({
    required this.punta,
    required this.mapa,
    required this.tamano,
    required this.aviso,
  });

  final Offset punta;
  final Size mapa;
  final double tamano;
  final String? aviso;

  @override
  Widget build(BuildContext context) {
    final sinSenal = aviso != null;
    final aLaDerecha = punta.dx < mapa.width * .6;
    // Cerca del borde de arriba no cabe sobre el punto y se pone debajo.
    final lado = punta.dy < tamano + 18 ? 1 : -1;
    final centro = punta.translate(0, lado * (tamano * .5 + 11));
    return Positioned.fill(
      child: IgnorePointer(
        child: Stack(children: [
          Positioned.fromRect(
            rect: Rect.fromCenter(
                center: punta.translate(0, lado * 9), width: 14, height: 8),
            child: Transform.flip(
              flipY: lado > 0,
              child: const CustomPaint(painter: _PintorPunta()),
            ),
          ),
          Positioned.fromRect(
            rect: Rect.fromCircle(center: centro, radius: tamano / 2),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: sinSenal ? Paleta.sinSenal : Paleta.tinta,
                border: Border.all(color: Colors.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Paleta.tinta.withValues(alpha: .35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(Icons.local_shipping,
                  size: tamano * .52,
                  color: sinSenal ? Paleta.tinta : Colors.white),
            ),
          ),
          Positioned(
            top: centro.dy - 15,
            left: aLaDerecha ? centro.dx + tamano / 2 + 8 : null,
            right: aLaDerecha ? null : mapa.width - centro.dx + tamano / 2 + 8,
            child: AnimatedOpacity(
              opacity: sinSenal ? 1 : 0,
              duration: const Duration(milliseconds: 400),
              child: Container(
                height: 30,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(5),
                  boxShadow: [
                    BoxShadow(
                      color: Paleta.tinta.withValues(alpha: .18),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(aviso ?? '',
                    style: const TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _PintorPunta extends CustomPainter {
  const _PintorPunta();

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()
          ..addPolygon([
            Offset.zero,
            Offset(size.width, 0),
            Offset(size.width / 2, size.height),
          ], true),
        Paint()..color = Colors.white,
      );

  @override
  bool shouldRepaint(_PintorPunta anterior) => false;
}
