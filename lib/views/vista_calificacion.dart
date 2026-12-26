import 'package:material_ui/material_ui.dart';

import '../models/contenido.dart';

class VistaCalificacion extends StatefulWidget {
  const VistaCalificacion({super.key});

  @override
  State<VistaCalificacion> createState() => _EstadoVistaCalificacion();
}

class _EstadoVistaCalificacion extends State<VistaCalificacion> {
  int _estrellas = 0;

  @override
  Widget build(BuildContext context) {
    final contenido = ModalRoute.of(context)!.settings.arguments as Contenido;
    return Scaffold(
      appBar: AppBar(title: Text('Calificar «${contenido.titulo}»')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Toca las estrellas'),
            const SizedBox(height: 12),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var indice = 1; indice <= 5; indice++)
                  IconButton(
                    onPressed: () => setState(() => _estrellas = indice),
                    iconSize: 42,
                    color: Colors.amber,
                    icon: Icon(
                      indice <= _estrellas ? Icons.star : Icons.star_border,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _estrellas == 0
                  ? null
                  : () => Navigator.pop(context, _estrellas * 2.0),
              child: Text(
                _estrellas == 0 ? 'Elige una nota' : 'Enviar $_estrellas ★',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
