import 'package:material_ui/material_ui.dart';

import '../models/contenido.dart';

class VistaFormularioPelicula extends StatefulWidget {
  const VistaFormularioPelicula({super.key});

  @override
  State<VistaFormularioPelicula> createState() =>
      _EstadoVistaFormularioPelicula();
}

class _EstadoVistaFormularioPelicula extends State<VistaFormularioPelicula> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorTitulo = TextEditingController();
  final _controladorAnio = TextEditingController();
  final _controladorMinutos = TextEditingController(text: '90');
  final _controladorImagen = TextEditingController();
  final _controladorSinopsis = TextEditingController();
  final _controladorVideo = TextEditingController();
  static const _generos = [
    'Acción',
    'Aventura',
    'Ciencia ficción',
    'Drama',
    'Suspenso',
  ];
  String? _genero;
  double _calificacion = 7;

  @override
  void dispose() {
    _controladorTitulo.dispose();
    _controladorAnio.dispose();
    _controladorMinutos.dispose();
    _controladorImagen.dispose();
    _controladorSinopsis.dispose();
    _controladorVideo.dispose();
    super.dispose();
  }

  void _guardar() {
    if (!_claveFormulario.currentState!.validate()) return;
    final pelicula = Pelicula(
      titulo: _controladorTitulo.text.trim(),
      genero: _genero!,
      anio: int.parse(_controladorAnio.text),
      minutos: int.parse(_controladorMinutos.text),
      calificacion: _calificacion,
      urlPortada: _controladorImagen.text.trim(),
      sinopsis: _controladorSinopsis.text.trim(),
      video: _controladorVideo.text.trim(),
    );
    Navigator.pop(context, pelicula);
  }

  @override
  Widget build(BuildContext context) {
    final anioMaximo = DateTime.now().year + 1;
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar película')),
      body: Form(
        key: _claveFormulario,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _controladorTitulo,
              decoration: const InputDecoration(
                labelText: 'Título',
                prefixIcon: Icon(Icons.movie_outlined),
              ),
              validator: (value) => value == null || value.trim().length < 2
                  ? 'Ingresa un título de al menos 2 caracteres'
                  : null,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _genero,
              decoration: const InputDecoration(
                labelText: 'Género',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final genero in _generos)
                  DropdownMenuItem(value: genero, child: Text(genero)),
              ],
              onChanged: (valor) => setState(() => _genero = valor),
              validator: (value) =>
                  value == null ? 'Selecciona un género' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorAnio,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Año de estreno'),
              validator: (value) {
                final anio = int.tryParse(value ?? '');
                if (anio == null || anio < 1900 || anio > anioMaximo) {
                  return 'El año debe estar entre 1900 y $anioMaximo';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorMinutos,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Duración en minutos',
              ),
              validator: (value) {
                final minutos = int.tryParse(value ?? '');
                return minutos == null || minutos <= 0
                    ? 'Ingresa una duración válida'
                    : null;
              },
            ),
            const SizedBox(height: 16),
            Text('Calificación: ${_calificacion.toStringAsFixed(1)}'),
            Slider(
              value: _calificacion,
              min: 0,
              max: 10,
              divisions: 20,
              onChanged: (valor) => setState(() => _calificacion = valor),
            ),
            TextFormField(
              controller: _controladorImagen,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL de portada (opcional)',
                prefixIcon: Icon(Icons.image_outlined),
              ),
              validator: (value) {
                final url = value?.trim() ?? '';
                if (url.isNotEmpty && !url.startsWith('http')) {
                  return 'La URL debe comenzar con http';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorVideo,
              decoration: const InputDecoration(
                labelText: 'Video (opcional)',
                hintText: 'videos/mi-pelicula.mp4',
                helperText: 'Ruta en Firebase Storage o URL https',
                prefixIcon: Icon(Icons.video_file_outlined),
              ),
              validator: (value) {
                final video = value?.trim() ?? '';
                if (video.isNotEmpty &&
                    !video.startsWith('videos/') &&
                    !video.startsWith('https://')) {
                  return 'Debe comenzar con videos/ o https://';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controladorSinopsis,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Sinopsis (opcional)',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _guardar,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Guardar película'),
            ),
          ],
        ),
      ),
    );
  }
}
