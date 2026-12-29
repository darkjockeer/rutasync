import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rutasync/app.dart';
import 'package:rutasync/datos/almacenes.dart';

void main() {
  Future<void> abrir(WidgetTester tester, Size tamano) async {
    tester.view.physicalSize = tamano;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
        RutaSyncApp(almacen: AlmacenMemoria(), demora: Duration.zero));
    await tester.pumpAndSettle();
  }

  testWidgets('entrega sin internet y sincroniza al volver', (tester) async {
    await abrir(tester, const Size(1440, 900));
    expect(find.text('0 de 8 paradas cerradas'), findsOneWidget);

    await tester.tap(find.byKey(const Key('boton-red')));
    await tester.pumpAndSettle();
    expect(find.text('Sin señal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('registrar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('escanear')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tomar-foto')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('firma')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('campo-recibe')), 'Ana Rojas');
    await tester.drag(find.byKey(const Key('firma')), const Offset(60, 20));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('confirmar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmar')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cola')), findsOneWidget);
    expect(find.text('0 de 8 paradas cerradas'), findsOneWidget);

    await tester.tap(find.byKey(const Key('boton-red')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('cola')), findsNothing);
    expect(find.text('1 de 8 paradas cerradas'), findsOneWidget);
    expect(find.bySemanticsLabel('Foto del comprobante'), findsOneWidget);
  });

  testWidgets('al tocar una parada del mapa se abre su ficha', (tester) async {
    await abrir(tester, const Size(1920, 940));
    await tester.tap(find.byKey(const Key('punto-RS-1047')));
    await tester.pumpAndSettle();
    expect(find.text('6 bultos, pedido RS-1047'), findsOneWidget);

    await tester.tap(find.byKey(const Key('punto-RS-1043')));
    await tester.pumpAndSettle();
    expect(find.text('6 bultos, pedido RS-1047'), findsNothing);
    expect(find.text('1 bulto, pedido RS-1043'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cerrar-ficha')));
    await tester.pumpAndSettle();
    expect(find.text('1 bulto, pedido RS-1043'), findsNothing);
  });

  testWidgets('en una pantalla grande se ve todo sin desplazarse',
      (tester) async {
    await abrir(tester, const Size(1920, 940));
    final ultima = find.byKey(const Key('cancelar-RS-1048'));
    expect(tester.getBottomLeft(ultima).dy, lessThan(940));
  });

  testWidgets('en un teléfono usa pestañas y no se desborda', (tester) async {
    await abrir(tester, const Size(360, 740));
    expect(find.text('Registrar entrega'), findsOneWidget);

    await tester.tap(find.text('Supervisor'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 8 paradas cerradas'), findsOneWidget);

    await tester.tap(find.byKey(const Key('punto-RS-1045')));
    await tester.pumpAndSettle();
    expect(find.text('4 bultos, pedido RS-1045'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
