import 'dart:convert';
import 'dart:io';

import 'package:app_pelis_jc/controllers/controlador_catalogo.dart';
import 'package:app_pelis_jc/data/catalogo_inicial.dart';
import 'package:app_pelis_jc/models/contenido.dart';
import 'package:app_pelis_jc/services/servicio_catalogo.dart';
import 'package:flutter_test/flutter_test.dart';

class _ServicioFalso extends ServicioCatalogo {
  _ServicioFalso() : super(demora: Duration.zero);

  bool rechazar = false;
  final guardados = <String>[];

  @override
  Future<DatosUsuario?> obtenerDatosUsuario() async => const DatosUsuario(
    favoritos: {'la-ultima-ciudad', 'pelicula-borrada'},
    calificaciones: {'la-ultima-ciudad': 4},
    reproducciones: {'la-ultima-ciudad': 7},
  );

  @override
  Future<void> guardarFavorito(Contenido contenido, bool favorito) async {
    if (rechazar) throw Exception('permission-denied');
    guardados.add('${contenido.id}:$favorito');
  }
}

void main() {
  test('crearId genera claves válidas para Firebase', () {
    expect(crearId('Más allá del horizonte'), 'mas-alla-del-horizonte');
    expect(crearId(r'Sr. & Sra. [1/2] #$'), 'sr-sra-1-2');
    expect(crearId('!!'), 'pelicula-33-33');
  });

  test('los datos para importar coinciden con el catálogo de la app', () {
    final json = jsonDecode(
      File('firebase/datos_iniciales.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final peliculas = json['peliculas'] as Map<String, dynamic>;
    for (final original in crearCatalogoInicial()) {
      final leida = Pelicula.desdeMapa(
        original.id,
        peliculas[original.id] as Map<String, dynamic>,
      );
      expect(leida.titulo, original.titulo);
      expect(leida.detalles(), original.detalles());
      expect(leida.sinopsis, sinopsisPeliculas[original.titulo]);
      expect(leida.video, 'videos/${original.id}.mp4');
      expect(leida.aMapa(), peliculas[original.id]);
    }
  });

  test('carga los datos del usuario y guarda sus cambios', () async {
    final servicio = _ServicioFalso();
    final avisos = <String>[];
    final controlador = ControladorCatalogo(
      servicio: servicio,
      alFallarGuardado: avisos.add,
    );
    addTearDown(controlador.dispose);
    await controlador.cargar();
    final ciudad = controlador.elementosVisibles.singleWhere(
      (c) => c.id == 'la-ultima-ciudad',
    );
    expect(controlador.cantidadFavoritos, 1);
    expect(ciudad.calificacion, 4);
    expect(controlador.reproduccionesDe(ciudad), 7);

    controlador.alternarFavorito(ciudad);
    await pumpEventQueue();
    expect(servicio.guardados, ['la-ultima-ciudad:false']);

    servicio.rechazar = true;
    controlador.alternarFavorito(ciudad);
    await pumpEventQueue();
    expect(avisos, ['No tienes permiso para hacer ese cambio.']);
    expect(controlador.estado, EstadoCatalogo.listo);
  });

  test('muestra el motivo original cuando falla la carga', () async {
    final servicio = _ServicioFalso()..simularError = true;
    final controlador = ControladorCatalogo(servicio: servicio);
    addTearDown(controlador.dispose);
    await controlador.cargar();
    expect(controlador.estado, EstadoCatalogo.error);
    expect(controlador.mensajeError, startsWith('No se pudo cargar'));
  });
}
