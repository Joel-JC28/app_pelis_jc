import 'package:firebase_storage/firebase_storage.dart';

import '../models/contenido.dart';

/// Versión de demostración: no hay video y se usa el reproductor simulado.
class ServicioVideo {
  Future<Uri?> obtenerUrl(Contenido contenido) async => null;
}

/// Convierte la ruta guardada en la base de datos (p. ej. `videos/peli.mp4`)
/// en una URL que el reproductor transmite sin descargar el archivo completo.
class ServicioVideoFirebase extends ServicioVideo {
  @override
  Future<Uri?> obtenerUrl(Contenido contenido) async {
    final video = contenido.video;
    if (video.isEmpty) return null;
    if (video.startsWith('https://')) return Uri.parse(video);
    try {
      final url = await FirebaseStorage.instance.ref(video).getDownloadURL();
      return Uri.parse(url);
    } on FirebaseException catch (error) {
      throw Exception(switch (error.code) {
        'object-not-found' => 'No existe «$video» en Firebase Storage.',
        'unauthorized' => 'Las reglas de Storage no permiten ver este video.',
        _ => 'Error de Firebase Storage (${error.code}).',
      });
    }
  }
}

ServicioVideo servicioVideo = ServicioVideo();
