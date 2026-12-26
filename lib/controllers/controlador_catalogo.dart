import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/catalogo_inicial.dart';
import '../models/contenido.dart';
import '../services/servicio_catalogo.dart';

enum EstadoCatalogo { cargando, listo, error }

class ControladorCatalogo extends ChangeNotifier {
  ControladorCatalogo({ServicioCatalogo? servicio, this.alFallarGuardado})
    : _servicio = servicio ?? servicioCatalogo;

  final ServicioCatalogo _servicio;

  /// Avisa a la vista cuando un cambio no se pudo guardar en el servidor.
  final void Function(String mensaje)? alFallarGuardado;
  EstadoCatalogo _estado = EstadoCatalogo.cargando;
  String _mensajeError = '';
  List<Contenido> _catalogo = [];
  final Set<String> _favoritos = {};
  final Map<String, int> _reproducciones = {
    for (final MapEntry(:key, :value) in reproduccionesIniciales.entries)
      crearId(key): value,
  };
  final Map<String, String> _calidades = {};
  String? _genero;
  bool _soloFavoritos = false;
  bool _desechado = false;

  EstadoCatalogo get estado => _estado;
  String get mensajeError => _mensajeError;
  String? get genero => _genero;
  bool get soloFavoritos => _soloFavoritos;
  bool get simulandoErrorDeRed => _servicio.simularError;
  int get cantidadFavoritos => _favoritos.length;
  Set<String> get generos =>
      _catalogo.map((contenido) => contenido.genero).toSet();

  List<Contenido> get elementosVisibles {
    return _catalogo
        .where((contenido) {
          final coincideGenero = _genero == null || contenido.genero == _genero;
          final coincideFavorito =
              !_soloFavoritos || _favoritos.contains(contenido.id);
          return coincideGenero && coincideFavorito;
        })
        .toList(growable: false);
  }

  bool esFavorito(Contenido contenido) => _favoritos.contains(contenido.id);
  int reproduccionesDe(Contenido contenido) =>
      _reproducciones[contenido.id] ?? 0;
  String calidadDe(Contenido contenido) => _calidades[contenido.id] ?? 'HD';

  Future<void> cargar() async {
    _estado = EstadoCatalogo.cargando;
    debugPrint('[Catálogo] Iniciando carga.');
    _notificar();
    try {
      final (catalogo, datos) = await (
        _servicio.obtenerCatalogo(),
        _servicio.obtenerDatosUsuario(),
      ).wait.timeout(const Duration(seconds: 15));
      _catalogo = catalogo;
      if (datos != null) _aplicarDatos(datos);
      _estado = EstadoCatalogo.listo;
      _mensajeError = '';
      debugPrint('[Catálogo] Carga completada: ${_catalogo.length} películas.');
    } on TimeoutException {
      _estado = EstadoCatalogo.error;
      _mensajeError = 'El servidor tardó demasiado en responder.';
      debugPrint('[Catálogo] Error: $_mensajeError');
    } catch (error) {
      final causa = error is ParallelWaitError
          ? (error.errors as (AsyncError?, AsyncError?)).$1?.error ??
                (error.errors as (AsyncError?, AsyncError?)).$2?.error
          : error;
      _estado = EstadoCatalogo.error;
      _mensajeError = '$causa'.replaceFirst('Exception: ', '');
      debugPrint('[Catálogo] Error al cargar: $_mensajeError');
    } finally {
      _notificar();
    }
  }

  void _aplicarDatos(DatosUsuario datos) {
    _favoritos
      ..clear()
      ..addAll(datos.favoritos.where((id) => _catalogo.any((c) => c.id == id)));
    _reproducciones
      ..clear()
      ..addAll(datos.reproducciones);
    for (final contenido in _catalogo) {
      final nota = datos.calificaciones[contenido.id];
      if (nota != null) contenido.calificacion = nota;
    }
  }

  /// La interfaz cambia al instante; si el servidor rechaza el cambio se avisa
  /// y se recarga el catálogo para mostrar los datos reales.
  Future<void> _guardar(Future<void> Function() operacion) async {
    try {
      await operacion();
    } catch (error) {
      debugPrint('[Catálogo] No se guardó el cambio: $error');
      if (_desechado) return;
      alFallarGuardado?.call(
        '$error'.contains('permission-denied')
            ? 'No tienes permiso para hacer ese cambio.'
            : 'No se pudo guardar el cambio.',
      );
      await cargar();
    }
  }

  void filtrarPorGenero(String? valor) {
    _genero = valor;
    debugPrint('[Catálogo] Filtro aplicado: ${valor ?? 'Todos los géneros'}.');
    _notificar();
  }

  void mostrarFavoritos(bool valor) {
    _soloFavoritos = valor;
    debugPrint('[Catálogo] Vista de favoritos: $valor.');
    _notificar();
  }

  void alternarFavorito(Contenido contenido) {
    if (!_favoritos.add(contenido.id)) {
      _favoritos.remove(contenido.id);
    }
    debugPrint(
      '[Favoritos] ${contenido.titulo}: '
      '${esFavorito(contenido) ? 'agregada' : 'quitada'} '
      '(${_favoritos.length} en total).',
    );
    _notificar();
    _guardar(() => _servicio.guardarFavorito(contenido, esFavorito(contenido)));
  }

  void registrarReproduccion(Contenido contenido) {
    _reproducciones[contenido.id] = reproduccionesDe(contenido) + 1;
    debugPrint(
      '[Reproducción] ${contenido.titulo}: '
      '${reproduccionesDe(contenido)} reproducciones.',
    );
    _notificar();
    _guardar(() => _servicio.sumarReproduccion(contenido));
  }

  void establecerCalidad(Contenido contenido, String calidad) {
    _calidades[contenido.id] = calidad;
    debugPrint('[Reproductor] Calidad de ${contenido.titulo}: $calidad.');
    _notificar();
  }

  void establecerCalificacion(Contenido contenido, double calificacion) {
    contenido.calificacion = calificacion;
    debugPrint(
      '[Calificación] ${contenido.titulo}: '
      '${contenido.calificacion.toStringAsFixed(1)} de 10.',
    );
    _notificar();
    _guardar(() => _servicio.guardarCalificacion(contenido, calificacion));
  }

  void simularErrorDeRed(bool valor) {
    _servicio.simularError = valor;
    debugPrint('[Catálogo] Simulación de error de red: $valor.');
    _notificar();
  }

  String? agregar(Contenido contenido) {
    final existe = _catalogo.any(
      (elemento) =>
          elemento.id == contenido.id ||
          elemento.titulo.toLowerCase() == contenido.titulo.toLowerCase(),
    );
    if (existe) {
      debugPrint('[Catálogo] No se agregó: el título ya existe.');
      return 'Ya existe «${contenido.titulo}» en el catálogo.';
    }
    _catalogo.add(contenido);
    _reproducciones[contenido.id] = 0;
    debugPrint('[Catálogo] Película agregada: ${contenido.titulo}.');
    _notificar();
    _guardar(() => _servicio.guardarPelicula(contenido));
    return null;
  }

  int eliminar(Contenido contenido) {
    final indice = _catalogo.indexOf(contenido);
    _catalogo.remove(contenido);
    final eraFavorito = _favoritos.remove(contenido.id);
    debugPrint('[Catálogo] Película eliminada: ${contenido.titulo}.');
    _notificar();
    _guardar(() async {
      await _servicio.eliminarPelicula(contenido);
      if (eraFavorito) await _servicio.guardarFavorito(contenido, false);
    });
    return indice;
  }

  void restaurar(Contenido contenido, int indice) {
    final indiceSeguro = indice.clamp(0, _catalogo.length).toInt();
    _catalogo.insert(indiceSeguro, contenido);
    debugPrint('[Catálogo] Película restaurada: ${contenido.titulo}.');
    _notificar();
    _guardar(() => _servicio.guardarPelicula(contenido));
  }

  void _notificar() {
    if (!_desechado) notifyListeners();
  }

  @override
  void dispose() {
    _desechado = true;
    super.dispose();
  }
}
