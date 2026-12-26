import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../controllers/controlador_catalogo.dart';
import '../models/contenido.dart';
import '../routes/rutas_aplicacion.dart';
import '../services/servicio_autenticacion.dart';
import '../theme/tema_aplicacion.dart';
import '../widgets/tarjeta_pelicula.dart';

class VistaCatalogo extends StatefulWidget {
  const VistaCatalogo({super.key});

  @override
  State<VistaCatalogo> createState() => _EstadoVistaCatalogo();
}

class _EstadoVistaCatalogo extends State<VistaCatalogo> {
  late final _controlador = ControladorCatalogo(
    alFallarGuardado: (mensaje) {
      if (mounted) _mostrarMensaje(mensaje);
    },
  );
  int _seccion = 0;
  String _nombreUsuario = '';
  Timer? _temporizadorMensaje;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _nombreUsuario = servicioAutenticacion.nombreUsuario;
  }

  @override
  void initState() {
    super.initState();
    _controlador.cargar();
  }

  @override
  void dispose() {
    _temporizadorMensaje?.cancel();
    _controlador.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String texto, {VoidCallback? alDeshacer}) {
    _temporizadorMensaje?.cancel();
    final mensajero = ScaffoldMessenger.of(context);
    mensajero
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(texto),
          duration: const Duration(seconds: 3),
          action: alDeshacer == null
              ? null
              : SnackBarAction(label: 'DESHACER', onPressed: alDeshacer),
        ),
      );
    _temporizadorMensaje = Timer(const Duration(seconds: 3), () {
      if (mounted) {
        mensajero.hideCurrentSnackBar();
      }
    });
  }

  Future<void> _abrirDetalle(Contenido contenido) async {
    debugPrint('[Navegación] Abriendo detalles de ${contenido.titulo}.');
    final resultado = await Navigator.pushNamed<ResultadoDetalle>(
      context,
      RutasAplicacion.detalle,
      arguments: ArgumentosDetalle(
        contenido: contenido,
        alIniciarReproduccion: () =>
            _controlador.registrarReproduccion(contenido),
      ),
    );
    if (resultado == null || !mounted) return;
    if (resultado.calificacion != null) {
      _controlador.establecerCalificacion(contenido, resultado.calificacion!);
      _mostrarMensaje(
        'Calificaste «${contenido.titulo}» con '
        '${resultado.calificacion!.toStringAsFixed(1)} ★',
      );
    }
    if (resultado.calidad != null) {
      _controlador.establecerCalidad(contenido, resultado.calidad!);
    }
  }

  Future<void> _reproducir(Contenido contenido) async {
    debugPrint('[Navegación] Abriendo reproductor para ${contenido.titulo}.');
    final calidad = await Navigator.pushNamed<String>(
      context,
      RutasAplicacion.reproductor,
      arguments: ArgumentosReproduccion(
        contenido: contenido,
        alIniciarReproduccion: () =>
            _controlador.registrarReproduccion(contenido),
      ),
    );
    if (calidad == null || !mounted) return;
    _controlador.establecerCalidad(contenido, calidad);
  }

  void _alternarFavoritoConDobleToque(Contenido contenido) {
    _controlador.alternarFavorito(contenido);
    final esFavorito = _controlador.esFavorito(contenido);
    _mostrarMensaje(
      esFavorito
          ? '«${contenido.titulo}» se agregó a favoritos'
          : '«${contenido.titulo}» se quitó de favoritos',
      alDeshacer: () => _controlador.alternarFavorito(contenido),
    );
  }

  Future<void> _elegirCalidad(Contenido contenido) async {
    final seleccionada = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Calidad de video'),
        children: [
          for (final calidad in ['SD', 'HD', '4K'])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, calidad),
              child: Text(calidad),
            ),
        ],
      ),
    );
    if (seleccionada != null) {
      _controlador.establecerCalidad(contenido, seleccionada);
    }
  }

  Future<void> _eliminarContenido(Contenido contenido) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('¿Eliminar «${contenido.titulo}»?'),
        content: const Text('Se quitará del catálogo.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmar != true || !mounted) return;
    final indice = _controlador.eliminar(contenido);
    _mostrarMensaje(
      '«${contenido.titulo}» eliminado',
      alDeshacer: () => _controlador.restaurar(contenido, indice),
    );
  }

  Future<void> _mostrarOpciones(Contenido contenido) async {
    final opcion = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(title: Text(contenido.titulo)),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Ver detalles'),
              onTap: () => Navigator.pop(context, 'detalle'),
            ),
            ListTile(
              leading: const Icon(Icons.hd),
              title: const Text('Cambiar calidad'),
              onTap: () => Navigator.pop(context, 'calidad'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Eliminar'),
              onTap: () => Navigator.pop(context, 'eliminar'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    switch (opcion) {
      case 'detalle':
        await _abrirDetalle(contenido);
      case 'calidad':
        await _elegirCalidad(contenido);
      case 'eliminar':
        await _eliminarContenido(contenido);
    }
  }

  Future<void> _cerrarSesion() async {
    try {
      await servicioAutenticacion.cerrarSesion();
    } catch (error) {
      debugPrint('[Acceso] No se pudo cerrar la sesión: $error');
      if (mounted) _mostrarMensaje('No se pudo cerrar la sesión.');
      return;
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      RutasAplicacion.bienvenida,
      (_) => false,
    );
  }

  Future<void> _agregarPelicula() async {
    final contenido = await Navigator.pushNamed<Contenido>(
      context,
      RutasAplicacion.formulario,
    );
    if (contenido == null || !mounted) return;
    final error = _controlador.agregar(contenido);
    _mostrarMensaje(error ?? '«${contenido.titulo}» se agregó al catálogo');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controlador,
      builder: (context, _) {
        final modoOscuro = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              _seccion == 1
                  ? 'Mi lista'
                  : _seccion == 2
                  ? 'Perfil'
                  : 'PelisJc',
            ),
            actions: [
              if (_seccion != 2) ...[
                const Icon(Icons.favorite, color: Colors.red),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Center(
                    child: Text('${_controlador.cantidadFavoritos}'),
                  ),
                ),
              ],
              IconButton(
                tooltip: modoOscuro ? 'Modo claro' : 'Modo oscuro',
                onPressed: () => modoTemaAplicacion.value = modoOscuro
                    ? ThemeMode.light
                    : ThemeMode.dark,
                icon: Icon(modoOscuro ? Icons.light_mode : Icons.dark_mode),
              ),
              if (_seccion == 0)
                PopupMenuButton<String>(
                  onSelected: (valor) {
                    if (valor == 'recargar') _controlador.cargar();
                    if (valor == 'error') {
                      _controlador.simularErrorDeRed(
                        !_controlador.simulandoErrorDeRed,
                      );
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'recargar',
                      child: Text('Recargar catálogo'),
                    ),
                    CheckedPopupMenuItem(
                      value: 'error',
                      checked: _controlador.simulandoErrorDeRed,
                      child: const Text('Simular error de red'),
                    ),
                  ],
                ),
            ],
          ),
          body: _seccion == 2 ? _mostrarPerfil() : _mostrarCatalogo(),
          floatingActionButton:
              _seccion == 0 && _controlador.estado == EstadoCatalogo.listo
              ? FloatingActionButton.extended(
                  onPressed: _agregarPelicula,
                  icon: const Icon(Icons.add),
                  label: const Text('Agregar'),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _seccion,
            onDestinationSelected: (indice) {
              setState(() => _seccion = indice);
              _controlador.mostrarFavoritos(indice == 1);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Inicio',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border),
                selectedIcon: Icon(Icons.bookmark),
                label: 'Mi lista',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _mostrarCatalogo() {
    switch (_controlador.estado) {
      case EstadoCatalogo.cargando:
        return const Center(child: CircularProgressIndicator());
      case EstadoCatalogo.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 48),
                const SizedBox(height: 12),
                Text(_controlador.mensajeError, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _controlador.cargar,
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        );
      case EstadoCatalogo.listo:
        final elementos = _controlador.elementosVisibles;
        return Column(
          children: [
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                children: [
                  ChoiceChip(
                    label: const Text('Todos'),
                    selected: _controlador.genero == null,
                    onSelected: (_) => _controlador.filtrarPorGenero(null),
                  ),
                  for (final genero in _controlador.generos)
                    Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: ChoiceChip(
                        label: Text(genero),
                        selected: _controlador.genero == genero,
                        onSelected: (_) =>
                            _controlador.filtrarPorGenero(genero),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _controlador.cargar,
                child: elementos.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text('No hay películas en esta lista.'),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 88),
                        itemCount: elementos.length,
                        itemBuilder: (context, indice) {
                          final contenido = elementos[indice];
                          return TarjetaPelicula(
                            contenido: contenido,
                            reproducciones: _controlador.reproduccionesDe(
                              contenido,
                            ),
                            calidad: _controlador.calidadDe(contenido),
                            favorito: _controlador.esFavorito(contenido),
                            alReproducir: () => _reproducir(contenido),
                            alAlternarFavorito: () =>
                                _controlador.alternarFavorito(contenido),
                            alTocar: () => _abrirDetalle(contenido),
                            alDobleToque: () =>
                                _alternarFavoritoConDobleToque(contenido),
                            alMantenerPresionado: () =>
                                _mostrarOpciones(contenido),
                          );
                        },
                      ),
              ),
            ),
          ],
        );
    }
  }

  Widget _mostrarPerfil() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(radius: 42, child: Icon(Icons.person, size: 42)),
            const SizedBox(height: 16),
            Text(
              _nombreUsuario.isEmpty ? 'Mi perfil' : _nombreUsuario,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Tu perfil de PelisJc está listo.'),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: _cerrarSesion,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
