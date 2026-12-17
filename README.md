# PMS mobile · prototipo Flutter

Versión instalable (Android / iOS) del prototipo `PMS mobile · prototipo.html`.
Es **solo front**: todos los datos son de ejemplo y están en `lib/data/mock_data.dart`.

## Pantallas

| Pantalla | Archivo |
|---|---|
| Tablero del proyecto | `lib/screens/dashboard_screen.dart` |
| Menú global (tocar el avatar "JR") | `lib/screens/global_menu_screen.dart` |
| Menú del proyecto (botón "Más" o "Vistas") | `lib/widgets/project_menu_sheet.dart` |
| Avance físico (tocar "Expandir" o la tarjeta de avance) | `lib/screens/avance_screen.dart` |

Qué funciona en el prototipo:
- Los selectores Forecast/Budget y Acumulado/Semanal cambian los totales de avance.
- El carrusel de Headers y el acordeón de áreas.
- "Ver los 8" en Drivers, con el detalle de cada uno.
- El detalle E/P/C/PEM de cada índice.
- El gráfico del detalle de avance: se toca o arrastra para ver cada quincena, y tiene filtros 1M/3M/6M/1A/Todo.
- Cambiar de proyecto desde el menú global.

Lo que no tiene pantalla propia muestra un aviso abajo.

## Correr en VS Code

1. Abrir esta carpeta en VS Code (con las extensiones Flutter y Dart).
2. Elegir el dispositivo abajo a la derecha (emulador de Android o teléfono por USB).
3. Apretar **F5**.

Desde la terminal: `flutter run`.

## Instalables

**Android (APK)**

```
flutter build apk --release
```

El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`. Se envía por WhatsApp, Drive o mail y se instala en el teléfono habilitando "instalar apps de orígenes desconocidos".
Para pruebas se firma con la clave de debug. Para publicar en Play Store hay que configurar una clave propia.

**iOS**: requiere una Mac con Xcode y una cuenta de Apple Developer.

```
flutter build ipa
```

Después se sube a App Store Connect y se distribuye por TestFlight.
Sin Mac, se compila en Codemagic: la configuración está en `codemagic.yaml` y los pasos en [CODEMAGIC.md](CODEMAGIC.md).
Sin cuenta de Apple Developer, se instala en un iPhone con Sideloadly y un Apple ID gratis (la app vence a los 7 días): ver la Parte B de [CODEMAGIC.md](CODEMAGIC.md).

## Tests

```
flutter test
```
