# Wallet UNSAAC — Sesión 3: Autentificacion con Firebase y sesion con BLoc

* **Estudiante:** Ronal Franklin Choquenaira Garcia

* **Curso:** Desarrollo de Software II (IF616BIN) — UNSAAC
* **Semestre:** 2026-II
* **Docente:** Mtro. Ing. Yover Collantes Valer

## 1. Pruebas de punto de partida

Ejecutar con `flutter test`. La salida esperada base era `+27: All tests passed!`, pero este proyecto ejecuta **46 pruebas** (`+46: All tests passed!`) al incluir los casos de los requerimientos **R1–R4** (edición, guardado, manejo de errores y filtros).

| Archivo de prueba (`test/`) | Cant. | Qué valida |
| :--- | :---: | :--- |
| `core/theme/app_theme_test.dart` | 3 | Color semilla en temas claro/oscuro y granate por defecto. |
| `features/wallet/data/repositories/in_memory_wallet_repository_test.dart` | 10 | CRUD en memoria, cálculo de saldo y actualización sin duplicados (R1). |
| `features/wallet/domain/entities/movement_test.dart` | 2 | Inmutabilidad y conservación de ID en `Movement.copyWith`. |
| `features/wallet/presentation/blocs/movements/movements_bloc_test.dart` | 20 | Estados del BLoC, errores sin pérdida de lista y filtros (R1–R4). |
| `features/wallet/presentation/blocs/movements/movements_state_test.dart` | 3 | Igualdad por valor de `MovementsReady`. |
| `features/wallet/presentation/cubits/balance_cubit_test.dart` | 3 | Estados `Loading`, `Success`, `Failure` y reintento. |
| `features/wallet/presentation/pages/wallet_home_page_test.dart` | 2 | Renderizado de saldo y movimientos en pantalla principal. |
| `features/wallet/presentation/pages/wallet_failure_snackbar_test.dart` | 2 | `SnackBar` de error y botón «Reintentar» (R3). |
| `widget_test.dart` | 1 | Construcción inicial de `WalletApp`. |
| **Total** | **46** | **Todas las pruebas aprobadas** |

## 2. Proveedor de Autentication habilitado y el aplicationId:

Autentificacion en firebase habilitado

![Autentication habilitado en firebase](docs/img/AutenticationFirebase.png)

Aplicacion con el ID

![Aplicacion Id](docs/img/Id.png)


## 3. Pasos para la configuracion de firebase
1. Abre Firebase Console.
2. selecciona el proyecto Firebase correspondiente a wallet UNSAAC.
3. Registra la aplicacion Android si todavia no esta registrada.
4. Usa el aplicationId real definido en android/app/build.gradle o android/app/build.Gradle.kts.

## 3.1 Habilitar Email/Password
1. En Firebase Console, entra a Authentication.
2. Abre Sign-in method.
3. Habilita el proveedor Email/Password.
4. Guarda los cambios.
5. Verifica que el proveedor aparezca habilitado en el mismo proyecto configurado para la aplicación.
Para el flujo de esta sesión no es necesario habilitar el inicio de sesión mediante enlace de correo.


## 3.2 configurar FlutterFire

El proyecto debe contar con `lib/firebase_options.dart`, generado para el proyecto Firebase correspondiente. Si necesitas regenerar la configuración, utiliza FlutterFire CLI siguiendo la documentación oficial:

- Agregar Firebase a una aplicación Flutter
- Autenticación con contraseña en Flutter

Verifica que `main.dart` inicialice Firebase con las opciones de la plataforma antes de ejecutar la aplicación.

## 3.3 Dependencias

En `pubspec.yaml` deben figurar las dependencias usadas por el proyecto. Para la guía de la Sesión 3:

```yaml
dependencies:
  firebase_core: ^5.1.0
  firebase_auth: ^7.0.1
```
## 4. Explicacion del modo local
Cuando la aplicación se ejecuta sin la integración real de Firebase, puede utilizar InMemoryAuthRepository, de acuerdo con la configuración del proyecto.

La cuenta de demostracion indicada por la guia es:
- Correo: studiante@unsaac.edu.pe
- Contraseña: wallet123

## 5. Tabla de errorres y Mensajes

|Situacion o codigo|Comportamiento esperado|
|:---:|:---:|
|operation-not-allowed| 	Informar que el proveedor Email/Password no está habilitado.|
|user-not-found | Mostrar un mensaje genérico de credenciales incorrectas.|
|wrong-password|	Mostrar el mismo mensaje genérico que para user-not-found.|
|network-request-failed|Informar que no se pudo conectar; revisar la conexión del emulador.|
|Código no reconocido|	Agruparlo como error desconocido y no exponer detalles internos.|
|   |  |

## 6. Pruebas
Ejecuta las verificaciones desde la raiz del proyecto
``` Bash
flutter analyze
flutter test
```
* Resultado de flutter analyze:  test
00:28 +85: All tests passed!   
* Pruebas aprobadas: +85
* Fecha de verificación: 05/12/2026


## 7. Lista de verificacion D2 Parcial

Marca cada punto únicamente después de comprobarlo en el proyecto:
- ✓ Registro, acceso y cierre funcionan con Firebase real o con el modo local.
- ✓ La sesión se restaura al reiniciar la aplicación.
- ✓ AuthGate muestra el acceso o la billetera según el estado.
- ✓ Los errores se presentan con mensajes comprensibles.
- ✓ Existen pruebas del BLoC y de widgets.
- ✓ flutter analyze termina sin observaciones.
- ✓ flutter test termina con todas las pruebas aprobadas.
- ✓ Este README documenta Firebase y el modo local.
- ✓ No se guardan contraseñas, tokens ni credenciales en el repositorio.


## 8. Retos de ampliacion

## 8.1. Reto 1 — Recuperación de contraseña (básico)


**Qué hace:** el login tiene el enlace «¿Olvidaste tu contraseña?». Abre un diálogo
que pide el correo, valida su formato y envía el evento `AuthPasswordResetRequested`.

**Mensaje genérico:** *«Si el correo está registrado, recibirás un enlace para
restablecer tu contraseña.»* Se muestra igual exista o no la cuenta:
`FirebaseAuthRepository` ignora `user-not-found` y `InMemoryAuthRepository` responde
igual para correos conocidos y desconocidos. Solo se informan errores que no filtran
información (formato inválido, sin conexión, demasiados intentos).

**Pruebas:** bloc (caso correcto y error) en `auth_retos_bloc_test.dart`; repositorio
local en `in_memory_auth_repository_test.dart`; widget en `auth_retos_widget_test.dart`.
Ninguna depende de Firebase.
![enlace abierto](docs/img/recuperacion.png)

## 8.2. Reto 2 — Perfil con nombre para mostrar (intermedio)
**Qué hace:** el menú de la billetera tiene «Editar perfil». La barra superior muestra
un avatar con la **inicial** y el **nombre**; el saludo de la pantalla usa el mismo nombre.

**¿Qué ocurre si el nombre está vacío?** No se puede guardar hasta que ingreses un nombre.

1. El formulario muestra «Escribe tu nombre.» y no permite enviar.
2. Si un nombre vacío llegara al repositorio, este lanza
   `AuthException(invalidDisplayName)`.
3. El bloc emite `AuthAuthenticated(usuarioAnterior, message: ...)`: el usuario conserva
   el nombre y la sesión.
4. Mientras una cuenta no tenga nombre, la interfaz muestra la parte local del correo
   (por ejemplo `nuevo` para `nuevo@unsaac.edu.pe`).

**Pruebas:** el `uid` no cambia (bloc y repositorio local), nombre vacío, fallo del
repositorio, ignorar el cambio sin sesión y un widget que verifica inicial y nombre
antes y después de editar.

## 8.3. Reto 3 — Mensajes de sesión y expiración (avanzado) 
**Qué hace:** la app distingue cuándo el usuario **cerró** la sesión y cuándo esta
**expiró**. Si expira, cierra las pantallas abiertas, muestra el login y un `SnackBar`
con la acción **«Volver a iniciar sesión»**.


**Pruebas:** bloc (expiración y cierre voluntario) y widget (aviso con acción y cierre
voluntario sin aviso).

**¿Por qué no se guarda el token en la app?**

1. **Una sola fuente de verdad.** El Firebase ya administra el ID token y el
   refresh token y los renueva solo. Guardar una copia (por ejemplo en
   `SharedPreferences`) puede quedar desincronizada: la app creería que hay sesión
   cuando el servidor ya la invalidó.
2. **Seguridad.** `SharedPreferences` no está cifrado; un token ahí puede ser leído o
   extraído de una copia de seguridad. Quien lo obtiene se hace pasar por el usuario.
3. **No hace falta.** La interfaz solo necesita saber si hay un `AuthUser?`. El bloc
   reacciona al stream y nunca toca el token.

## 9. Lista de D2 entrega parcial
|N° |Verificacion|cumple|
|---|---|---|
|1 |Registro, acceso y cierre funcionan con Firebase real o modo local |✓ |
|2| La sesión persiste al reiniciar la app|✓ |
| 3|AuthGate muestra login o billetera según el estado |✓|
|4|Los errores tienen mensajes comprensibles | ✓|
| 5|Existen pruebas del bloc y de widget |✕ |
| 6| flutter analyze y flutter test en verde|✓ |
| 7| README con configuración y modo local|✓ |
|8|Sin contraseñas, tokens ni credenciales en el repositorio|✕|
## 9. Declaración de uso de IA
Se utilizo IA para la revision de errores y generacion de ejemplos de los tres retos de ampliacion de la sesion 3 
