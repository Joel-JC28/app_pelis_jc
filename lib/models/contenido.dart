/// Convierte un título en una clave válida para Firebase, que no admite
/// `.`, `#`, `$`, `[`, `]` ni `/`.
String crearId(String titulo) {
  const acentos = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };
  final id = titulo
      .trim()
      .toLowerCase()
      .replaceAllMapped(RegExp('[áéíóúüñ]'), (letra) => acentos[letra[0]]!)
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return id.isEmpty ? 'pelicula-${titulo.codeUnits.join('-')}' : id;
}

abstract class Contenido {
  Contenido({
    String? id,
    required this.titulo,
    required this.genero,
    required this.anio,
    required this.urlPortada,
    required double calificacion,
    this.sinopsis = '',
    this.video = '',
  }) : id = id ?? crearId(titulo),
       _calificacion = calificacion.clamp(0, 10).toDouble();

  final String id;
  final String titulo;
  final String genero;
  final int anio;
  final String urlPortada;
  final String sinopsis;

  /// Ruta en Firebase Storage (`videos/peli.mp4`) o URL `https://`.
  final String video;
  double _calificacion;

  double get calificacion => _calificacion;

  set calificacion(double valor) {
    if (valor >= 0 && valor <= 10) _calificacion = valor;
  }

  String get tipo;
  String detalles();
  Map<String, Object?> aMapa();
}

class Pelicula extends Contenido {
  Pelicula({
    super.id,
    required super.titulo,
    required super.genero,
    required super.anio,
    required super.urlPortada,
    required super.calificacion,
    required this.minutos,
    super.sinopsis,
    super.video,
  });

  factory Pelicula.desdeMapa(String id, Map<Object?, Object?> mapa) {
    String texto(String campo) => mapa[campo]?.toString() ?? '';
    num numero(String campo) => switch (mapa[campo]) {
      final num valor => valor,
      final valor => num.tryParse('$valor') ?? 0,
    };
    return Pelicula(
      id: id,
      titulo: texto('titulo'),
      genero: texto('genero'),
      anio: numero('anio').toInt(),
      minutos: numero('minutos').toInt(),
      calificacion: numero('calificacion').toDouble(),
      urlPortada: texto('urlPortada'),
      sinopsis: texto('sinopsis'),
      video: texto('video'),
    );
  }

  final int minutos;

  @override
  String get tipo => 'Película';

  @override
  String detalles() => '$genero · $anio · $minutos min';

  @override
  Map<String, Object?> aMapa() => {
    'titulo': titulo,
    'genero': genero,
    'anio': anio,
    'minutos': minutos,
    'calificacion': calificacion,
    'urlPortada': urlPortada,
    'sinopsis': sinopsis,
    'video': video,
  };
}

class ResultadoDetalle {
  const ResultadoDetalle({this.calificacion, this.calidad});

  final double? calificacion;
  final String? calidad;
}

class ArgumentosDetalle {
  const ArgumentosDetalle({
    required this.contenido,
    required this.alIniciarReproduccion,
  });

  final Contenido contenido;
  final void Function() alIniciarReproduccion;
}

class ArgumentosReproduccion {
  const ArgumentosReproduccion({
    required this.contenido,
    required this.alIniciarReproduccion,
  });

  final Contenido contenido;
  final void Function() alIniciarReproduccion;
}
