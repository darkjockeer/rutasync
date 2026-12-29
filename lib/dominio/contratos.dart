import 'entrega.dart';
import 'operacion.dart';
import 'ruta.dart';

/// Estado de la conexión del teléfono.
abstract interface class Red {
  bool get enLinea;
  Stream<bool> get cambios;
}

/// Servidor de entregas.
abstract interface class ApiEntregas {
  Future<List<Entrega>> obtenerRuta();

  /// Aplica un cambio del repartidor y devuelve cómo quedó la entrega.
  Future<Entrega> registrar(Operacion operacion);

  /// Acción del supervisor, que siempre tiene conexión.
  Future<void> cancelar(String entregaId);

  Stream<List<Entrega>> get cambios;
}

/// Texto guardado en el dispositivo. Sobrevive a cerrar la app.
abstract interface class Almacen {
  String? leer(String clave);
  Future<void> guardar(String clave, String valor);
  Future<void> borrar(String clave);
}

/// Única puerta de la pantalla del repartidor hacia los datos.
abstract interface class EntregasRepositorio {
  Ruta get actual;
  Stream<Ruta> observar();
  Future<void> cargar();
  Future<void> confirmar(String id,
      {required String recibe, String? foto, Firma firma});
  Future<void> marcarFallida(String id, {required String motivo, String? foto});
  Future<void> sincronizar();
  Future<void> cerrar();
}

class SinConexion implements Exception {
  const SinConexion();
}

class ErrorServidor implements Exception {
  const ErrorServidor();
}
