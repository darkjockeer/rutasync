import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import '../comun/firma.dart';
import '../comun/foto_comprobante.dart';
import '../comun/punto_parada.dart';
import '../comun/tema.dart';
import 'estado_parada.dart';

/// Todo lo que la oficina sabe de una parada. Se abre desde el mapa.
class FichaParada extends StatelessWidget {
  const FichaParada({super.key, required this.entrega, required this.alCerrar});

  final Entrega entrega;
  final VoidCallback alCerrar;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    final foto = e.foto;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            PuntoParada(entrega: e),
            const SizedBox(width: 11),
            Expanded(child: Text(e.cliente, style: senal(21))),
            IconButton(
              key: const Key('cerrar-ficha'),
              onPressed: alCerrar,
              tooltip: 'Cerrar',
              icon: const Icon(Icons.close, size: 20),
            ),
          ]),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text('${e.direccion}, ${e.comuna}'),
                Text('${bultos(e.bultos)}, pedido ${e.id}',
                    style: const TextStyle(color: Paleta.gris)),
                const SizedBox(height: 8),
                EstadoParada(entrega: e),
                if (foto != null) ...[
                  const SizedBox(height: 12),
                  FotoComprobante(
                      foto: foto, tomadaEn: e.registradaEn, alto: 138),
                ],
                if (e.firma.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(height: 84, child: DibujoFirma(firma: e.firma)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
