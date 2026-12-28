import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/ruta.dart';
import '../comun/tema.dart';
import '../demo/conexion_cubit.dart';
import 'detalle_entrega.dart';
import 'lista_paradas.dart';
import 'ruta_bloc.dart';

/// La app del repartidor: lista de paradas, detalle y cola por enviar.
class RepartidorVista extends StatefulWidget {
  const RepartidorVista({super.key});

  @override
  State<RepartidorVista> createState() => _RepartidorVistaState();
}

class _RepartidorVistaState extends State<RepartidorVista> {
  String? _abierta;

  void _volver() => setState(() => _abierta = null);

  @override
  Widget build(BuildContext context) {
    final ruta = context.watch<RutaBloc>().state;
    final entrega = _abierta == null ? null : ruta.buscar(_abierta!);

    return PopScope(
      canPop: entrega == null,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _volver();
      },
      child: Material(
        color: Paleta.papel,
        child: Column(children: [
          _Encabezado(ruta: ruta),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: entrega == null
                  ? ListaParadas(
                      ruta: ruta,
                      alAbrir: (e) => setState(() => _abierta = e.id),
                    )
                  : DetalleEntrega(
                      key: ValueKey(entrega.id),
                      entrega: entrega,
                      porEnviar: ruta.porEnviar(entrega.id),
                      alVolver: _volver,
                    ),
            ),
          ),
          _Cola(ruta: ruta),
        ]),
      ),
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.ruta});

  final Ruta ruta;

  @override
  Widget build(BuildContext context) {
    final enLinea = context.watch<ConexionCubit>().state;
    return Container(
      color: Paleta.asfalto,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Row(children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tu ruta de hoy', style: senal(22, color: Paleta.papel)),
              const SizedBox(height: 2),
              Text('${ruta.cerradas} de ${ruta.entregas.length} paradas listas',
                  style: const TextStyle(color: Paleta.grava)),
            ],
          ),
        ),
        Icon(enLinea ? Icons.wifi : Icons.wifi_off,
            size: 18, color: enLinea ? Paleta.verdeClaro : Paleta.amarillo),
        const SizedBox(width: 6),
        Text(enLinea ? 'En línea' : 'Sin señal',
            style: TextStyle(
                fontWeight: FontWeight.w600,
                color: enLinea ? Paleta.verdeClaro : Paleta.amarillo)),
      ]),
    );
  }
}

/// Muestra qué falta enviar. Aparece solo cuando hay algo pendiente.
class _Cola extends StatelessWidget {
  const _Cola({required this.ruta});

  final Ruta ruta;

  @override
  Widget build(BuildContext context) {
    final cantidad = ruta.cola.length;
    final enviando = ruta.sincronizando && cantidad > 0;
    final registros = cantidad == 1 ? '1 registro' : '$cantidad registros';
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.bottomCenter,
      child: cantidad == 0
          ? const SizedBox(width: double.infinity)
          : Container(
              key: const Key('cola'),
              width: double.infinity,
              color: enviando ? Paleta.verdeClaro : Paleta.amarillo,
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
              child: Row(children: [
                if (enviando)
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: Paleta.tinta),
                  )
                else
                  const Icon(Icons.save_outlined,
                      size: 20, color: Paleta.tinta),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    enviando
                        ? 'Enviando $registros'
                        : '$registros en tu teléfono. '
                            '${cantidad == 1 ? 'Se envía' : 'Se envían'} al volver la señal.',
                    style: const TextStyle(
                        color: Paleta.tinta, fontWeight: FontWeight.w600),
                  ),
                ),
              ]),
            ),
    );
  }
}
