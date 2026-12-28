import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../dominio/entrega.dart';
import '../comun/tema.dart';
import '../demo/conexion_cubit.dart';
import 'mapa_ruta.dart';
import 'panel_cubit.dart';

/// Lo que ve la oficina. Solo muestra lo que ya llegó al servidor.
class SupervisorVista extends StatelessWidget {
  const SupervisorVista({super.key});

  @override
  Widget build(BuildContext context) {
    final panel = context.watch<PanelCubit>().state;
    return LayoutBuilder(builder: (context, limites) {
      final dosColumnas = limites.maxWidth >= 720;
      final paradas = _Paradas(panel: panel);
      final actividad = _Actividad(panel: panel);
      return ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Avance(panel: panel),
          const SizedBox(height: 16),
          Container(
            height: dosColumnas ? 300 : 220,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: Paleta.calzada,
              borderRadius: BorderRadius.circular(14),
            ),
            child: MapaRuta(entregas: panel.entregas),
          ),
          const SizedBox(height: 20),
          if (dosColumnas)
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(flex: 6, child: paradas),
              const SizedBox(width: 28),
              Expanded(flex: 5, child: actividad),
            ])
          else ...[
            actividad,
            const SizedBox(height: 20),
            paradas,
          ],
        ],
      );
    });
  }
}

/// Un bloque por parada, pintado según su estado.
class _Avance extends StatelessWidget {
  const _Avance({required this.panel});

  final PanelEstado panel;

  @override
  Widget build(BuildContext context) {
    final conSenal = context.watch<ConexionCubit>().state;
    final atrasadas = panel.atrasadas(DateTime.now());
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(
        spacing: 16,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('${panel.cerradas} de ${panel.entregas.length} paradas cerradas',
              key: const Key('avance'), style: senal(30, color: Paleta.papel)),
          if (!conSenal)
            const Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.wifi_off, size: 17, color: Paleta.amarillo),
              SizedBox(width: 6),
              Text('Sin contacto con el repartidor',
                  style: TextStyle(
                      color: Paleta.amarillo, fontWeight: FontWeight.w600)),
            ]),
        ],
      ),
      const SizedBox(height: 12),
      Row(children: [
        for (final e in panel.entregas)
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              height: 12,
              margin: const EdgeInsets.only(right: 4),
              decoration: BoxDecoration(
                color:
                    e.enRevision ? Paleta.violetaClaro : e.estado.sobreAsfalto,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ]),
      const SizedBox(height: 12),
      Wrap(spacing: 22, runSpacing: 6, children: [
        _Cuenta(panel.contar(EstadoEntrega.entregada), 'entregadas',
            Paleta.verdeClaro),
        _Cuenta(panel.contar(EstadoEntrega.fallida), 'no entregadas',
            Paleta.rojoClaro),
        _Cuenta(atrasadas, 'atrasadas', Paleta.amarillo),
        _Cuenta(panel.enRevision, 'en revisión', Paleta.violetaClaro),
      ]),
    ]);
  }
}

class _Cuenta extends StatelessWidget {
  const _Cuenta(this.numero, this.texto, this.color);

  final int numero;
  final String texto;
  final Color color;

  @override
  Widget build(BuildContext context) => Text.rich(TextSpan(children: [
        TextSpan(
            text: '$numero ',
            style: senal(20, color: numero == 0 ? Paleta.grava : color)),
        TextSpan(
            text: texto,
            style: const TextStyle(color: Paleta.grava, fontSize: 15)),
      ]));
}

class _Paradas extends StatelessWidget {
  const _Paradas({required this.panel});

  final PanelEstado panel;

  @override
  Widget build(BuildContext context) {
    final ahora = DateTime.now();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Paradas', style: senal(20, color: Paleta.papel)),
      const SizedBox(height: 6),
      for (final e in panel.entregas)
        Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Paleta.berma))),
          child: Row(children: [
            SizedBox(
              width: 26,
              child: Text('${e.orden}', style: senal(17, color: Paleta.grava)),
            ),
            Expanded(
              child: Text(e.cliente,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Paleta.papel, fontSize: 15)),
            ),
            const SizedBox(width: 8),
            if (e.pendiente) ...[
              Text(hora(e.limite),
                  style: TextStyle(
                      color:
                          e.atrasada(ahora) ? Paleta.amarillo : Paleta.grava)),
              TextButton(
                key: Key('cancelar-${e.id}'),
                onPressed: () => context.read<PanelCubit>().cancelar(e.id),
                style: TextButton.styleFrom(foregroundColor: Paleta.papel),
                child: const Text('Cancelar'),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Text(
                  e.enRevision ? 'En revisión' : e.estado.nombre,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: e.enRevision
                        ? Paleta.violetaClaro
                        : e.estado.sobreAsfalto,
                  ),
                ),
              ),
          ]),
        ),
    ]);
  }
}

class _Actividad extends StatelessWidget {
  const _Actividad({required this.panel});

  final PanelEstado panel;

  @override
  Widget build(BuildContext context) {
    final eventos = panel.actividad;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Lo último que llegó', style: senal(20, color: Paleta.papel)),
      const SizedBox(height: 10),
      if (eventos.isEmpty)
        const Text(
          'Todavía no hay novedades. Registra una entrega en el teléfono y '
          'aparecerá aquí.',
          style: TextStyle(color: Paleta.grava, height: 1.4),
        ),
      for (final e in eventos)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
              width: 50,
              child: Text(hora(e.recibidaEn!),
                  style: senal(16, color: Paleta.grava, alto: 1.35)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${e.cliente}: ${e.estado.nombre.toLowerCase()}',
                    style: const TextStyle(color: Paleta.papel, fontSize: 15),
                  ),
                  if (e.recibe != null || e.motivo != null)
                    Text(e.motivo ?? 'Recibió ${e.recibe}',
                        style: const TextStyle(color: Paleta.grava)),
                  if (e.desfase.inSeconds >= 2)
                    Text(
                      'Hecho sin señal, llegó ${duracion(e.desfase)} después',
                      style: const TextStyle(color: Paleta.amarillo),
                    ),
                  if (e.enRevision)
                    const Text(
                      'La habías cancelado, pero ya estaba hecha. '
                      'Revísala con el cliente.',
                      style: TextStyle(color: Paleta.violetaClaro),
                    ),
                ],
              ),
            ),
          ]),
        ),
    ]);
  }
}
