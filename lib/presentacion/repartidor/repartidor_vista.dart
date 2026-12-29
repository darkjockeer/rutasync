import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/ruta.dart';
import '../comun/tema.dart';
import '../demo/conexion_cubit.dart';
import 'detalle_entrega.dart';
import 'inicio_ruta.dart';
import 'ruta_bloc.dart';

/// La app del repartidor: próxima parada, registro y cola por enviar.
class RepartidorVista extends StatefulWidget {
  const RepartidorVista({super.key, this.enMarco = false});

  /// Dentro del teléfono dibujado se agregan la hora y la cámara frontal.
  final bool enMarco;

  @override
  State<RepartidorVista> createState() => _RepartidorVistaState();
}

class _RepartidorVistaState extends State<RepartidorVista> {
  String? _abierta;
  bool _noSePudo = false;

  void _volver() => setState(() => _abierta = null);

  void _abrir(String id, {bool noSePudo = false}) => setState(() {
        _abierta = id;
        _noSePudo = noSePudo;
      });

  @override
  Widget build(BuildContext context) {
    final ruta = context.watch<RutaBloc>().state;
    final entrega = _abierta == null ? null : ruta.buscar(_abierta!);

    return PopScope(
      canPop: entrega == null,
      onPopInvokedWithResult: (salio, _) {
        if (!salio) _volver();
      },
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Material(
          color: Colors.white,
          child: Column(children: [
            Expanded(
              child: Stack(children: [
                Positioned.fill(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: entrega == null
                        ? InicioRuta(
                            ruta: ruta,
                            alAbrir: (e) => _abrir(e.id),
                            alFallar: (e) => _abrir(e.id, noSePudo: true),
                          )
                        : DetalleEntrega(
                            key: ValueKey(entrega.id),
                            entrega: entrega,
                            porEnviar: ruta.porEnviar(entrega.id),
                            noSePudo: _noSePudo,
                            alVolver: _volver,
                          ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: IgnorePointer(
                    child: _BarraEstado(enMarco: widget.enMarco),
                  ),
                ),
              ]),
            ),
            _Cola(ruta: ruta),
          ]),
        ),
      ),
    );
  }
}

class _BarraEstado extends StatelessWidget {
  const _BarraEstado({required this.enMarco});

  final bool enMarco;

  @override
  Widget build(BuildContext context) {
    final enLinea = context.watch<ConexionCubit>().state;
    return SizedBox(
      height: altoBarraEstado,
      child: Stack(alignment: Alignment.center, children: [
        if (enMarco)
          Container(
            width: 92,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: enMarco ? 24 : 16),
          child: Row(children: [
            if (enMarco)
              Text(hora(DateTime.now()),
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w600)),
            const Spacer(),
            if (enLinea)
              const Icon(Icons.wifi, size: 19, semanticLabel: 'En línea')
            else
              Container(
                padding: const EdgeInsets.fromLTRB(8, 3, 10, 3),
                decoration: BoxDecoration(
                  color: Paleta.sinSenal,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(children: [
                  Icon(Icons.wifi_off, size: 15),
                  SizedBox(width: 5),
                  Text('Sin señal',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                ]),
              ),
          ]),
        ),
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
    final letra = enviando ? Colors.white : Paleta.tinta;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      alignment: Alignment.bottomCenter,
      child: cantidad == 0
          ? const SizedBox(width: double.infinity)
          : Container(
              key: const Key('cola'),
              width: double.infinity,
              color: enviando ? Paleta.ruta : Paleta.sinSenal,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 15),
              child: Row(children: [
                if (enviando)
                  SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.4, color: letra),
                  )
                else
                  Icon(Icons.cloud_upload_outlined, size: 22, color: letra),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    enviando
                        ? 'Enviando $registros'
                        : '$registros en tu teléfono. '
                            '${cantidad == 1 ? 'Se envía' : 'Se envían'} al volver la señal.',
                    style: TextStyle(
                        color: letra,
                        fontWeight: FontWeight.w600,
                        height: 1.25),
                  ),
                ),
              ]),
            ),
    );
  }
}
