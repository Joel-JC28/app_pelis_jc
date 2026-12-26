import 'package:material_ui/material_ui.dart';

import 'routes/rutas_aplicacion.dart';
import 'theme/tema_aplicacion.dart';

class AplicacionCine extends StatelessWidget {
  const AplicacionCine({
    super.key,
    this.rutaInicial = RutasAplicacion.bienvenida,
  });

  final String rutaInicial;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: modoTemaAplicacion,
      builder: (context, modo, _) => MaterialApp(
        title: 'PelisJc',
        debugShowCheckedModeBanner: false,
        theme: TemaAplicacion.claro,
        darkTheme: TemaAplicacion.oscuro,
        themeMode: modo,
        initialRoute: rutaInicial,
        routes: RutasAplicacion.mapa,
        onUnknownRoute: RutasAplicacion.desconocida,
      ),
    );
  }
}
