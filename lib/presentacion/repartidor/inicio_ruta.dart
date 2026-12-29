import 'package:material_ui/material_ui.dart';

import '../../dominio/entrega.dart';
import '../../dominio/ruta.dart';
import '../comun/punto_parada.dart';
import '../comun/tema.dart';

/// Espacio que ocupan la hora y la señal arriba de la pantalla.
const altoBarraEstado = 46.0;

/// La llegada a la próxima parada y, debajo, el resto de la ruta.
class InicioRuta extends StatelessWidget {
  const InicioRuta({
    super.key,
    required this.ruta,
    required this.alAbrir,
    required this.alFallar,
  });

  final Ruta ruta;
  final ValueChanged<Entrega> alAbrir;
  final ValueChanged<Entrega> alFallar;

  @override
  Widget build(BuildContext context) {
    if (ruta.entregas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final siguiente = ruta.siguiente;
    final lista = _lista(siguiente);
    if (siguiente == null) {
      return Padding(
        padding: const EdgeInsets.only(top: altoBarraEstado),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          children: [
            Text('Ruta terminada', style: senal(28)),
            const SizedBox(height: 4),
            Text('Las ${ruta.entregas.length} paradas quedaron registradas.',
                style: const TextStyle(color: Paleta.gris, fontSize: 16)),
            const SizedBox(height: 14),
            ...lista,
          ],
        ),
      );
    }
    return LayoutBuilder(builder: (context, limites) {
      final altoMapa = (limites.maxHeight * .44).clamp(170.0, 380.0);
      return Stack(children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: altoMapa,
          child: _Llegada(orden: siguiente.orden),
        ),
        Positioned.fill(
          top: altoMapa - 20,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Paleta.tinta.withValues(alpha: .13),
                  blurRadius: 24,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              children: [
                ..._proxima(siguiente),
                const Divider(height: 1, color: Paleta.linea),
                ...lista,
              ],
            ),
          ),
        ),
      ]);
    });
  }

  List<Widget> _proxima(Entrega e) => [
        Text(e.cliente, style: senal(28)),
        const SizedBox(height: 3),
        Text('${e.direccion}, ${e.comuna}',
            style: const TextStyle(fontSize: 16.5)),
        Text(
          '${bultos(e.bultos)}, '
          '${e.atrasada(DateTime.now()) ? 'era a las' : 'antes de las'} '
          '${hora(e.limite)}',
          style: const TextStyle(color: Paleta.gris, fontSize: 15),
        ),
        const SizedBox(height: 14),
        FilledButton(
          key: const Key('registrar'),
          onPressed: () => alAbrir(e),
          child: const Text('Registrar entrega'),
        ),
        TextButton(
          onPressed: () => alFallar(e),
          style: TextButton.styleFrom(foregroundColor: Paleta.rojo),
          child: const Text('No se pudo entregar'),
        ),
      ];

  /// Primero lo recién hecho y después lo que falta.
  List<Widget> _lista(Entrega? siguiente) => [
        for (final e in ruta.entregas.reversed)
          if (!e.pendiente) _fila(e),
        for (final e in ruta.entregas)
          if (e.pendiente && e.id != siguiente?.id) _fila(e),
      ];

  Widget _fila(Entrega e) => _Fila(
        entrega: e,
        porEnviar: ruta.porEnviar(e.id),
        alTocar: () => alAbrir(e),
      );
}

/// Vista en tres dimensiones de la llegada, con los edificios reales.
class _Llegada extends StatelessWidget {
  const _Llegada({required this.orden});

  final int orden;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          layoutBuilder: (actual, previos) => Stack(
              fit: StackFit.expand,
              children: [...previos, if (actual != null) actual]),
          child: Image.asset(
            'assets/mapa/llegada$orden.webp',
            key: ValueKey(orden),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Mapa de la llegada a la parada $orden',
          ),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0, .3],
              colors: [Color(0xF2EEF1F4), Color(0x00EEF1F4)],
            ),
          ),
        ),
        Center(
          child: Transform.translate(
            offset: const Offset(0, -28),
            child: SizedBox(
              width: 44,
              height: 56,
              child: CustomPaint(
                painter: const _PintorGota(),
                child: Align(
                  alignment: const Alignment(0, -.38),
                  child: Text('$orden',
                      style: senal(22, color: Colors.white, alto: 1)),
                ),
              ),
            ),
          ),
        ),
      ]);
}

class _PintorGota extends CustomPainter {
  const _PintorGota();

  @override
  void paint(Canvas canvas, Size size) {
    final gota = Path()
      ..moveTo(22, 55)
      ..cubicTo(16, 45, 3, 35, 3, 21)
      ..arcToPoint(const Offset(41, 21), radius: const Radius.circular(19))
      ..cubicTo(41, 35, 28, 45, 22, 55)
      ..close();
    canvas
      ..drawShadow(gota, Paleta.tinta, 5, false)
      ..drawPath(gota, Paint()..color = Paleta.tinta)
      ..drawPath(
        gota,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_PintorGota anterior) => false;
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.entrega,
    required this.porEnviar,
    required this.alTocar,
  });

  final Entrega entrega;
  final bool porEnviar;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final e = entrega;
    final detalle = switch (e.estado) {
      EstadoEntrega.pendiente => 'Antes de las ${hora(e.limite)}',
      EstadoEntrega.entregada => 'Recibió ${e.recibe}',
      EstadoEntrega.fallida => e.motivo ?? e.estado.nombre,
      EstadoEntrega.cancelada => 'Cancelada por el supervisor',
    };
    return InkWell(
      onTap: alTocar,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Paleta.linea))),
        child: Row(children: [
          PuntoParada(entrega: e),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(e.cliente,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: senal(17, alto: 1.2)),
                Text(detalle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Paleta.gris)),
              ],
            ),
          ),
          if (porEnviar)
            const Tooltip(
              message: 'Guardada en el teléfono, falta enviarla',
              child: Icon(Icons.cloud_upload_outlined,
                  size: 20, color: Paleta.sinSenalTexto),
            ),
        ]),
      ),
    );
  }
}
