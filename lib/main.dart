import 'package:material_ui/material_ui.dart';

import 'aplicacion.dart';
import 'routes/rutas_aplicacion.dart';
import 'services/inicio_firebase.dart';
import 'services/servicio_autenticacion.dart';

export 'aplicacion.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('[PelisJc] Iniciando aplicación.');
  await iniciarFirebase();
  runApp(
    AplicacionCine(
      rutaInicial: servicioAutenticacion.haySesion
          ? RutasAplicacion.catalogo
          : RutasAplicacion.bienvenida,
    ),
  );
}
