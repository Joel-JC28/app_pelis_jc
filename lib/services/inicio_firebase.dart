import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import 'servicio_autenticacion.dart';
import 'servicio_catalogo.dart';
import 'servicio_catalogo_firebase.dart';
import 'servicio_video.dart';

/// Motivo por el que la app está en modo demostración; `null` si usa Firebase.
String? avisoModoDemo = 'Modo demostración: Firebase no está conectado.';

Future<void> iniciarFirebase() async {
  try {
    final opciones = DefaultFirebaseOptions.currentPlatform;
    if (opciones.databaseURL == null) {
      throw UnsupportedError(
        'Falta databaseURL. Crea la Realtime Database y vuelve a ejecutar '
        '«flutterfire configure».',
      );
    }
    await Firebase.initializeApp(options: opciones);
    servicioAutenticacion = ServicioAutenticacionFirebase();
    servicioCatalogo = ServicioCatalogoFirebase();
    servicioVideo = ServicioVideoFirebase();
    avisoModoDemo = null;
    debugPrint('[Firebase] Conectado al proyecto ${opciones.projectId}.');
  } catch (error) {
    final detalle = error is UnsupportedError ? error.message : '$error';
    avisoModoDemo = 'Modo demostración. $detalle';
    debugPrint('[Firebase] $avisoModoDemo');
  }
}
