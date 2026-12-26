import '../models/contenido.dart';

List<Contenido> crearCatalogoInicial() => [
  Pelicula(
    titulo: 'Más allá del horizonte',
    genero: 'Ciencia ficción',
    anio: 2025,
    calificacion: 8.7,
    minutos: 128,
    urlPortada:
        'https://images.unsplash.com/photo-1446776811953-b23d57bd21aa?w=900',
  ),
  Pelicula(
    titulo: 'La última ciudad',
    genero: 'Suspenso',
    anio: 2024,
    calificacion: 8.2,
    minutos: 112,
    urlPortada:
        'https://images.unsplash.com/photo-1519608487953-e999c86e7455?w=900',
  ),
  Pelicula(
    titulo: 'Donde termina el mar',
    genero: 'Drama',
    anio: 2026,
    calificacion: 7.9,
    minutos: 106,
    urlPortada:
        'https://images.unsplash.com/photo-1518837695005-2083093ee35b?w=900',
  ),
  Pelicula(
    titulo: 'El bosque invisible',
    genero: 'Aventura',
    anio: 2025,
    calificacion: 8.4,
    minutos: 118,
    urlPortada:
        'https://images.unsplash.com/photo-1448375240586-882707db888b?w=900',
  ),
  Pelicula(
    titulo: 'El último vuelo',
    genero: 'Acción',
    anio: 2023,
    calificacion: 7.8,
    minutos: 121,
    urlPortada:
        'https://images.unsplash.com/photo-1474302770737-173ee21bab63?w=900',
  ),
];

const Map<String, int> reproduccionesIniciales = {
  'Más allá del horizonte': 1200,
  'La última ciudad': 950,
  'Donde termina el mar': 780,
  'El bosque invisible': 640,
  'El último vuelo': 1500,
};

const Map<String, String> sinopsisPeliculas = {
  'Más allá del horizonte':
      'Una astronauta recibe una señal imposible desde un planeta lejano y '
      'emprende un viaje que pondrá a prueba todo lo que sabe sobre el universo.',
  'La última ciudad':
      'En una metrópolis cubierta por la niebla, una detective sigue las pistas '
      'de un misterio que nadie más se atreve a resolver.',
  'Donde termina el mar':
      'Dos hermanos regresan a la costa de su infancia y descubren que algunos '
      'secretos solo salen a flote con la marea.',
  'El bosque invisible':
      'Una familia encuentra un sendero que no aparece en ningún mapa y cambia '
      'para siempre su manera de ver la naturaleza.',
  'El último vuelo':
      'Un piloto retirado acepta una misión de rescate y se enfrenta a la '
      'tormenta más peligrosa de su carrera.',
};
