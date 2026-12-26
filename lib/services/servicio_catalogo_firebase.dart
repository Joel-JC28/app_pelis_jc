import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/contenido.dart';
import 'servicio_catalogo.dart';

/// Nodos de la Realtime Database:
/// - `usuarios/{uid}`: nombre y correo.
/// - `peliculas/{id}`: ficha y ruta del video en Storage.
/// - `listas/{uid}/favoritos/{id}`: lista de reproducción «Mi lista».
/// - `calificaciones/{uid}/{id}`: nota que puso cada usuario.
/// - `reproducciones/{id}`: contador compartido.
class ServicioCatalogoFirebase extends ServicioCatalogo {
  final _raiz = FirebaseDatabase.instance.ref();

  String get _uid {
    final usuario = FirebaseAuth.instance.currentUser;
    if (usuario == null) throw Exception('Inicia sesión para continuar.');
    return usuario.uid;
  }

  @override
  Future<List<Contenido>> obtenerCatalogo() async {
    if (simularError) {
      throw Exception('No se pudo cargar el catálogo. Inténtalo de nuevo.');
    }
    final datos = await _raiz.child('peliculas').get();
    return [
      for (final nodo in datos.children)
        if (nodo.value case final Map<Object?, Object?> mapa)
          Pelicula.desdeMapa(nodo.key!, mapa),
    ];
  }

  @override
  Future<DatosUsuario?> obtenerDatosUsuario() async {
    final [favoritos, calificaciones, reproducciones] = await Future.wait([
      _raiz.child('listas/$_uid/favoritos').get(),
      _raiz.child('calificaciones/$_uid').get(),
      _raiz.child('reproducciones').get(),
    ]);
    return DatosUsuario(
      favoritos: {for (final nodo in favoritos.children) nodo.key!},
      calificaciones: {
        for (final nodo in calificaciones.children)
          if (nodo.value case final num valor) nodo.key!: valor.toDouble(),
      },
      reproducciones: {
        for (final nodo in reproducciones.children)
          if (nodo.value case final num valor) nodo.key!: valor.toInt(),
      },
    );
  }

  @override
  Future<String> obtenerSinopsis(Contenido contenido) async =>
      contenido.sinopsis.isNotEmpty
      ? contenido.sinopsis
      : 'Aún no hay una sinopsis disponible para «${contenido.titulo}».';

  @override
  Future<void> guardarPelicula(Contenido contenido) => _raiz
      .child('peliculas/${contenido.id}')
      .set({...contenido.aMapa(), 'creadoPor': _uid});

  @override
  Future<void> eliminarPelicula(Contenido contenido) =>
      _raiz.child('peliculas/${contenido.id}').remove();

  @override
  Future<void> guardarFavorito(Contenido contenido, bool favorito) => _raiz
      .child('listas/$_uid/favoritos/${contenido.id}')
      .set(favorito ? true : null);

  @override
  Future<void> guardarCalificacion(Contenido contenido, double valor) =>
      _raiz.child('calificaciones/$_uid/${contenido.id}').set(valor);

  @override
  Future<void> sumarReproduccion(Contenido contenido) => _raiz
      .child('reproducciones/${contenido.id}')
      .set(ServerValue.increment(1));
}
