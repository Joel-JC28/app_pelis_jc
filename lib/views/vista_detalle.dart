import 'package:material_ui/material_ui.dart';

import '../models/contenido.dart';
import '../routes/rutas_aplicacion.dart';
import '../services/servicio_catalogo.dart';

class VistaDetalle extends StatefulWidget {
  const VistaDetalle({super.key});

  @override
  State<VistaDetalle> createState() => _EstadoVistaDetalle();
}

class _EstadoVistaDetalle extends State<VistaDetalle> {
  ArgumentosDetalle? _argumentos;
  Contenido? _contenido;
  Future<String>? _sinopsis;
  double? _calificacion;
  String? _calidad;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argumentos == null) {
      _argumentos =
          ModalRoute.of(context)!.settings.arguments as ArgumentosDetalle;
      _contenido = _argumentos!.contenido;
      _sinopsis = servicioCatalogo.obtenerSinopsis(_contenido!);
    }
  }

  Future<void> _calificar() async {
    final valor = await Navigator.pushNamed<double>(
      context,
      RutasAplicacion.calificacion,
      arguments: _contenido,
    );
    if (valor != null && mounted) setState(() => _calificacion = valor);
  }

  Future<void> _reproducir() async {
    final calidad = await Navigator.pushNamed<String>(
      context,
      RutasAplicacion.reproductor,
      arguments: ArgumentosReproduccion(
        contenido: _contenido!,
        alIniciarReproduccion: _argumentos!.alIniciarReproduccion,
      ),
    );
    if (calidad != null && mounted) setState(() => _calidad = calidad);
  }

  @override
  Widget build(BuildContext context) {
    final contenido = _contenido!;
    final calificacion = _calificacion ?? contenido.calificacion;
    return Scaffold(
      appBar: AppBar(title: Text(contenido.titulo)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            contenido.titulo,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text('${contenido.tipo} · ${contenido.detalles()}'),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber),
              const SizedBox(width: 6),
              Text(calificacion.toStringAsFixed(1)),
              const SizedBox(width: 12),
              if (_calificacion != null) const Text('(sin guardar)'),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Sinopsis',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: _sinopsis,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError) {
                return Text('No se pudo cargar la sinopsis: ${snapshot.error}');
              }
              return Text(
                snapshot.data ?? '',
                style: const TextStyle(fontSize: 16, height: 1.5),
              );
            },
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _reproducir,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Reproducir película'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _calificar,
            icon: const Icon(Icons.star_outline),
            label: const Text('Calificar'),
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: _calificacion == null && _calidad == null
                ? null
                : () => Navigator.pop(
                    context,
                    ResultadoDetalle(
                      calificacion: _calificacion,
                      calidad: _calidad,
                    ),
                  ),
            icon: const Icon(Icons.check),
            label: const Text('Guardar y volver'),
          ),
        ],
      ),
    );
  }
}
