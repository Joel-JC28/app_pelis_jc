# PelisJc

Aplicación académica desarrollada con Flutter para practicar el árbol de
widgets, la configuración de propiedades y la composición de `child` y
`children`.

## Funcionalidades

- Pantalla de bienvenida y formulario de inicio de sesión/registro con validación.
- Catálogo asíncrono con filtros por género, favoritos, perfiles y altas/bajas.
- Ficha de película con sinopsis e información general.
- Calificación, calidad seleccionable y opción de deshacer al eliminar.
- Transmisión de video desde Firebase Storage con controles de reproducción, avance/retroceso,
  volumen, subtítulos y selector de calidad.

## Estructura

- `models/`: películas, calificaciones y resultados.
- `data/`: catálogo y sinopsis de ejemplo.
- `services/`: autenticación, catálogo y video (Firebase y demostración).
- `controllers/`: estado y reglas del catálogo con `ChangeNotifier`.
- `views/`: bienvenida, acceso, catálogo, detalle, calificación, formulario y reproductor.
- `routes/`, `theme/` y `widgets/`: navegación, estilos y componentes reutilizables.

## Ejecutar

```bash
flutter pub get
flutter run
```

## Ver actividad en la consola

Ejecuta `flutter run` desde la terminal de VS Code. Los mensajes `debugPrint`
muestran la carga del catálogo, filtros, favoritos, reproducciones, cambios de
calidad y errores. También puedes consultarlos en el panel **Debug Console**
si inicias la app con el depurador.

## Firebase

Mientras `lib/firebase_options.dart` sea el archivo provisional, la app funciona
en modo demostración: acepta cualquier acceso y no guarda datos. Para conectarla:

1. Crear el proyecto en la consola de Firebase.
2. Authentication: habilitar «Correo electrónico/contraseña».
3. Realtime Database: crearla, importar `firebase/datos_iniciales.json` en la raíz
   (reemplaza todo lo que haya) y publicar `firebase/database.rules.json`.
4. Storage: publicar `firebase/storage.rules` y subir los MP4 a `videos/`.
5. Ejecutar `flutterfire configure` **después** de crear la base de datos.

| Nodo | Contenido |
| --- | --- |
| `usuarios/{uid}` | nombre y correo |
| `peliculas/{id}` | ficha y ruta del video en Storage |
| `listas/{uid}/favoritos/{id}` | lista de reproducción «Mi lista» |
| `calificaciones/{uid}/{id}` | nota de cada usuario |
| `reproducciones/{id}` | contador compartido |

El campo `video` admite una ruta de Storage (`videos/peli.mp4`) o una URL
`https://`. Si está vacío se abre el reproductor de demostración. Los selectores de
calidad y subtítulos son solo de interfaz.

## Pruebas

```bash
flutter test
```
