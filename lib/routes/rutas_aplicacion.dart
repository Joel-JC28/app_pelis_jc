import 'package:material_ui/material_ui.dart';

import '../views/vista_acceso.dart';
import '../views/vista_catalogo.dart';
import '../views/vista_detalle.dart';
import '../views/vista_formulario_pelicula.dart';
import '../views/vista_reproductor.dart';
import '../views/vista_calificacion.dart';
import '../views/vista_bienvenida.dart';

class RutasAplicacion {
  static const bienvenida = '/';
  static const acceso = '/acceso';
  static const catalogo = '/catalogo';
  static const detalle = '/detalle';
  static const reproductor = '/reproductor';
  static const calificacion = '/calificar';
  static const formulario = '/formulario';

  static final Map<String, WidgetBuilder> mapa = {
    bienvenida: (_) => const VistaBienvenida(),
    acceso: (_) => const VistaAcceso(),
    catalogo: (_) => const VistaCatalogo(),
    detalle: (_) => const VistaDetalle(),
    reproductor: (_) => const VistaReproductor(),
    calificacion: (_) => const VistaCalificacion(),
    formulario: (_) => const VistaFormularioPelicula(),
  };

  static Route<dynamic> desconocida(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Página no encontrada')),
        body: Center(child: Text('No existe la ruta ${settings.name ?? ''}')),
      ),
    );
  }
}
