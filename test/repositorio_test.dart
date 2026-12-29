import 'package:flutter_test/flutter_test.dart';
import 'package:rutasync/datos/almacenes.dart';
import 'package:rutasync/datos/entregas_repositorio_local.dart';
import 'package:rutasync/datos/semilla.dart';
import 'package:rutasync/dependencias.dart';
import 'package:rutasync/dominio/entrega.dart';
import 'package:rutasync/dominio/operacion.dart';

void main() {
  final ahora = DateTime(2027, 1, 4, 10);
  late AlmacenMemoria almacen;
  late Dependencias deps;

  Dependencias crear() => Dependencias.crear(
      almacen: almacen, ahora: () => ahora, demora: Duration.zero);

  Future<void> esperarEnvio() async {
    for (var i = 0; i < 200; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final ruta = deps.repositorio.actual;
      if (ruta.cola.isEmpty && !ruta.sincronizando) return;
    }
    fail('La cola no se vació');
  }

  setUp(() async {
    almacen = AlmacenMemoria();
    deps = crear();
    await deps.repositorio.cargar();
  });

  tearDown(() => deps.cerrar());

  group('Sin internet', () {
    setUp(() => deps.red.cambiar(enLinea: false));

    test('guarda en el teléfono y no avisa al servidor', () async {
      await deps.repositorio.confirmar('RS-1041', recibe: 'Ana');

      expect(deps.repositorio.actual.buscar('RS-1041')!.estado,
          EstadoEntrega.entregada);
      expect(deps.repositorio.actual.cola, hasLength(1));
      expect(deps.api.ruta.first.estado, EstadoEntrega.pendiente);
    });

    test('la cola sobrevive a cerrar la app', () async {
      await deps.repositorio
          .confirmar('RS-1041', recibe: 'Ana', foto: 'paquete.webp');
      await deps.cerrar();

      deps = crear();
      await deps.repositorio.cargar();
      await esperarEnvio();

      expect(deps.api.ruta.first.recibe, 'Ana');
      expect(deps.api.ruta.first.foto, 'paquete.webp');
    });

    test('al reconectar envía todo', () async {
      await deps.repositorio.confirmar('RS-1041', recibe: 'Ana');
      await deps.repositorio
          .marcarFallida('RS-1042', motivo: 'Nadie', foto: 'lugar.webp');

      deps.red.cambiar(enLinea: true);
      await esperarEnvio();

      expect(deps.api.ruta[0].estado, EstadoEntrega.entregada);
      expect(deps.api.ruta[1].estado, EstadoEntrega.fallida);
      expect(deps.api.ruta[1].foto, 'lugar.webp');
      expect(deps.api.ruta.where((e) => e.enRevision), isEmpty);
    });

    test(
        'si el supervisor canceló lo ya entregado, gana el terreno y '
        'queda en revisión', () async {
      await deps.repositorio.confirmar('RS-1041', recibe: 'Ana');
      await deps.api.cancelar('RS-1041');

      deps.red.cambiar(enLinea: true);
      await esperarEnvio();

      final entrega = deps.repositorio.actual.buscar('RS-1041')!;
      expect(entrega.estado, EstadoEntrega.entregada);
      expect(entrega.enRevision, isTrue);
    });
  });

  test('reintenta si el servidor falla', () async {
    deps.api.fallasPendientes = 2;
    await deps.repositorio.confirmar('RS-1041', recibe: 'Ana');
    for (var i = 0; i < 400 && deps.repositorio.actual.cola.isNotEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(deps.api.ruta.first.estado, EstadoEntrega.entregada);
  });

  test('una operación repetida no se aplica dos veces', () async {
    final op = Operacion(
      id: 'op-1',
      entregaId: 'RS-1041',
      estado: EstadoEntrega.entregada,
      creadaEn: ahora,
      versionBase: 1,
      recibe: 'Ana',
    );
    final primera = await deps.api.registrar(op);
    final segunda = await deps.api.registrar(op);
    expect(segunda.version, primera.version);
  });

  test('una entrega cerrada no se puede registrar de nuevo', () async {
    await deps.repositorio.confirmar('RS-1041', recibe: 'Ana');
    await deps.repositorio.marcarFallida('RS-1041', motivo: 'Nadie');
    expect(deps.repositorio.actual.buscar('RS-1041')!.estado,
        EstadoEntrega.entregada);
  });

  test('mezclar conserva los cambios sin enviar', () {
    final servidor = rutaDeEjemplo(ahora);
    final local = [
      servidor.first.copyWith(estado: EstadoEntrega.entregada),
      ...servidor.skip(1),
    ];
    final cola = [
      Operacion(
        id: 'op-1',
        entregaId: servidor.first.id,
        estado: EstadoEntrega.entregada,
        creadaEn: ahora,
        versionBase: 1,
      ),
    ];
    expect(mezclar(servidor: servidor, local: local, cola: cola).first.estado,
        EstadoEntrega.entregada);
    expect(mezclar(servidor: servidor, local: local, cola: []).first.estado,
        EstadoEntrega.pendiente);
  });
}
