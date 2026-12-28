import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import 'tema.dart';

/// Recuadro para firmar con el dedo o el mouse.
class PanelFirma extends StatefulWidget {
  const PanelFirma({super.key, required this.firma, required this.alCambiar});

  final Firma firma;
  final ValueChanged<Firma> alCambiar;

  @override
  State<PanelFirma> createState() => _PanelFirmaState();
}

class _PanelFirmaState extends State<PanelFirma> {
  void _punto(Offset p, Size tamano, {bool nuevo = false}) {
    final x = (p.dx / tamano.width).clamp(0.0, 1.0);
    final y = (p.dy / tamano.height).clamp(0.0, 1.0);
    final trazos = [
      for (final t in widget.firma) [...t]
    ];
    if (nuevo || trazos.isEmpty) {
      trazos.add([x, y]);
    } else {
      trazos.last.addAll([x, y]);
    }
    widget.alCambiar(trazos);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 132,
      child: LayoutBuilder(builder: (context, limites) {
        final tamano = limites.biggest;
        return Semantics(
          label: 'Recuadro para firmar',
          child: Listener(
            onPointerDown: (e) => _punto(e.localPosition, tamano, nuevo: true),
            onPointerMove: (e) => _punto(e.localPosition, tamano),
            // Gana el gesto, para que la lista no se desplace al firmar.
            child: GestureDetector(
              onVerticalDragUpdate: (_) {},
              onHorizontalDragUpdate: (_) {},
              child: DibujoFirma(firma: widget.firma),
            ),
          ),
        );
      }),
    );
  }
}

class DibujoFirma extends StatelessWidget {
  const DibujoFirma({super.key, required this.firma});

  final Firma firma;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Paleta.papelBorde),
        ),
        child: CustomPaint(
          painter: _PintorFirma(firma),
          child: firma.isEmpty
              ? const Center(
                  child: Text('Firma aquí',
                      style: TextStyle(color: Paleta.tintaSuave)))
              : const SizedBox.expand(),
        ),
      );
}

class _PintorFirma extends CustomPainter {
  _PintorFirma(this.firma);

  final Firma firma;

  @override
  void paint(Canvas canvas, Size size) {
    final lapiz = Paint()
      ..color = Paleta.tinta
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final t in firma) {
      Offset punto(int i) => Offset(t[i] * size.width, t[i + 1] * size.height);
      final camino = Path()..moveTo(punto(0).dx, punto(0).dy);
      for (var i = 2; i + 1 < t.length; i += 2) {
        final previo = punto(i - 2);
        final actual = punto(i);
        final medio = (previo + actual) / 2;
        camino.quadraticBezierTo(previo.dx, previo.dy, medio.dx, medio.dy);
      }
      final fin = punto(t.length - 2);
      camino.lineTo(fin.dx, fin.dy);
      canvas.drawPath(camino, lapiz);
    }
  }

  @override
  bool shouldRepaint(_PintorFirma anterior) => anterior.firma != firma;
}
