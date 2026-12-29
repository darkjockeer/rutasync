import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dominio/entrega.dart';
import '../comun/tema.dart';
import 'estado_parada.dart';
import 'mapa_ruta.dart';
import 'panel_cubit.dart';

/// Alto de una fila de paradas en la cuadrícula.
const _altoFila = 142.0;

/// Lo que ve la oficina. Solo muestra lo que ya llegó al servidor.
class SupervisorVista extends StatelessWidget {
  const SupervisorVista({super.key, this.margenIzquierdo = 0, this.aviso});

  /// Franja que en pantallas anchas queda debajo del teléfono.
  final double margenIzquierdo;

  /// Explicación de la demo, que se muestra sobre el mapa.
  final Widget? aviso;

  @override
  Widget build(BuildContext context) {
    final panel = context.watch<PanelCubit>().state;
    return LayoutBuilder(builder: (context, limites) {
      final ancho = limites.maxWidth - margenIzquierdo;
      final compacto = ancho < 560;
      final columnas = switch (ancho) {
        >= 880 => 4,
        >= 640 => 3,
        >= 440 => 2,
        _ => 1,
      };
      return ListView(
        padding: EdgeInsets.only(bottom: compacto ? 24 : 0),
        children: [
          if (compacto)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: _Avance(panel: panel),
            ),
          MapaRuta(
            entregas: panel.entregas,
            altoDisponible: compacto
                ? double.infinity
                : limites.maxHeight -
                    _altoFila * (panel.entregas.length / columnas).ceil(),
            compacto: compacto,
            encima: [
              if (!compacto)
                Positioned(
                  left: margenIzquierdo + 24,
                  top: 22,
                  child: _TarjetaAvance(panel: panel),
                ),
              Positioned(
                left: margenIzquierdo + 24,
                right: 24,
                bottom: 24,
                child: Center(child: aviso),
              ),
              const Positioned(right: 6, bottom: 3, child: _Creditos()),
            ],
          ),
          Padding(
            padding: EdgeInsets.only(left: margenIzquierdo),
            child: _Paradas(entregas: panel.entregas, columnas: columnas),
          ),
        ],
      );
    });
  }
}

class _TarjetaAvance extends StatelessWidget {
  const _TarjetaAvance({required this.panel});

  final PanelEstado panel;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Paleta.tinta.withValues(alpha: .14),
              blurRadius: 28,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: _Avance(panel: panel),
      );
}

class _Avance extends StatelessWidget {
  const _Avance({required this.panel});

  final PanelEstado panel;

  @override
  Widget build(BuildContext context) {
    final cuentas = [
      _cuenta(panel.contar(EstadoEntrega.entregada) - panel.enRevision,
          'entregada', 'entregadas'),
      _cuenta(
          panel.contar(EstadoEntrega.fallida), 'no entregada', 'no entregadas'),
      _cuenta(panel.enRevision, 'en revisión', 'en revisión'),
      _cuenta(panel.contar(EstadoEntrega.cancelada), 'cancelada', 'canceladas'),
      _cuenta(panel.atrasadas(DateTime.now()), 'atrasada', 'atrasadas'),
    ].nonNulls;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${panel.cerradas} de ${panel.entregas.length} paradas cerradas',
            key: const Key('avance'), style: senal(27)),
        const SizedBox(height: 2),
        Text(cuentas.isEmpty ? 'La ruta va a tiempo' : cuentas.join(', '),
            style: const TextStyle(color: Paleta.gris, fontSize: 15)),
      ],
    );
  }

  static String? _cuenta(int n, String una, String varias) =>
      n <= 0 ? null : '$n ${n == 1 ? una : varias}';
}

class _Creditos extends StatelessWidget {
  const _Creditos();

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: () =>
            launchUrl(Uri.parse('https://www.openstreetmap.org/copyright')),
        child: Container(
          color: Colors.white.withValues(alpha: .75),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: const Text(
            '© OpenFreeMap © OpenMapTiles © OpenStreetMap',
            style: TextStyle(fontSize: 11, color: Paleta.gris),
          ),
        ),
      );
}

/// Todas las paradas en una cuadrícula, para verlas sin desplazarse.
class _Paradas extends StatelessWidget {
  const _Paradas({required this.entregas, required this.columnas});

  final List<Entrega> entregas;
  final int columnas;

  @override
  Widget build(BuildContext context) => Column(children: [
        for (var i = 0; i < entregas.length; i += columnas)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = i; j < i + columnas; j++)
                  Expanded(
                    child: j < entregas.length
                        ? _Parada(
                            entrega: entregas[j],
                            alta: columnas > 1,
                            ultima: j == i + columnas - 1,
                          )
                        : const SizedBox(),
                  ),
              ],
            ),
          ),
      ]);
}

class _Parada extends StatelessWidget {
  const _Parada({
    required this.entrega,
    required this.alta,
    required this.ultima,
  });

  final Entrega entrega;
  final bool alta;
  final bool ultima;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    final foto = e.foto;
    const linea = BorderSide(color: Paleta.linea);
    return Container(
      constraints: BoxConstraints(minHeight: alta ? _altoFila : 0),
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 12),
      decoration: BoxDecoration(
        border: Border(bottom: linea, right: ultima ? BorderSide.none : linea),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(children: [
                  TextSpan(
                      text: '${e.orden}  ',
                      style: const TextStyle(color: Paleta.gris)),
                  TextSpan(text: e.cliente),
                ]),
                style: senal(18, alto: 1.15),
              ),
              const SizedBox(height: 3),
              EstadoParada(entrega: e),
              if (e.pendiente) _cancelar(context),
            ],
          ),
        ),
        if (foto != null) ...[
          const SizedBox(width: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Image.asset(foto,
                width: 74,
                height: 74,
                fit: BoxFit.cover,
                semanticLabel: 'Foto del comprobante'),
          ),
        ],
      ]),
    );
  }

  Widget _cancelar(BuildContext context) => TextButton(
        key: Key('cancelar-${entrega.id}'),
        onPressed: () => context.read<PanelCubit>().cancelar(entrega.id),
        style: TextButton.styleFrom(
          foregroundColor: Paleta.gris,
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, 38),
          textStyle: const TextStyle(
            fontFamily: 'Barlow',
            fontSize: 15,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.underline,
          ),
        ),
        child: const Text('Cancelar'),
      );
}
