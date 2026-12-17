# Compilar con Codemagic (iOS y Android sin Mac)

Codemagic compila la app en sus propias Macs. La configuración está en `codemagic.yaml`, que tiene tres flujos:

| Flujo | Qué genera | Necesita cuenta de Apple Developer |
|---|---|---|
| **iOS · IPA sin firmar (Sideloadly)** | Un `.ipa` para instalar con Sideloadly y un Apple ID gratis | No |
| **iOS · TestFlight** | Un `.ipa` firmado que se sube solo a TestFlight | Sí (USD 99 por año) |
| **Android · APK y AAB** | El `.apk` para instalar directo y el `.aab` para Google Play | No |

- **Parte A:** pasos que se hacen siempre (GitHub y Codemagic).
- **Parte B:** instalar en un iPhone sin cuenta de Apple Developer.
- **Parte C:** TestFlight, para cuando tengan la cuenta.

---

## Parte A · GitHub y Codemagic

### A1. Subir el proyecto a GitHub

1. En GitHub, crear un repositorio **privado** vacío, por ejemplo `pms_mobile`, sin README ni .gitignore.
2. En la terminal, dentro de esta carpeta:

   ```
   git remote add origin https://github.com/<organización>/pms_mobile.git
   git push -u origin main
   ```

### A2. Conectar Codemagic

1. Crear una cuenta en [codemagic.io](https://codemagic.io). Se puede entrar con la cuenta de GitHub, y el plan gratis alcanza.
2. Ir a *Add application*, elegir GitHub y el repositorio `pms_mobile`. Cuando pregunte el tipo de proyecto, elegir **Flutter App** y que use `codemagic.yaml`.

### A3. Compilar

Hay dos formas:

- **A mano:** en Codemagic, abrir la app, **Start new build**, elegir la rama `main` y el flujo.
- **Con un tag:** crear y subir un tag que empiece con `v`. Eso arranca los flujos *IPA sin firmar* y *Android*.

  ```
  git tag v1.0.1
  git push origin v1.0.1
  ```

Cuando termina, los archivos se descargan desde la página del build, en la sección *Artifacts*. La compilación de iOS tarda unos 15 a 20 minutos.

---

## Parte B · iPhone sin cuenta de Apple Developer (Sideloadly)

La app se firma con un **Apple ID gratis** y se instala por cable desde la PC.

**Límites que impone Apple:**
- **La app vence a los 7 días** y deja de abrir. Hay que volver a instalarla, igual que la primera vez.
- **Cada iPhone tiene que estar conectado por USB a la PC** que instala la app.
- **Un Apple ID gratis firma hasta 3 apps por dispositivo.**

### B1. Preparar la PC (una sola vez)

1. **Instalar iTunes e iCloud descargados de la web de Apple**, no los de la Microsoft Store. Sideloadly no funciona con las versiones de la Store. Si ya están instalados desde la Store, desinstalarlos primero.
   - En la página de descarga de [sideloadly.io](https://sideloadly.io), debajo del botón de Windows, están los enlaces directos a los instaladores de iTunes e iCloud que hacen falta (son de los servidores de Apple).
2. **Instalar Sideloadly** desde [sideloadly.io](https://sideloadly.io). Es la única fuente oficial.
3. **Crear un Apple ID nuevo**, solo para esto, en [account.apple.com](https://account.apple.com). No usen su Apple ID personal: Sideloadly es un programa de terceros y pide la contraseña. Al nuevo Apple ID le conviene activar la verificación en dos pasos.

### B2. Compilar el IPA

En Codemagic, lanzar el flujo **iOS · IPA sin firmar (Sideloadly)** (ver A3) y descargar `PMS_mobile_sin_firmar.ipa`.

### B3. Instalar en el iPhone

1. Conectar el iPhone a la PC por USB. Desbloquearlo y, si pregunta, tocar **Confiar en esta computadora**.
2. Abrir Sideloadly. Arriba tiene que aparecer el iPhone. Si no aparece, revisar el paso B1.1.
3. Arrastrar `PMS_mobile_sin_firmar.ipa` al ícono de la izquierda de Sideloadly.
4. En **Apple account**, escribir el Apple ID creado en B1.3.
5. Apretar **Start**. Pide la contraseña del Apple ID y, si tiene verificación en dos pasos, el código.
6. Esperar el mensaje **Done**. La app ya está en el iPhone, pero todavía no abre.

### B4. Habilitar el iPhone (una sola vez por teléfono)

1. **Modo desarrollador** (iOS 16 o posterior): *Ajustes > Privacidad y seguridad > Modo de desarrollador*, activarlo. El iPhone se reinicia y después pide confirmar.
   - Si la opción no aparece, aparece después de instalar la app con Sideloadly (paso B3).
2. **Confiar en el desarrollador:** *Ajustes > General > VPN y gestión de dispositivos* > tocar el Apple ID que aparece > **Confiar**.
3. Abrir **PMS mobile** desde la pantalla de inicio.

### B5. Cuando vence (cada 7 días)

La app deja de abrir y avisa que ya no está disponible. Para renovarla:

- Conectar el iPhone y repetir el paso B3 con el mismo `.ipa`, o con uno nuevo si hay cambios. Los pasos de B4 no hace falta repetirlos.
- Sideloadly puede renovarla solo: en *Advanced options*, activar **Automatic refresh**. Funciona mientras la PC esté prendida con Sideloadly abierto y el iPhone en la misma red Wi-Fi. Hay que haber instalado al menos una vez por cable.

### B6. Para dársela a otra persona (por ejemplo, al gerente)

Su iPhone tiene que pasar por la PC: conectarlo y hacer B3 y B4. Se puede usar el mismo Apple ID de B1.3.
Avisarle que la app dura 7 días, y que para renovarla tiene que volver a conectar el teléfono.

### Si algo falla

- **Sideloadly no ve el iPhone:** iTunes es la versión de la Microsoft Store (ver B1.1), falta tocar "Confiar en esta computadora", o el cable solo carga y no transfiere datos.
- **"Untrusted Developer" o la app no abre:** falta el paso B4.2.
- **"Maximum number of apps":** el Apple ID ya tiene 3 apps firmadas en ese iPhone. Borrar alguna de las instaladas con Sideloadly.
- **"Your maximum App ID limit has been reached":** un Apple ID gratis puede registrar hasta 10 identificadores de app por semana. Esperar unos días o usar otro Apple ID.

---

## Parte C · TestFlight (con cuenta de Apple Developer)

Con TestFlight, los testers instalan la app con un mail de invitación, sin cables, y no vence cada 7 días.
Hace falta una cuenta de **Apple Developer**, con permiso de *Admin* o *App Manager*.

### C1. Registrar la app en Apple

1. En [developer.apple.com](https://developer.apple.com/account/resources/identifiers/list) > *Identifiers*, crear un **App ID** con el identificador
   `com.sofredigital.pmsMobile`.
2. En [App Store Connect](https://appstoreconnect.apple.com) > *Apps* > **+** > *Nueva app*:
   - Plataforma: iOS
   - Nombre: PMS mobile (o el nombre que se quiera mostrar)
   - Bundle ID: `com.sofredigital.pmsMobile`
   - SKU: cualquier texto, por ejemplo `pms-mobile`

### C2. Crear la clave de App Store Connect

1. En App Store Connect > *Usuarios y acceso* > *Integraciones* > *App Store Connect API*, generar una clave con rol **App Manager**.
2. Anotar el **Issuer ID** y el **Key ID**, y descargar el archivo `.p8`. Solo se puede descargar una vez.

### C3. Cargar la clave y la firma en Codemagic

1. En *Team settings* > *Integrations* > **Developer Portal** > *Connect*:
   - Nombre de la clave: **`PMS mobile`** (tiene que ser exactamente este, es el que usa `codemagic.yaml`)
   - Cargar el Issuer ID, el Key ID y el archivo `.p8`.
2. En *Team settings* > *codemagic.yaml settings* > **Code signing identities**:
   - Pestaña *iOS certificates*: **Generate certificate**, tipo *Apple Distribution*, con la clave `PMS mobile`. Guardar la contraseña que se elija.
   - Pestaña *iOS provisioning profiles*: **Fetch profiles** y elegir el perfil *App Store* de `com.sofredigital.pmsMobile`. Si no aparece, crearlo antes en developer.apple.com > *Profiles* (tipo *App Store Connect*), y volver a buscarlo.

### C4. Compilar y repartir

1. En Codemagic, lanzar el flujo **iOS · TestFlight**. Para que también arranque con los tags, mover en `codemagic.yaml` el bloque `triggering` del flujo `ios-sin-firmar` al flujo `ios-testflight`.
2. Al terminar, el `.ipa` sube solo a **TestFlight**. Apple lo procesa en unos minutos más.
3. En App Store Connect > la app > *TestFlight*, agregar a los testers:
   - **Internos** (usuarios del equipo en App Store Connect): lo ven enseguida, sin revisión de Apple.
   - **Externos** (cualquier mail): la primera vez Apple hace una revisión corta.
4. Cada tester instala la app **TestFlight** en el iPhone y acepta la invitación que le llega por mail.

### Si algo falla

- **"No matching profiles found":** falta el perfil de aprovisionamiento (C3.2), o el identificador del perfil no es `com.sofredigital.pmsMobile`.
- **"Integration ... not found":** la clave en Codemagic no se llama exactamente `PMS mobile`.
- **Error al subir a TestFlight:** falta crear la app en App Store Connect (C1.2).

---

## Número de versión

- La versión visible (`1.0.0`) está en `pubspec.yaml`, en la línea `version:`.
- El número de build lo pone Codemagic solo y aumenta en cada compilación.
