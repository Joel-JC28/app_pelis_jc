import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

class ErrorAcceso implements Exception {
  const ErrorAcceso(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Versión de demostración: acepta cualquier dato válido del formulario.
class ServicioAutenticacion {
  String _nombre = '';

  bool get haySesion => false;
  String get nombreUsuario => _nombre;

  Future<void> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async => _nombre = nombre;

  Future<void> entrar({
    required String correo,
    required String contrasena,
  }) async => _nombre = '';

  Future<void> cerrarSesion() async => _nombre = '';
}

class ServicioAutenticacionFirebase extends ServicioAutenticacion {
  final _auth = FirebaseAuth.instance;

  @override
  bool get haySesion => _auth.currentUser != null;

  @override
  String get nombreUsuario {
    final usuario = _auth.currentUser;
    final nombre = usuario?.displayName ?? '';
    return nombre.isNotEmpty ? nombre : usuario?.email ?? '';
  }

  @override
  Future<void> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    try {
      final credencial = await _auth.createUserWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      await credencial.user!.updateDisplayName(nombre);
      await _guardarPerfil(credencial.user!, nombre);
    } on FirebaseAuthException catch (error) {
      throw ErrorAcceso(mensajeDeAcceso(error.code));
    }
  }

  @override
  Future<void> entrar({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final credencial = await _auth.signInWithEmailAndPassword(
        email: correo,
        password: contrasena,
      );
      final usuario = credencial.user!;
      await _guardarPerfil(usuario, usuario.displayName ?? '');
    } on FirebaseAuthException catch (error) {
      throw ErrorAcceso(mensajeDeAcceso(error.code));
    }
  }

  @override
  Future<void> cerrarSesion() => _auth.signOut();

  /// La cuenta ya existe en Auth: si falla el perfil no se bloquea el acceso y
  /// se vuelve a intentar en el próximo inicio de sesión.
  Future<void> _guardarPerfil(User usuario, String nombre) async {
    try {
      await FirebaseDatabase.instance
          .ref('usuarios/${usuario.uid}')
          .update({'nombre': nombre, 'correo': usuario.email})
          .timeout(const Duration(seconds: 10));
    } catch (error) {
      debugPrint('[Acceso] No se pudo guardar el perfil: $error');
    }
  }
}

String mensajeDeAcceso(String codigo) => switch (codigo) {
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' => 'Correo o contraseña incorrectos.',
  'email-already-in-use' => 'Ya existe una cuenta con ese correo.',
  'invalid-email' => 'El correo no es válido.',
  'weak-password' => 'La contraseña es demasiado débil.',
  'network-request-failed' => 'No hay conexión a internet.',
  'too-many-requests' => 'Demasiados intentos. Espera unos minutos.',
  'operation-not-allowed' || 'configuration-not-found' =>
    'Habilita «Correo electrónico/contraseña» en Firebase Authentication.',
  _ => 'No se pudo completar el acceso ($codigo).',
};

ServicioAutenticacion servicioAutenticacion = ServicioAutenticacion();
