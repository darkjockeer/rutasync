import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import '../comun/tema.dart';

/// En qué está una parada: su plazo o, si ya se cerró, cómo terminó.
class EstadoParada extends StatelessWidget {
  const EstadoParada({super.key, required this.entrega});

  final Entrega entrega;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: entrega.pendiente ? _pendiente(entrega) : _cerrada(entrega),
      );

  List<Widget> _pendiente(Entrega e) => [
        if (e.atrasada(DateTime.now()))
          Text(
            'Atrasada, era a las ${hora(e.limite)}',
            style: const TextStyle(
                color: Paleta.sinSenalTexto, fontWeight: FontWeight.w600),
          )
        else
          Text('Antes de las ${hora(e.limite)}',
              style: const TextStyle(color: Paleta.gris)),
      ];

  List<Widget> _cerrada(Entrega e) {
    final quien = e.recibe == null ? e.motivo : 'Recibió ${e.recibe}';
    return [
      Text(
        e.enRevision ? 'En revisión' : e.estado.nombre,
        style: TextStyle(
          color: e.enRevision ? Paleta.violeta : e.estado.color,
          fontWeight: FontWeight.w600,
        ),
      ),
      if (e.enRevision)
        const Text('La cancelaste, pero ya estaba hecha.',
            style: TextStyle(color: Paleta.gris))
      else if (quien != null)
        Text(quien, style: const TextStyle(color: Paleta.gris)),
      if (e.hechaSinSenal)
        Text(
          'Hecha sin señal, llegó ${duracion(e.desfase)} después',
          style: const TextStyle(color: Paleta.sinSenalTexto),
        ),
    ];
  }
}
