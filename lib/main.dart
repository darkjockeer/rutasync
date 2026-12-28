import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'datos/almacenes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(RutaSyncApp(almacen: await AlmacenPreferencias.abrir()));
}
