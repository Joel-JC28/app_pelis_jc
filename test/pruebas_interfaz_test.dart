import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_pelis_jc/controllers/controlador_catalogo.dart';
import 'package:app_pelis_jc/main.dart';
import 'package:app_pelis_jc/models/contenido.dart';
import 'package:app_pelis_jc/services/servicio_catalogo.dart';

void main() {
  testWidgets('la bienvenida abre el formulario de acceso', (tester) async {
    await tester.pumpWidget(const AplicacionCine());
    expect(find.text('Tus historias\nfavoritas, aquí.'), findsOneWidget);

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('¡Qué bueno verte!'), findsOneWidget);
  });

  testWidgets('el acceso validado abre el catálogo', (tester) async {
    await tester.pumpWidget(const AplicacionCine());
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();
    expect(find.text('Ingresa un correo válido'), findsOneWidget);
    expect(find.text('Usa al menos 6 caracteres'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('campo-correo')),
      'cine@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('campo-contrasena')),
      'pelicula123',
    );
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    expect(find.text('PelisJc'), findsOneWidget);
    expect(find.text('Más allá del horizonte'), findsOneWidget);
  });

  testWidgets('el doble toque agrega y quita películas de favoritos', (
    tester,
  ) async {
    await tester.pumpWidget(const AplicacionCine());
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('campo-correo')),
      'cine@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('campo-contrasena')),
      'pelicula123',
    );
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    final pelicula = find.text('Más allá del horizonte');
    Future<void> tocarDosVeces() async {
      final posicion = tester.getCenter(pelicula);
      final primerToque = await tester.startGesture(posicion);
      await primerToque.up();
      await tester.pump(const Duration(milliseconds: 80));
      final segundoToque = await tester.startGesture(posicion);
      await segundoToque.up();
      await tester.pump();
      await tester.pumpAndSettle();
    }

    await tocarDosVeces();
    await tester.pumpAndSettle();
    expect(
      find.text('«Más allá del horizonte» se agregó a favoritos'),
      findsOneWidget,
    );
    expect(find.text('DESHACER'), findsOneWidget);

    await tocarDosVeces();
    await tester.pumpAndSettle();
    expect(
      find.text('«Más allá del horizonte» se quitó de favoritos'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(
      find.text('«Más allá del horizonte» se quitó de favoritos'),
      findsNothing,
    );
    expect(find.text('DESHACER'), findsNothing);
  });

  testWidgets('el detalle permite abrir los controles de reproducción', (
    tester,
  ) async {
    await tester.pumpWidget(const AplicacionCine());
    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('campo-correo')),
      'cine@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('campo-contrasena')),
      'pelicula123',
    );
    await tester.tap(find.text('Entrar'));
    await tester.pumpAndSettle();

    Future<void> abrirDetalle() async {
      await tester.tap(find.text('Más allá del horizonte'));
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
    }

    await abrirDetalle();
    expect(find.text('Sinopsis'), findsOneWidget);

    await tester.tap(find.text('Reproducir película'));
    await tester.pumpAndSettle();
    expect(find.text('Reproductor de demostración'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1200 reproducciones · HD'), findsOneWidget);

    await abrirDetalle();
    await tester.tap(find.text('Reproducir película'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('boton-reproducir-pausar')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('boton-reproducir-pausar')));
    await tester.pump();
    expect(find.byIcon(Icons.pause), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('1201 reproducciones · HD'), findsOneWidget);

    await abrirDetalle();
    await tester.scrollUntilVisible(find.text('Calificar'), 250);
    await tester.tap(find.text('Calificar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.star_border).at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enviar 3 ★'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Guardar y volver'), 250);
    await tester.tap(find.text('Guardar y volver'));
    await tester.pumpAndSettle();
    expect(find.text('1201 reproducciones · HD'), findsOneWidget);
    expect(find.textContaining('Calificaste'), findsOneWidget);
  });

  test(
    'el controlador filtra, guarda favoritos y evita títulos duplicados',
    () async {
      final controlador = ControladorCatalogo(
        servicio: ServicioCatalogo(demora: Duration.zero),
      );
      await controlador.cargar();
      expect(controlador.estado, EstadoCatalogo.listo);
      expect(controlador.elementosVisibles, hasLength(5));

      final primero = controlador.elementosVisibles.first;
      controlador.filtrarPorGenero(primero.genero);
      expect(controlador.elementosVisibles, hasLength(1));
      controlador.alternarFavorito(primero);
      controlador.mostrarFavoritos(true);
      expect(controlador.elementosVisibles, [primero]);
      controlador.alternarFavorito(primero);
      expect(controlador.elementosVisibles, isEmpty);

      expect(controlador.agregar(primero), contains('Ya existe'));
      final agregada = Pelicula(
        titulo: 'Película de prueba',
        genero: 'Drama',
        anio: 2026,
        calificacion: 7,
        minutos: 90,
        urlPortada: '',
      );
      expect(controlador.agregar(agregada), isNull);
      expect(controlador.reproduccionesDe(agregada), 0);

      final indice = controlador.eliminar(agregada);
      expect(controlador.elementosVisibles, isEmpty);
      controlador.restaurar(agregada, indice);
      controlador.mostrarFavoritos(false);
      controlador.filtrarPorGenero(null);
      expect(controlador.elementosVisibles, contains(agregada));
      controlador.dispose();
    },
  );
}
