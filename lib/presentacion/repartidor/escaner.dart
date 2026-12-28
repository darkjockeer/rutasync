import 'package:material_ui/material_ui.dart';

import '../comun/tema.dart';

/// Lectura simulada del código de barras del paquete, para que la demo no
/// tenga que pedir permiso de cámara en el navegador.
class Escaner extends StatefulWidget {
  const Escaner({
    super.key,
    required this.codigo,
    required this.listo,
    required this.alLeer,
  });

  final String codigo;
  final bool listo;
  final VoidCallback alLeer;

  @override
  State<Escaner> createState() => _EscanerState();
}

class _EscanerState extends State<Escaner> with SingleTickerProviderStateMixin {
  late final AnimationController _laser = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..addStatusListener((estado) {
      if (estado == AnimationStatus.completed) widget.alLeer();
    });

  @override
  void dispose() {
    _laser.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: widget.listo ? Paleta.verde : Paleta.papelBorde,
            width: widget.listo ? 2 : 1),
      ),
      child: Row(children: [
        SizedBox(
          width: 118,
          height: 48,
          child: AnimatedBuilder(
            animation: _laser,
            builder: (_, __) => CustomPaint(
              painter: _PintorCodigo(
                  widget.codigo, _laser.isAnimating ? _laser.value : null),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: widget.listo
              ? Row(children: [
                  const Icon(Icons.check, color: Paleta.verde, size: 20),
                  const SizedBox(width: 6),
                  Text('Leído', style: senal(17, color: Paleta.verde)),
                ])
              : FilledButton(
                  key: const Key('escanear'),
                  onPressed: () => _laser.forward(from: 0),
                  child: const Text('Escanear'),
                ),
        ),
      ]),
    );
  }
}

class _PintorCodigo extends CustomPainter {
  _PintorCodigo(this.codigo, this.avance);

  final String codigo;
  final double? avance;

  @override
  void paint(Canvas canvas, Size size) {
    final barra = Paint()..color = Paleta.tinta;
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      final letra = codigo.codeUnitAt(i % codigo.length) + i * 7;
      final ancho = 1.2 + (letra % 3) * 1.1;
      canvas.drawRect(Rect.fromLTWH(x, 0, ancho, size.height), barra);
      x += ancho + 1.4 + (letra % 4) * .8;
      i++;
    }
    final a = avance;
    if (a != null) {
      canvas.drawRect(
        Rect.fromLTWH(a * size.width - 1.5, -4, 3, size.height + 8),
        Paint()..color = Paleta.rojo,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorCodigo anterior) =>
      anterior.avance != avance || anterior.codigo != codigo;
}
