import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rutasync/datos/almacenes.dart';
import 'package:rutasync/dependencias.dart';
import 'package:rutasync/dominio/entrega.dart';
import 'package:rutasync/dominio/ruta.dart';
import 'package:rutasync/presentacion/repartidor/ruta_bloc.dart';

void main() {
  late Dependencias deps;

  setUp(() => deps =
      Dependencias.crear(almacen: AlmacenMemoria(), demora: Duration.zero));
  tearDown(() => deps.cerrar());

  blocTest<RutaBloc, Ruta>(
    'carga las paradas al iniciar',
    build: () => RutaBloc(deps.repositorio),
    act: (bloc) => bloc.add(const RutaIniciada()),
    wait: const Duration(milliseconds: 60),
    verify: (bloc) {
      expect(bloc.state.entregas, hasLength(8));
      expect(bloc.state.siguiente?.orden, 1);
    },
  );

  blocTest<RutaBloc, Ruta>(
    'sin señal, la entrega se ve hecha y queda en la cola',
    build: () => RutaBloc(deps.repositorio),
    act: (bloc) async {
      bloc.add(const RutaIniciada());
      await Future<void>.delayed(const Duration(milliseconds: 60));
      deps.red.cambiar(enLinea: false);
      bloc.add(const EntregaConfirmada('RS-1041', recibe: 'Ana', firma: []));
    },
    wait: const Duration(milliseconds: 60),
    verify: (bloc) {
      expect(bloc.state.buscar('RS-1041')!.estado, EstadoEntrega.entregada);
      expect(bloc.state.porEnviar('RS-1041'), isTrue);
      expect(bloc.state.siguiente?.orden, 2);
    },
  );
}
