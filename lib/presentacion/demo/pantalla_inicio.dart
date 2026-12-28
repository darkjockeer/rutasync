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
      backgroundColor: Paleta.asfalto,
      body: SafeArea(
        child: Column(children: [
          ancha ? _barraAncha() : _barraAngosta(),
          _Paso(texto: widget.paso, alCerrar: widget.alCerrarPaso),
          Expanded(child: ancha ? _ladoALado() : _pestanas()),
        ]),
      ),
      bottomNavigationBar: ancha
          ? null
          : NavigationBar(
              backgroundColor: Paleta.papel,
              indicatorColor: Paleta.amarillo,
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

  Widget _ladoALado() => const Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 12, 24),
            child: _MarcoTelefono(child: RepartidorVista()),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 4, 24, 0),
              child: SupervisorVista(),
            ),
          ),
        ],
      );

  Widget _pestanas() => IndexedStack(index: _pestana, children: const [
        RepartidorVista(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: SupervisorVista(),
        ),
      ]);

  Widget _barraAncha() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
        child: Row(children: [
          const _Marca(),
          const SizedBox(width: 20),
          const Expanded(
            child: Text(
              'Entregas en terreno que siguen funcionando sin internet',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Paleta.grava, fontSize: 15),
            ),
          ),
          TextButton(
            onPressed: () => launchUrl(_codigo),
            style: TextButton.styleFrom(foregroundColor: Paleta.papel),
            child: const Text('Ver código'),
          ),
          TextButton(
            onPressed: widget.alReiniciar,
            style: TextButton.styleFrom(foregroundColor: Paleta.papel),
            child: const Text('Reiniciar'),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            key: const Key('boton-demo'),
            onPressed: widget.alCorrerDemo,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Ver demo guiada'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Paleta.amarillo,
              side: const BorderSide(color: Paleta.amarillo),
            ),
          ),
          const SizedBox(width: 12),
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
            iconColor: Paleta.papel,
            tooltip: 'Más opciones',
            onSelected: (accion) => accion(),
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: widget.alCorrerDemo,
                  child: const Text('Ver demo guiada')),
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
      label: Text(enLinea ? 'Cortar internet' : 'Reconectar'),
      style: FilledButton.styleFrom(
        backgroundColor: enLinea ? Paleta.amarillo : Paleta.verdeClaro,
        foregroundColor: Paleta.tinta,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 14),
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
          Transform.rotate(
            angle: .785398,
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Paleta.amarillo,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Transform.rotate(
                angle: -.785398,
                child: const Icon(Icons.sync, size: 15, color: Paleta.tinta),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text('RutaSync', style: senal(24, color: Paleta.papel)),
        ],
      );
}

class _Paso extends StatelessWidget {
  const _Paso({required this.texto, required this.alCerrar});

  final String? texto;
  final VoidCallback alCerrar;

  @override
  Widget build(BuildContext context) => AnimatedSize(
        duration: const Duration(milliseconds: 220),
        alignment: Alignment.topCenter,
        child: texto == null
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                color: Paleta.amarillo,
                padding: const EdgeInsets.fromLTRB(24, 6, 12, 6),
                child: Row(children: [
                  Expanded(
                    child: Text(texto!,
                        style: senal(18, color: Paleta.tinta, alto: 1.25)),
                  ),
                  IconButton(
                    onPressed: alCerrar,
                    tooltip: 'Ocultar explicación',
                    icon: const Icon(Icons.close, color: Paleta.tinta),
                  ),
                ]),
              ),
      );
}

class _MarcoTelefono extends StatelessWidget {
  const _MarcoTelefono({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          width: 384,
          constraints: const BoxConstraints(maxHeight: 820),
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.circular(38),
            border: Border.all(color: Paleta.berma, width: 2),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(29),
            child: child,
          ),
        ),
      );
}
