import 'package:material_ui/material_ui.dart';

import 'tema.dart';

/// Botón para tomar la foto del paquete y, una vez tomada, la foto.
class PanelFoto extends StatelessWidget {
  const PanelFoto({
    super.key,
    required this.foto,
    required this.tomadaEn,
    required this.alTomar,
  });

  final String? foto;
  final DateTime? tomadaEn;
  final VoidCallback alTomar;

  @override
  Widget build(BuildContext context) {
    final ruta = foto;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: ruta == null
          ? OutlinedButton.icon(
              key: const Key('tomar-foto'),
              onPressed: alTomar,
              icon: const Icon(Icons.photo_camera_outlined, size: 20),
              label: const Text('Tomar foto del paquete'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                side: const BorderSide(color: Paleta.borde),
              ),
            )
          : FotoComprobante(foto: ruta, tomadaEn: tomadaEn),
    );
  }
}

class FotoComprobante extends StatelessWidget {
  const FotoComprobante(
      {super.key, required this.foto, this.tomadaEn, this.alto = 172});

  final String foto;
  final DateTime? tomadaEn;
  final double alto;

  @override
  Widget build(BuildContext context) {
    final momento = tomadaEn;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: alto,
        width: double.infinity,
        child: Stack(fit: StackFit.expand, children: [
          Image.asset(foto,
              fit: BoxFit.cover, semanticLabel: 'Foto del comprobante'),
          if (momento != null)
            Positioned(
              left: 10,
              bottom: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Paleta.tinta.withValues(alpha: .82),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Text(
                    'Foto tomada a las ${hora(momento)}',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}
