import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import 'tema.dart';

/// El número de la parada o, si ya se cerró, cómo terminó.
class PuntoParada extends StatelessWidget {
  const PuntoParada({
    super.key,
    required this.entrega,
    this.diametro = 30,
    this.elegida = false,
  });

  final Entrega entrega;
  final double diametro;

  /// Con la ficha abierta en el mapa.
  final bool elegida;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    final fondo = e.enRevision
        ? Paleta.violeta
        : e.pendiente
            ? Colors.white
            : e.estado.color;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: diametro,
      height: diametro,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: fondo,
        border: Border.all(
          width: 2,
          color: e.pendiente ? Paleta.tinta : Colors.white,
        ),
        boxShadow: [
          if (elegida)
            BoxShadow(
                color: Paleta.ruta.withValues(alpha: .38), spreadRadius: 6),
          BoxShadow(
            color: Paleta.tinta.withValues(alpha: .25),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: e.pendiente
          ? Text('${e.orden}',
              style: senal(diametro * .52, color: Paleta.tinta, alto: 1))
          : Icon(e.enRevision ? Icons.priority_high : e.estado.icono,
              size: diametro * .6, color: Colors.white),
    );
  }
}
