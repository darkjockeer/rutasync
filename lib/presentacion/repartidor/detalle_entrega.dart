import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../dominio/entrega.dart';
import '../comun/firma.dart';
import '../comun/tema.dart';
import 'escaner.dart';
import 'ruta_bloc.dart';

const _motivos = [
  'No había nadie',
  'Dirección equivocada',
  'Rechazó el pedido',
  'Zona sin acceso',
];

class DetalleEntrega extends StatefulWidget {
  const DetalleEntrega({
    super.key,
    required this.entrega,
    required this.porEnviar,
    required this.alVolver,
  });

  final Entrega entrega;
  final bool porEnviar;
  final VoidCallback alVolver;

  @override
  State<DetalleEntrega> createState() => _DetalleEntregaState();
}

class _DetalleEntregaState extends State<DetalleEntrega> {
  final _recibe = TextEditingController();
  Firma _firma = const [];
  bool _escaneado = false;
  bool _eligiendoMotivo = false;

  @override
  void initState() {
    super.initState();
    _recibe.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _recibe.dispose();
    super.dispose();
  }

  String? get _falta {
    if (!_escaneado) return 'Falta escanear el paquete';
    if (_recibe.text.trim().isEmpty) return 'Falta el nombre de quien recibe';
    if (_firma.isEmpty) return 'Falta la firma';
    return null;
  }

  void _confirmar() {
    context.read<RutaBloc>().add(EntregaConfirmada(widget.entrega.id,
        recibe: _recibe.text.trim(), firma: _firma));
    widget.alVolver();
  }

  void _fallo(String motivo) {
    context
        .read<RutaBloc>()
        .add(EntregaFallida(widget.entrega.id, motivo: motivo));
    widget.alVolver();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.entrega;
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 20),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: widget.alVolver,
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Volver a la ruta'),
            style:
                TextButton.styleFrom(padding: const EdgeInsets.only(right: 8)),
          ),
        ),
        Text(e.cliente, style: senal(28)),
        const SizedBox(height: 4),
        Text('${e.direccion}, ${e.comuna}',
            style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 2),
        Text(
          '${e.bultos == 1 ? '1 bulto' : '${e.bultos} bultos'}, '
          'pedido ${e.id}',
          style: const TextStyle(color: Paleta.tintaSuave),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _abrirMapa(e),
            icon: const Icon(Icons.map_outlined, size: 20),
            label: const Text('Abrir en Maps'),
          ),
        ),
        const SizedBox(height: 18),
        ...e.pendiente ? _formulario() : _resumen(e),
      ],
    );
  }

  Future<void> _abrirMapa(Entrega e) async {
    final url = Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': '${e.direccion}, ${e.comuna}',
    });
    final abierto = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!abierto && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir Maps')),
      );
    }
  }

  List<Widget> _formulario() => [
        Escaner(
          codigo: widget.entrega.id,
          listo: _escaneado,
          alLeer: () => setState(() => _escaneado = true),
        ),
        const SizedBox(height: 14),
        TextField(
          key: const Key('campo-recibe'),
          controller: _recibe,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: 'Nombre de quien recibe',
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Paleta.papelBorde),
            ),
          ),
        ),
        const SizedBox(height: 14),
        PanelFirma(
          key: const Key('firma'),
          firma: _firma,
          alCambiar: (f) => setState(() => _firma = f),
        ),
        if (_firma.isNotEmpty)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => setState(() => _firma = const []),
              child: const Text('Borrar firma'),
            ),
          )
        else
          const SizedBox(height: 14),
        FilledButton(
          key: const Key('confirmar'),
          onPressed: _falta == null ? _confirmar : null,
          style: FilledButton.styleFrom(
            backgroundColor: Paleta.verde,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Paleta.papelBorde,
            disabledForegroundColor: Paleta.tintaSuave,
          ),
          child: Text(_falta ?? 'Confirmar entrega'),
        ),
        const SizedBox(height: 6),
        if (!_eligiendoMotivo)
          TextButton(
            onPressed: () => setState(() => _eligiendoMotivo = true),
            style: TextButton.styleFrom(foregroundColor: Paleta.rojo),
            child: const Text('No se pudo entregar'),
          )
        else ...[
          const SizedBox(height: 8),
          Text('¿Qué pasó?', style: senal(18)),
          const SizedBox(height: 8),
          for (final motivo in _motivos)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () => _fallo(motivo),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Paleta.tinta,
                  alignment: Alignment.centerLeft,
                ),
                child: Text(motivo),
              ),
            ),
        ],
      ];

  List<Widget> _resumen(Entrega e) => [
        Row(children: [
          Icon(e.estado.icono, color: e.estado.sobrePapel),
          const SizedBox(width: 8),
          Text(e.estado.nombre, style: senal(22, color: e.estado.sobrePapel)),
        ]),
        const SizedBox(height: 8),
        if (e.recibe != null) Text('Recibió ${e.recibe}'),
        if (e.motivo != null) Text(e.motivo!),
        if (e.registradaEn != null)
          Text('Registrada a las ${hora(e.registradaEn!)}',
              style: const TextStyle(color: Paleta.tintaSuave)),
        if (widget.porEnviar)
          const Text('Guardada en tu teléfono, falta enviarla',
              style: TextStyle(fontWeight: FontWeight.w600)),
        if (e.enRevision) ...[
          const SizedBox(height: 10),
          const Text(
            'El supervisor la había cancelado mientras no tenías señal. '
            'Tu registro se conservó y quedó en revisión.',
          ),
        ],
        if (e.firma.isNotEmpty) ...[
          const SizedBox(height: 16),
          SizedBox(height: 132, child: DibujoFirma(firma: e.firma)),
        ],
      ];
}
