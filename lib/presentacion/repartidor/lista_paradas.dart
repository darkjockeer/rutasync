import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import '../../dominio/ruta.dart';
import '../comun/tema.dart';

/// Las paradas unidas por una línea, como un recorrido.
class ListaParadas extends StatelessWidget {
  const ListaParadas({super.key, required this.ruta, required this.alAbrir});

  final Ruta ruta;
  final ValueChanged<Entrega> alAbrir;

  @override
  Widget build(BuildContext context) {
    if (ruta.entregas.isEmpty) {
      return const Center(
          child: CircularProgressIndicator(color: Paleta.tinta));
    }
    final siguiente = ruta.siguiente?.id;
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: ruta.entregas.length,
      itemBuilder: (_, i) {
        final e = ruta.entregas[i];
        return _Parada(
          entrega: e,
          esSiguiente: e.id == siguiente,
          porEnviar: ruta.porEnviar(e.id),
          primera: i == 0,
          ultima: i == ruta.entregas.length - 1,
          alTocar: () => alAbrir(e),
        );
      },
    );
  }
}

class _Parada extends StatelessWidget {
  const _Parada({
    required this.entrega,
    required this.esSiguiente,
    required this.porEnviar,
    required this.primera,
    required this.ultima,
    required this.alTocar,
  });

  final Entrega entrega;
  final bool esSiguiente;
  final bool porEnviar;
  final bool primera;
  final bool ultima;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    final atrasada = e.atrasada(DateTime.now());
    final detalle = switch (e.estado) {
      EstadoEntrega.pendiente => atrasada
          ? 'Atrasada, era a las ${hora(e.limite)}'
          : 'Antes de las ${hora(e.limite)}',
      EstadoEntrega.entregada => 'Recibió ${e.recibe}',
      EstadoEntrega.fallida => e.motivo ?? e.estado.nombre,
      EstadoEntrega.cancelada => 'Cancelada por el supervisor',
    };

    return InkWell(
      onTap: alTocar,
      child: Container(
        color: esSiguiente ? Paleta.amarillo.withValues(alpha: .22) : null,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _Nodo(entrega: e, primera: primera, ultima: ultima),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.cliente,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: senal(18)),
                    Text('${e.direccion}, ${e.comuna}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Paleta.tintaSuave)),
                    Text(
                      detalle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: atrasada ? Paleta.rojo : e.estado.sobrePapel,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (porEnviar)
              const Tooltip(
                message: 'Guardada en el teléfono, falta enviarla',
                child: Icon(Icons.cloud_upload_outlined,
                    size: 20, color: Paleta.tintaSuave),
              )
            else if (e.pendiente)
              const Icon(Icons.chevron_right, color: Paleta.tintaSuave),
          ]),
        ),
      ),
    );
  }
}

class _Nodo extends StatelessWidget {
  const _Nodo({
    required this.entrega,
    required this.primera,
    required this.ultima,
  });

  final Entrega entrega;
  final bool primera;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    Widget tramo(bool visible) => Expanded(
          child: Container(width: 3, color: visible ? Paleta.papelBorde : null),
        );
    return SizedBox(
      width: 30,
      child: Column(children: [
        tramo(!primera),
        Container(
          width: 30,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: e.pendiente ? Colors.white : e.estado.sobrePapel,
            border: Border.all(
                width: 2,
                color: e.pendiente ? Paleta.tinta : e.estado.sobrePapel),
          ),
          child: e.pendiente
              ? Text('${e.orden}', style: senal(15))
              : Icon(e.estado.icono, size: 17, color: Colors.white),
        ),
        tramo(!ultima),
      ]),
    );
  }
}
