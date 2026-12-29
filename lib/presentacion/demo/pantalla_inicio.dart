import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../comun/tema.dart';
import '../repartidor/repartidor_vista.dart';
import '../supervisor/supervisor_vista.dart';
import 'conexion_cubit.dart';

final _codigo = Uri.parse('https://github.com/darkjockeer/rutasync');

/// En pantallas anchas muestra el teléfono y el panel lado a lado. En un
/// teléfono real los separa en dos pestañas.
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({
    super.key,
    required this.paso,
    required this.alCorrerDemo,
    required this.alReiniciar,
    required this.alCerrarPaso,
  });

  final String? paso;
  final VoidCallback alCorrerDemo;
  final VoidCallback alReiniciar;
  final VoidCallback alCerrarPaso;

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  int _pestana = 0;

  @override
  Widget build(BuildContext context) {
    final ancha = MediaQuery.sizeOf(context).width >= 1000;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          DecoratedBox(
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Paleta.linea))),
            child: ancha ? _barraAncha() : _barraAngosta(),
          ),
          if (!ancha) _avisoAngosto(),
          Expanded(child: ancha ? _ladoALado() : _pestanas()),
        ]),
      ),
      bottomNavigationBar: ancha
          ? null
          : NavigationBar(
              backgroundColor: Colors.white,
              indicatorColor: Paleta.ruta.withValues(alpha: .14),
              height: 68,
              selectedIndex: _pestana,
              onDestinationSelected: (i) => setState(() => _pestana = i),
              destinations: const [
                NavigationDestination(
                    icon: Icon(Icons.local_shipping_outlined),
                    label: 'Repartidor'),
                NavigationDestination(
                    icon: Icon(Icons.map_outlined), label: 'Supervisor'),
              ],
            ),
    );
  }

  /// El teléfono se apoya sobre el borde del mapa.
  Widget _ladoALado() => ColoredBox(
        color: Paleta.fondo,
        child: Stack(children: [
          Positioned.fill(
            left: 380,
            child: ColoredBox(
              color: Colors.white,
              child: SupervisorVista(margenIzquierdo: 44, aviso: _aviso()),
            ),
          ),
          const Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 424,
            child: Center(
              child: _MarcoTelefono(child: RepartidorVista(enMarco: true)),
            ),
          ),
        ]),
      );

  Widget _pestanas() => IndexedStack(
        index: _pestana,
        sizing: StackFit.expand,
        children: const [RepartidorVista(), SupervisorVista()],
      );

  Widget? _aviso() {
    final paso = widget.paso;
    return paso == null
        ? null
        : _Aviso(texto: paso, alCerrar: widget.alCerrarPaso);
  }

  Widget _avisoAngosto() => AnimatedSize(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.topCenter,
        child: SizedBox(width: double.infinity, child: _aviso()),
      );

  Widget _barraAncha() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 11, 24, 11),
        child: Row(children: [
          const _Marca(),
          const SizedBox(width: 22),
          const Expanded(
            child: Text(
              'Entregas en terreno que siguen funcionando sin internet',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Paleta.gris, fontSize: 15),
            ),
          ),
          TextButton(
            onPressed: () => launchUrl(_codigo),
            child: const Text('Ver código'),
          ),
          const SizedBox(width: 6),
          TextButton(
            onPressed: widget.alReiniciar,
            child: const Text('Reiniciar'),
          ),
          const SizedBox(width: 14),
          OutlinedButton(
            key: const Key('boton-demo'),
            onPressed: widget.alCorrerDemo,
            child: const Text('Ver demo'),
          ),
          const SizedBox(width: 14),
          const BotonRed(),
        ]),
      );

  Widget _barraAngosta() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 4, 10),
        child: Row(children: [
          const _Marca(),
          const Spacer(),
          const BotonRed(),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Más opciones',
            onSelected: (accion) => accion(),
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: widget.alCorrerDemo, child: const Text('Ver demo')),
              PopupMenuItem(
                  value: widget.alReiniciar, child: const Text('Reiniciar')),
              PopupMenuItem(
                  value: () => launchUrl(_codigo),
                  child: const Text('Ver código')),
            ],
          ),
        ]),
      );
}

/// Corta y devuelve internet al teléfono del repartidor.
class BotonRed extends StatelessWidget {
  const BotonRed({super.key});

  @override
  Widget build(BuildContext context) {
    final enLinea = context.watch<ConexionCubit>().state;
    return FilledButton.icon(
      key: const Key('boton-red'),
      onPressed: context.read<ConexionCubit>().alternar,
      icon: Icon(enLinea ? Icons.wifi_off : Icons.wifi, size: 20),
      label: Text(enLinea ? 'Cortar señal' : 'Reconectar'),
      style: FilledButton.styleFrom(
        backgroundColor: enLinea ? Paleta.tinta : Paleta.ruta,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        textStyle: senal(17),
      ),
    );
  }
}

class _Marca extends StatelessWidget {
  const _Marca();

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CustomPaint(size: Size.square(30), painter: _PintorMarca()),
          const SizedBox(width: 10),
          Text('RutaSync', style: senal(25)),
        ],
      );
}

/// Dos paradas unidas por una ruta.
class _PintorMarca extends CustomPainter {
  const _PintorMarca();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 30);
    canvas.drawRRect(
      RRect.fromLTRBR(0, 0, 30, 30, const Radius.circular(7)),
      Paint()..color = Paleta.ruta,
    );
    canvas.drawPath(
      Path()
        ..moveTo(8, 23)
        ..lineTo(8, 16.5)
        ..arcToPoint(const Offset(12, 12.5), radius: const Radius.circular(4))
        ..lineTo(18, 12.5)
        ..arcToPoint(const Offset(22, 8.5),
            radius: const Radius.circular(4), clockwise: false)
        ..lineTo(22, 7),
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas
      ..drawCircle(const Offset(8, 23), 2.8, Paint()..color = Colors.white)
      ..drawCircle(const Offset(22, 7), 2.8, Paint()..color = Paleta.sinSenal);
  }

  @override
  bool shouldRepaint(_PintorMarca anterior) => false;
}

/// Lo que está pasando en la demo guiada.
class _Aviso extends StatelessWidget {
  const _Aviso({required this.texto, required this.alCerrar});

  final String texto;
  final VoidCallback alCerrar;

  @override
  Widget build(BuildContext context) {
    final flota = MediaQuery.sizeOf(context).width >= 1000;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 7, 7, 7),
      constraints: const BoxConstraints(maxWidth: 640),
      decoration: BoxDecoration(
        color: Paleta.tinta,
        borderRadius: BorderRadius.circular(flota ? 8 : 0),
        boxShadow: [
          if (flota)
            BoxShadow(
              color: Paleta.tinta.withValues(alpha: .32),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Row(
        mainAxisSize: flota ? MainAxisSize.min : MainAxisSize.max,
        children: [
          Flexible(
            fit: flota ? FlexFit.loose : FlexFit.tight,
            child:
                Text(texto, style: senal(18, color: Colors.white, alto: 1.25)),
          ),
          const SizedBox(width: 6),
          IconButton(
            onPressed: alCerrar,
            tooltip: 'Ocultar explicación',
            icon: const Icon(Icons.close, size: 20, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _MarcoTelefono extends StatelessWidget {
  const _MarcoTelefono({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        width: 364,
        margin: const EdgeInsets.symmetric(vertical: 18),
        constraints: const BoxConstraints(maxHeight: 780),
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: const Color(0xFF0D1526),
          borderRadius: BorderRadius.circular(50),
          border: Border.all(color: const Color(0xFF3A4860), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Paleta.tinta.withValues(alpha: .34),
              blurRadius: 60,
              offset: const Offset(0, 26),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: child,
        ),
      );
}
