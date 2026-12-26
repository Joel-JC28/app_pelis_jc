import 'package:material_ui/material_ui.dart';

import '../models/contenido.dart';

class TarjetaPelicula extends StatelessWidget {
  const TarjetaPelicula({
    super.key,
    required this.contenido,
    required this.reproducciones,
    required this.calidad,
    required this.favorito,
    required this.alReproducir,
    required this.alAlternarFavorito,
    required this.alTocar,
    required this.alDobleToque,
    required this.alMantenerPresionado,
  });

  final Contenido contenido;
  final int reproducciones;
  final String calidad;
  final bool favorito;
  final VoidCallback alReproducir;
  final VoidCallback alAlternarFavorito;
  final VoidCallback alTocar;
  final VoidCallback alDobleToque;
  final VoidCallback alMantenerPresionado;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final imagenAlternativa = Container(
      width: 92,
      height: 132,
      color: colores.surfaceContainerHighest,
      child: const Icon(Icons.movie_outlined, size: 40),
    );

    return GestureDetector(
      onTap: alTocar,
      onDoubleTap: alDobleToque,
      onLongPress: alMantenerPresionado,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: contenido.urlPortada.isEmpty
                    ? imagenAlternativa
                    : Image.network(
                        contenido.urlPortada,
                        width: 92,
                        height: 132,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => imagenAlternativa,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contenido.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      contenido.detalles(),
                      style: TextStyle(color: colores.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 17),
                        const SizedBox(width: 4),
                        Text(contenido.calificacion.toStringAsFixed(1)),
                      ],
                    ),
                    Text(
                      '$reproducciones reproducciones · $calidad',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Row(
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: alReproducir,
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Ver'),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: favorito
                              ? 'Quitar de favoritos'
                              : 'Agregar a favoritos',
                          onPressed: alAlternarFavorito,
                          icon: Icon(
                            favorito ? Icons.favorite : Icons.favorite_border,
                            color: favorito ? Colors.red : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
