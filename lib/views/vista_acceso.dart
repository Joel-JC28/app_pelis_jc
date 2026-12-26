import 'package:material_ui/material_ui.dart';

import '../routes/rutas_aplicacion.dart';
import '../services/inicio_firebase.dart';
import '../services/servicio_autenticacion.dart';

class VistaAcceso extends StatefulWidget {
  const VistaAcceso({super.key});

  @override
  State<VistaAcceso> createState() => _EstadoVistaAcceso();
}

class _EstadoVistaAcceso extends State<VistaAcceso> {
  final _claveFormulario = GlobalKey<FormState>();
  final _controladorNombre = TextEditingController();
  final _controladorCorreo = TextEditingController();
  final _controladorContrasena = TextEditingController();
  bool? _modoRegistro;
  bool _enviando = false;
  String? _error;
  bool _ocultarContrasena = true;

  bool get _registrando => _modoRegistro ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // «Crear una cuenta» envía `true` para abrir directamente el registro.
    _modoRegistro ??= ModalRoute.of(context)?.settings.arguments == true;
  }

  @override
  void dispose() {
    _controladorNombre.dispose();
    _controladorCorreo.dispose();
    _controladorContrasena.dispose();
    super.dispose();
  }

  Future<void> _continuar() async {
    if (_enviando) return;
    if (!_claveFormulario.currentState!.validate()) {
      debugPrint('[Acceso] Formulario inválido.');
      return;
    }
    setState(() {
      _enviando = true;
      _error = null;
    });
    final correo = _controladorCorreo.text.trim();
    final contrasena = _controladorContrasena.text;
    try {
      if (_registrando) {
        await servicioAutenticacion.registrar(
          nombre: _controladorNombre.text.trim(),
          correo: correo,
          contrasena: contrasena,
        );
      } else {
        await servicioAutenticacion.entrar(
          correo: correo,
          contrasena: contrasena,
        );
      }
    } catch (error) {
      debugPrint('[Acceso] Error: $error');
      if (!mounted) return;
      setState(() {
        _enviando = false;
        _error = error is ErrorAcceso
            ? error.mensaje
            : 'No se pudo completar el acceso.';
      });
      return;
    }
    if (!mounted) return;
    debugPrint('[Acceso] Acceso correcto; abriendo el catálogo.');
    Navigator.pushReplacementNamed(context, RutasAplicacion.catalogo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _claveFormulario,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.play_circle_fill,
                      color: Color(0xFFE50914),
                      size: 48,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      _registrando ? 'Crea tu cuenta' : '¡Qué bueno verte!',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _registrando
                          ? 'Regístrate para empezar a disfrutar.'
                          : 'Ingresa tus datos para continuar.',
                    ),
                    const SizedBox(height: 24),
                    if (_registrando) ...[
                      TextFormField(
                        key: const ValueKey('campo-nombre'),
                        controller: _controladorNombre,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Nombre',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Ingresa tu nombre'
                            : null,
                      ),
                      const SizedBox(height: 16),
                    ],
                    TextFormField(
                      key: const ValueKey('campo-correo'),
                      controller: _controladorCorreo,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || !value.contains('@')) {
                          return 'Ingresa un correo válido';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      key: const ValueKey('campo-contrasena'),
                      controller: _controladorContrasena,
                      obscureText: _ocultarContrasena,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _continuar(),
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          tooltip: _ocultarContrasena
                              ? 'Mostrar contraseña'
                              : 'Ocultar contraseña',
                          onPressed: () => setState(
                            () => _ocultarContrasena = !_ocultarContrasena,
                          ),
                          icon: Icon(
                            _ocultarContrasena
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) => value == null || value.length < 6
                          ? 'Usa al menos 6 caracteres'
                          : null,
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                    FilledButton(
                      onPressed: _enviando ? null : _continuar,
                      child: Text(_registrando ? 'Registrarme' : 'Entrar'),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          _registrando
                              ? '¿Ya tienes una cuenta?'
                              : '¿Aún no tienes cuenta?',
                        ),
                        TextButton(
                          onPressed: _enviando
                              ? null
                              : () => setState(() {
                                  _modoRegistro = !_registrando;
                                  _error = null;
                                }),
                          child: Text(
                            _registrando ? 'Inicia sesión' : 'Regístrate',
                          ),
                        ),
                      ],
                    ),
                    if (avisoModoDemo != null)
                      Text(
                        avisoModoDemo!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
