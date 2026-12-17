# Compilar con Codemagic (iOS y Android sin Mac)

Codemagic compila la app en sus propias Macs y la sube a TestFlight.
La configuración ya está en `codemagic.yaml`. Estos pasos se hacen una sola vez.

## Qué hace falta

- Una cuenta de **Apple Developer** (USD 99 por año), con permiso de *Admin* o *App Manager*.
- Una cuenta en **GitHub**, GitLab o Bitbucket.
- Una cuenta en **Codemagic** (el plan gratis alcanza para empezar). Se puede entrar con la cuenta de GitHub.

## 1. Subir el proyecto a GitHub

1. En GitHub, crear un repositorio **privado** vacío, por ejemplo `pms_mobile`, sin README ni .gitignore.
2. En la terminal, dentro de esta carpeta:

   ```
   git remote add origin https://github.com/<organización>/pms_mobile.git
   git push -u origin main
   ```

## 2. Registrar la app en Apple

1. En [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list) > *Identifiers*, crear un **App ID** con el identificador
   `com.sofredigital.pmsMobile`.
2. En [App Store Connect](https://appstoreconnect.apple.com) > *Apps* > **+** > *Nueva app*:
   - Plataforma: iOS
   - Nombre: PMS mobile (o el nombre que se quiera mostrar)
   - Bundle ID: `com.sofredigital.pmsMobile`
   - SKU: cualquier texto, por ejemplo `pms-mobile`

## 3. Crear la clave de App Store Connect

Con esta clave, Codemagic firma la app y la sube a TestFlight.

1. En App Store Connect > *Usuarios y acceso* > *Integraciones* > *App Store Connect API*, generar una clave con rol **App Manager**.
2. Anotar el **Issuer ID** y el **Key ID**, y descargar el archivo `.p8`. Solo se puede descargar una vez.

## 4. Configurar Codemagic

1. En Codemagic, *Add application*, conectar GitHub y elegir el repositorio `pms_mobile`. Cuando pregunte el tipo de proyecto, elegir **Flutter App** y que use `codemagic.yaml`.
2. En *Team settings* > *Integrations* > **Developer Portal** > *Connect*:
   - Nombre de la clave: **`PMS mobile`** (tiene que ser exactamente este, es el que usa `codemagic.yaml`)
   - Cargar el Issuer ID, el Key ID y el archivo `.p8`.
3. En *Team settings* > *codemagic.yaml settings* > **Code signing identities**:
   - Pestaña *iOS certificates*: **Generate certificate**, tipo *Apple Distribution*, con la clave `PMS mobile`. Guardar la contraseña que se elija.
   - Pestaña *iOS provisioning profiles*: **Fetch profiles** y elegir el perfil *App Store* de `com.sofredigital.pmsMobile`. Si no aparece, crearlo antes en developer.apple.com > *Profiles* (tipo *App Store Connect*), y volver a buscarlo.

## 5. Compilar

Hay dos formas:

- **A mano:** en Codemagic, abrir la app, **Start new build**, elegir la rama `main` y el flujo *iOS · TestFlight* o *Android · APK y AAB*.
- **Con un tag:** crear y subir un tag que empiece con `v`. Eso arranca los dos flujos.

  ```
  git tag v1.0.0
  git push origin v1.0.0
  ```

La compilación de iOS tarda unos 15 a 20 minutos. Al terminar:

- El `.ipa` sube solo a **TestFlight**. Apple lo procesa en unos minutos más.
- En App Store Connect > la app > *TestFlight*, agregar a los testers. Los usuarios internos los ve enseguida. Para testers externos, Apple hace una revisión corta la primera vez.
- Cada tester instala la app **TestFlight** en el iPhone y acepta la invitación que le llega por mail.

Los archivos generados (`.ipa`, `.apk`, `.aab`) también se pueden descargar desde la página de cada build en Codemagic.

## Número de versión

- La versión visible (`1.0.0`) está en `pubspec.yaml`, en la línea `version:`.
- El número de build lo pone Codemagic solo y aumenta en cada compilación, así que Apple nunca rechaza una build por número repetido.

## Si algo falla

- **"No matching profiles found"**: falta el perfil de aprovisionamiento (paso 4.3), o el identificador del perfil no es `com.sofredigital.pmsMobile`.
- **"Integration ... not found"**: la clave en Codemagic no se llama exactamente `PMS mobile`.
- **Error al subir a TestFlight**: falta crear la app en App Store Connect (paso 2.2).
