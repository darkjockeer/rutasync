import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'dependencias.dart';
import 'dominio/contratos.dart';
import 'presentacion/comun/tema.dart';
import 'presentacion/demo/conexion_cubit.dart';
import 'presentacion/demo/guion_demo.dart';
import 'presentacion/demo/pantalla_inicio.dart';
import 'presentacion/repartidor/ruta_bloc.dart';
import 'presentacion/supervisor/panel_cubit.dart';

class RutaSyncApp extends StatefulWidget {
  const RutaSyncApp({
    super.key,
    required this.almacen,
    this.demora = const Duration(milliseconds: 700),
  });

  final Almacen almacen;
  final Duration demora;

  @override
  State<RutaSyncApp> createState() => _RutaSyncAppState();
}

class _RutaSyncAppState extends State<RutaSyncApp> {
  Dependencias? _deps;
  StreamSubscription<String>? _guion;
  String? _paso;

  @override
  void initState() {
    super.initState();
    unawaited(_abrir());
  }

  @override
  void dispose() {
    unawaited(_guion?.cancel());
    unawaited(_deps?.cerrar());
    super.dispose();
  }

  Dependencias _crear() =>
      Dependencias.crear(almacen: widget.almacen, demora: widget.demora);

  Future<void> _abrir() async {
    await Dependencias.prepararJornada(widget.almacen, DateTime.now());
    if (mounted) setState(() => _deps = _crear());
  }

  Future<void> _reiniciar() async {
    unawaited(_guion?.cancel());
    _guion = null;
    await _deps?.cerrar();
    await Dependencias.reiniciarJornada(widget.almacen, DateTime.now());
    if (!mounted) return;
    setState(() {
      _paso = null;
      _deps = _crear();
    });
  }

  Future<void> _correrDemo() async {
    await _reiniciar();
    final deps = _deps;
    if (deps == null || !mounted) return;
    _guion = correrGuion(deps).listen(
      (paso) => setState(() => _paso = paso),
      onDone: () => _guion = null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final deps = _deps;
    return MaterialApp(
      title: 'RutaSync',
      debugShowCheckedModeBanner: false,
      theme: temaRutaSync(),
      home: deps == null
          ? const Scaffold(backgroundColor: Paleta.asfalto)
          : MultiBlocProvider(
              key: ObjectKey(deps),
              providers: [
                BlocProvider(create: (_) => ConexionCubit(deps.red)),
                BlocProvider(
                    create: (_) =>
                        RutaBloc(deps.repositorio)..add(const RutaIniciada())),
                BlocProvider(create: (_) => PanelCubit(deps.api)),
              ],
              child: PantallaInicio(
                paso: _paso,
                alCorrerDemo: _correrDemo,
                alReiniciar: _reiniciar,
                alCerrarPaso: () => setState(() => _paso = null),
              ),
            ),
    );
  }
}
