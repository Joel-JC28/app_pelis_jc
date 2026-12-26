import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../models/contenido.dart';
import '../services/servicio_video.dart';

class VistaReproductor extends StatefulWidget {
  const VistaReproductor({super.key});

  @override
  State<VistaReproductor> createState() => _EstadoVistaReproductor();
}

class _EstadoVistaReproductor extends State<VistaReproductor> {
  static const _duracionDemo = Duration(minutes: 2);
  Duration _posicionDemo = Duration.zero;
  Timer? _temporizador;
  VideoPlayerController? _video;
  bool _cargando = true;
  String? _error;
  ArgumentosReproduccion? _argumentos;
  bool _reproduccionContabilizada = false;
  double _volumen = 0.8;
  String _subtitulo = 'Español';
  String _calidad = 'HD';

  bool get _listo => !_cargando && _error == null;
  bool get _reproduciendo => _video?.value.isPlaying ?? _temporizador != null;
  Duration get _duracion => _video?.value.duration ?? _duracionDemo;
  Duration get _posicion {
    final posicion = _video?.value.position ?? _posicionDemo;
    return posicion > _duracion ? _duracion : posicion;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argumentos == null) {
      _argumentos =
          ModalRoute.of(context)!.settings.arguments as ArgumentosReproduccion;
      _prepararVideo();
    }
  }

  /// Pide la URL a Firebase Storage y la transmite. Si la película no tiene
  /// video asociado se usa el reproductor de demostración.
  Future<void> _prepararVideo() async {
    VideoPlayerController? video;
    try {
      final url = await servicioVideo.obtenerUrl(_argumentos!.contenido);
      if (!mounted) return;
      if (url != null) {
        video = VideoPlayerController.networkUrl(url);
        await video.initialize();
        await video.setVolume(_volumen);
        if (!mounted) {
          await video.dispose();
          return;
        }
        video.addListener(_alCambiarVideo);
      }
      setState(() {
        _video = video;
        _cargando = false;
      });
    } catch (error) {
      debugPrint('[Reproductor] Error al cargar el video: $error');
      await video?.dispose();
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = error is PlatformException
            ? 'No se pudo reproducir el video. Revisa que sea un MP4 (H.264).'
            : '$error'.replaceFirst('Exception: ', '');
      });
    }
  }

  void _alCambiarVideo() {
    if (!mounted) return;
    setState(() {
      if (_video!.value.hasError) {
        _error = 'Se interrumpió la reproducción del video.';
      }
    });
  }

  void _reintentar() {
    _video?.removeListener(_alCambiarVideo);
    _video?.dispose();
    setState(() {
      _video = null;
      _error = null;
      _cargando = true;
    });
    _prepararVideo();
  }

  void _alternarReproduccion() {
    if (_reproduciendo) {
      _video?.pause();
      _temporizador?.cancel();
      _temporizador = null;
      debugPrint(
        '[Reproductor] Pausada: ${_argumentos!.contenido.titulo} '
        'en ${_formatear(_posicion)}.',
      );
    } else {
      final esPrimeraReproduccion = !_reproduccionContabilizada;
      if (esPrimeraReproduccion) {
        _argumentos!.alIniciarReproduccion();
        _reproduccionContabilizada = true;
      }
      debugPrint(
        '[Reproductor] ${esPrimeraReproduccion ? 'Inicio' : 'Reanudando'}: '
        '${_argumentos!.contenido.titulo}.',
      );
      if (_video != null) {
        _video!.play();
      } else {
        _temporizador = Timer.periodic(const Duration(seconds: 1), (_) {
          if (_posicionDemo >= _duracionDemo) {
            _temporizador?.cancel();
            _temporizador = null;
            setState(() => _posicionDemo = _duracionDemo);
            return;
          }
          setState(() => _posicionDemo += const Duration(seconds: 1));
        });
      }
    }
    setState(() {});
  }

  void _irA(Duration posicion) {
    if (_video != null) {
      _video!.seekTo(posicion);
    } else {
      setState(() => _posicionDemo = posicion);
    }
  }

  void _buscar(int segundos) {
    final nuevaPosicion = (_posicion.inSeconds + segundos)
        .clamp(0, _duracion.inSeconds)
        .toInt();
    _irA(Duration(seconds: nuevaPosicion));
    debugPrint(
      '[Reproductor] Posición: ${_formatear(Duration(seconds: nuevaPosicion))}.',
    );
  }

  String _formatear(Duration duracion) {
    final minutos = duracion.inMinutes.remainder(60).toString().padLeft(2, '0');
    final segundos = duracion.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    return duracion.inHours > 0
        ? '${duracion.inHours}:$minutos:$segundos'
        : '$minutos:$segundos';
  }

  @override
  void dispose() {
    _temporizador?.cancel();
    _video?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contenido = _argumentos!.contenido;
    return Scaffold(
      appBar: AppBar(title: Text(contenido.titulo)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_video != null)
                      ColoredBox(
                        color: Colors.black,
                        child: Center(
                          child: AspectRatio(
                            aspectRatio: _video!.value.aspectRatio,
                            child: VideoPlayer(_video!),
                          ),
                        ),
                      )
                    else ...[
                      Image.network(
                        contenido.urlPortada,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const ColoredBox(
                          color: Color(0xFF345D78),
                          child: Icon(Icons.movie, size: 52),
                        ),
                      ),
                      const ColoredBox(color: Color(0x77000000)),
                      Center(
                        child: _cargando
                            ? const CircularProgressIndicator()
                            : const Icon(
                                Icons.movie_creation_outlined,
                                size: 52,
                                color: Colors.white70,
                              ),
                      ),
                    ],
                    Positioned(
                      left: 8,
                      right: 8,
                      bottom: 4,
                      child: Column(
                        children: [
                          Slider(
                            key: const ValueKey('progreso-reproduccion'),
                            value: _posicion.inMilliseconds.toDouble(),
                            max: _duracion.inMilliseconds.toDouble(),
                            onChanged: _listo
                                ? (valor) => _irA(
                                    Duration(milliseconds: valor.round()),
                                  )
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(
                              children: [
                                Text(_formatear(_posicion)),
                                const Spacer(),
                                Text(_formatear(_duracion)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (_error != null) ...[
              Text(_error!, textAlign: TextAlign.center),
              Center(
                child: TextButton(
                  onPressed: _reintentar,
                  child: const Text('Reintentar'),
                ),
              ),
            ] else
              Center(
                child: Text(
                  _cargando
                      ? 'Cargando video…'
                      : _video != null
                      ? 'Transmitiendo video'
                      : 'Reproductor de demostración',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  tooltip: 'Retroceder 10 segundos',
                  onPressed: _listo ? () => _buscar(-10) : null,
                  icon: const Icon(Icons.replay_10, size: 32),
                ),
                const SizedBox(width: 16),
                FilledButton(
                  key: const ValueKey('boton-reproducir-pausar'),
                  onPressed: _listo ? _alternarReproduccion : null,
                  style: FilledButton.styleFrom(
                    shape: const CircleBorder(),
                    padding: const EdgeInsets.all(16),
                  ),
                  child: Icon(
                    _reproduciendo ? Icons.pause : Icons.play_arrow,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  tooltip: 'Adelantar 10 segundos',
                  onPressed: _listo ? () => _buscar(10) : null,
                  icon: const Icon(Icons.forward_10, size: 32),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.volume_down_outlined),
                Expanded(
                  child: Slider(
                    value: _volumen,
                    onChanged: (valor) {
                      setState(() => _volumen = valor);
                      _video?.setVolume(valor);
                    },
                  ),
                ),
                const Icon(Icons.volume_up_outlined),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.subtitles_outlined),
                const SizedBox(width: 12),
                const Expanded(child: Text('Subtítulos')),
                DropdownButton<String>(
                  value: _subtitulo,
                  items: const [
                    DropdownMenuItem(value: 'Español', child: Text('Español')),
                    DropdownMenuItem(value: 'Inglés', child: Text('Inglés')),
                    DropdownMenuItem(
                      value: 'Desactivados',
                      child: Text('Desactivados'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() => _subtitulo = valor);
                      debugPrint('[Reproductor] Subtítulos: $valor.');
                    }
                  },
                ),
              ],
            ),
            Row(
              children: [
                const Icon(Icons.high_quality_outlined),
                const SizedBox(width: 12),
                const Expanded(child: Text('Calidad de video')),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'SD', label: Text('SD')),
                    ButtonSegment(value: 'HD', label: Text('HD')),
                    ButtonSegment(value: '4K', label: Text('4K')),
                  ],
                  selected: {_calidad},
                  onSelectionChanged: (valores) {
                    setState(() => _calidad = valores.first);
                    debugPrint(
                      '[Reproductor] Calidad seleccionada: $_calidad.',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: () => Navigator.pop(context, _calidad),
              child: const Text('Guardar y volver'),
            ),
          ],
        ),
      ),
    );
  }
}
