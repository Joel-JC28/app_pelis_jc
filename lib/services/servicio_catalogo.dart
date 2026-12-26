import '../data/catalogo_inicial.dart';
import '../models/contenido.dart';

/// Datos que se guardan aparte del catálogo.
class DatosUsuario {
  const DatosUsuario({
    required this.favoritos,
    required this.calificaciones,
    required this.reproducciones,
  });

  final Set<String> favoritos;
  final Map<String, double> calificaciones;
  final Map<String, int> reproducciones;
}

/// Versión de demostración: el catálogo vive en memoria y no se guarda nada.
class ServicioCatalogo {
  ServicioCatalogo({this.demora = const Duration(milliseconds: 250)});

  final Duration demora;
  bool simularError = false;

  Future<List<Contenido>> obtenerCatalogo() async {
    await Future<void>.delayed(demora);
    if (simularError) {
      throw Exception('No se pudo cargar el catálogo. Inténtalo de nuevo.');
    }
    return crearCatalogoInicial();
  }

  /// `null` indica que se conserva lo que ya hay en memoria.
  Future<DatosUsuario?> obtenerDatosUsuario() async => null;

  Future<String> obtenerSinopsis(Contenido contenido) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    if (contenido.sinopsis.isNotEmpty) return contenido.sinopsis;
    return sinopsisPeliculas[contenido.titulo] ??
        'Aún no hay una sinopsis disponible para «${contenido.titulo}».';
  }

  Future<void> guardarPelicula(Contenido contenido) async {}
  Future<void> eliminarPelicula(Contenido contenido) async {}
  Future<void> guardarFavorito(Contenido contenido, bool favorito) async {}
  Future<void> guardarCalificacion(Contenido contenido, double valor) async {}
  Future<void> sumarReproduccion(Contenido contenido) async {}
}

ServicioCatalogo servicioCatalogo = ServicioCatalogo();
