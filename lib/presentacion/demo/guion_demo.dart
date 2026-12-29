import '../../datos/fotos_ejemplo.dart';
import '../../dependencias.dart';
import '../../dominio/entrega.dart';

/// Recorrido automático: corta la señal, registra entregas, provoca un
/// conflicto y reconecta. Cada texto es lo que se le explica a quien mira.
Stream<String> correrGuion(
  Dependencias deps, {
  Duration pausa = const Duration(milliseconds: 3200),
}) async* {
  Future<void> esperar([double veces = 1]) =>
      Future<void>.delayed(pausa * veces);

  yield 'Todo en línea: el teléfono y el panel ven lo mismo.';
  await esperar();

  yield 'Cortamos internet. El repartidor entró a un sector sin señal.';
  deps.red.cambiar(enLinea: false);
  await esperar();

  final paradas =
      deps.api.ruta.where((e) => e.pendiente).take(3).toList(growable: false);
  if (paradas.length < 3) return;

  yield 'Sigue trabajando. Las entregas quedan guardadas en su teléfono.';
  await deps.repositorio.confirmar(paradas[0].id,
      recibe: 'Marcela Soto',
      foto: fotoDelPaquete(paradas[0].orden),
      firma: firmaDeEjemplo);
  await esperar(.6);
  await deps.repositorio.marcarFallida(paradas[1].id,
      motivo: 'No había nadie', foto: fotoDelLugar);
  await esperar();

  yield 'El panel no sabe nada. El supervisor cancela la parada '
      '${paradas[2].orden}…';
  await deps.api.cancelar(paradas[2].id);
  await esperar();

  yield '…que el repartidor acaba de entregar. Hay un conflicto.';
  await deps.repositorio.confirmar(paradas[2].id,
      recibe: 'Laura Pizarro',
      foto: fotoDelPaquete(paradas[2].orden),
      firma: firmaDeEjemplo);
  await esperar(1.2);

  yield 'Vuelve la señal. La cola se envía sola y en orden.';
  deps.red.cambiar(enLinea: true);
  await esperar(1.4);

  yield 'Nada se perdió. El conflicto quedó marcado para revisión, '
      'con la foto y la firma como respaldo.';
}

const Firma firmaDeEjemplo = [
  [
    .08,
    .62,
    .14,
    .30,
    .19,
    .24,
    .22,
    .40,
    .20,
    .70,
    .26,
    .52,
    .33,
    .44,
    .37,
    .60,
    .42,
    .50,
    .47,
    .42,
    .50,
    .62,
    .57,
    .46,
    .63,
    .40,
    .66,
    .60,
    .74,
    .44,
    .90,
    .38
  ],
  [.12, .80, .40, .76, .78, .78],
];
