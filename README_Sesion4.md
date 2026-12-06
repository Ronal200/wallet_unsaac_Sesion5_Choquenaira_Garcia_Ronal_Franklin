# Wallet UNSAAC — Sesión 4: Navegación protegida con GoRouter

Aplicativo de finanzas personales desarrollado en Flutter para el curso **Desarrollo de Software II (IF616BIN)**.

| Dato | Detalle |
| :--- | :--- |
| Estudiante | Ronal Franklin Choquenaira Garcia |
| Escuela | Ingeniería Informática y de Sistemas — UNSAAC |
| Semestre | 2026-II |
| Docente | Mtro. Ing. Yover Collantes Valer |
| Sesión | 4 — Navegación protegida con GoRouter |
| Entregable | D2 — flujo de autenticación completo con rutas protegidas y pruebas |
| Rama | `sesion-04` |
| Link repositorio|https://github.com/Ronal200/wallet-Unsaac_Sesion3_Choquenaira_Garcia_Ronal_Franklin/tree/sesion-04|

## 1. Objetivo de la sesión

Reemplazar la navegación imperativa (`Navigator`) por una navegación **declarativa con GoRouter**, proteger las pantallas privadas con un **guardián de sesión** (`redirect`) y demostrar el flujo con pruebas de navegación.

## 2. Tecnologías

| Herramienta | Versión |
| :--- | :--- |
| Flutter | 3.47.9 |
| Dart | 3.13.7 |
| go_router | 18.1.3 |
| flutter_bloc | 9.1.1 |
| bloc_test | 10.0.0 |
| firebase_auth | 7.0.1 |

## 3. Ejecución

```bash
git switch sesion-04
flutter pub get
flutter analyze
flutter test
flutter run
```

La aplicación funciona en modo local (repositorios en memoria) cuando Firebase no está configurado.

## 4. Archivos de la sesión

| Archivo | Acción | Propósito |
| :--- | :--- | :--- |
| `lib/core/router/app_routes.dart` | Creado | Constantes de rutas y nombres |
| `lib/core/router/go_router_refresh_stream.dart` | Creado | Adapta el stream de auth a `Listenable` |
| `lib/core/router/app_router.dart` | Creado | Tabla de rutas y guardián de sesión |
| `lib/features/auth/presentation/pages/splash_page.dart` | Creado | Espera mientras se resuelve la sesión |
| `lib/features/auth/presentation/pages/route_error_page.dart` | Creado | Página de error de rutas |
| `lib/features/navigation/presentation/widgets/shell_scaffold.dart` | Creado | Barra inferior y ramas con estado |
| `lib/features/navigation/presentation/pages/profile_page.dart` | Creado | Perfil y cierre de sesión |
| `lib/features/navigation/presentation/pages/settings_page.dart` | Creado | Ajustes con parámetro (Reto 3) |
| `lib/features/wallet/presentation/pages/movement_detail_page.dart` | Creado | Detalle con parámetro `:id` |
| `lib/app.dart` | Modificado | `MaterialApp.router` y escucha de mensajes |
| `lib/features/auth/presentation/pages/login_page.dart` | Modificado | `context.pushNamed` al registro |
| `lib/features/auth/presentation/pages/register_page.dart` | Modificado | `context.pop` / `goNamed` al volver |
| `lib/features/wallet/presentation/pages/wallet_home_page.dart` | Modificado | Abre el detalle con ruta nombrada |
| `lib/features/wallet/presentation/widgets/movement_tile.dart` | Modificado | Se añade `onTap` |
| `pubspec.yaml` | Modificado | Dependencia `go_router` |
| `test/navigation_test.dart` | Creado | Cinco pruebas de navegación |

## 5. Tabla de rutas

| Ruta | Nombre | Pantalla | Acceso |
| :--- | :--- | :--- | :--- |
| `/splash` | `splash` | `SplashPage` | Pública (arranque) |
| `/login` | `login` | `LoginPage` | Pública |
| `/register` | `register` | `RegisterPage` | Pública |
| `/home` | `home` | `WalletHomePage` (shell, rama 1) | Privada |
| `/profile` | `profile` | `ProfilePage` (shell, rama 2) | Privada |
| `/settings` | `settings` | `SettingsPage` (shell, rama 3) | Privada |
| `/settings/:section` | `settingsSection` | `SettingsSectionPage` | Privada |
| `/movement/:id` | `movementDetail` | `MovementDetailPage` | Privada |
| Cualquier otra | — | `RouteErrorPage` (`errorBuilder`) | — |

`initialLocation` es `/splash`. El enrutador se crea una sola vez en un `State` (no en `build`) y se libera con `dispose`.

## 6. Matriz de accesos

| Estado | `/splash` | `/login` | `/register` | `/home` | `/profile` | `/settings` | `/settings/cuenta` | `/settings/xyz` | `/movement/tx-001` | Ruta inválida |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| Sin sesión | Redirige a login | Permitido | Permitido | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Error |
| Con sesión | Redirige a home | Redirige a home | Redirige a home | Permitido | Permitido | Permitido | Permitido | Redirige a settings | Permitido | Error |
| Sesión expirada | Redirige a login | Permitido | Permitido | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Redirige a login | Error |
| Iniciando (`AuthInitial`) | Permitido | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash | Redirige a splash |
| Procesando (`AuthLoading`) | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta | Conserva la ruta |

### Lógica del guardián (`redirect`)

| Estado de `AuthBloc` | Decisión |
| :--- | :--- |
| `AuthInitial` | Redirige a `/splash` |
| `AuthLoading` | Conserva la ruta actual (el botón muestra la carga) |
| `AuthAuthenticated` | Redirige a `/home` si está en login, registro o splash |
| `AuthUnauthenticated` | Redirige a `/login` si intenta una ruta privada |

El guardián no redirige a la misma ruta, por lo que no se generan bucles. Solo decide la ruta; no muestra mensajes.

> **Seguridad:** el guardián controla la interfaz, no los datos. La autorización real de la información debe aplicarse en el backend.

## 7. refreshListenable


GoRouter necesita un `Listenable` para detectar cambios, pero `AuthBloc` utiliza un `Stream`. Para solucionar esto, se creó `GoRouterRefreshStream`, que conecta ambos y avisa a GoRouter cada vez que cambia el estado de autenticación.

Así, cuando el usuario inicia o cierra sesión, la navegación se actualiza automáticamente, sin tener que llamar a `context.go` desde cada pantalla.

También se cancela la suscripción en `dispose()` para evitar que el listener siga activo cuando ya no se necesita.

## 8. Diferencia entre `go`, `push` y `pop`

| Método | Efecto | Uso en el proyecto |
| :--- | :--- | :--- |
| `go` / `goNamed` | **Reemplaza** la ubicación actual | Volver al login desde un registro abierto por URL |
| `push` / `pushNamed` | **Apila** una pantalla sobre la actual | Login → Registro; Billetera → Detalle |
| `pop` | **Vuelve** a la pantalla anterior de la pila | Botón de volver del detalle y del registro |

## 9. Pruebas de navegación

Archivo `test/navigation_test.dart`, con `WalletApp` y `FakeAuthRepository`. Las pruebas obtienen el enrutador con `GoRouter.of(context)` y navegan por URL.

| N.º | Prueba | Resultado esperado |
| :--- | :--- | :--- |
| 1 | Sin sesión, `/home` | Redirige a `/login` |
| 2 | Con sesión, `/login` | Redirige a `/home` |
| 3 | Cierre de sesión desde el perfil | Vuelve a `/login` |
| 4 | `/movement/tx-001` | Muestra el detalle con el parámetro |
| 5 | Ruta inexistente | Muestra la página de error |

```bash
flutter test test/navigation_test.dart   # +5: All tests passed!
flutter test                             # suite completa
```
![Prueba ](docs/img/tallerNavegacion.png)

## 10. Retos de ampliación

### Reto 1 — Enlace profundo a un movimiento (básico)
- Esquema `wallet://app/movement/tx-001` declarado con un `intent-filter` en `AndroidManifest.xml`.
- Con sesión abre el detalle; sin sesión el guardián redirige al login.
- Prueba desde fuera de la app: primero busca esta ubicacion: C:\Users\"TU USUARIO"\AppData\Local\Android\Sdk\platform-tools Luego ejecuta el siguiente comando en el cmd
  ```bash
  adb shell am start -a android.intent.action.VIEW -d "wallet://app/movement/tx-001" pe.edu.unsaac.wallet_unsaac
  ```
  ![Prueba ](docs/img/prueba.jpg)
- Pruebas: `test/deep_link_test.dart`.
  ![Prueba ](docs/img/testLinks.png)

### Reto 2 — Sesión expirada (intermedio)

- Si Firebase detecta que la sesión terminó mientras el usuario está en `/profile`, la aplicación lo redirige automáticamente a `/login`.
- Se diferencia una sesión expirada de un cierre voluntario. Solo cuando expira aparece el mensaje **«Tu sesión expiró…»** con la opción **«Volver a iniciar sesión»**.
- Las pruebas se encuentran en `test/session_expired_test.dart`.

**¿Por qué el token no se guarda en la app?**

Porque Firebase Auth se encarga de administrar los tokens. La aplicación solo escucha los cambios de sesión mediante `authStateChanges()`, evitando almacenar y manipular los tokens directamente. Esto ayuda a proteger la información del usuario y sigue las recomendaciones de seguridad de OWASP (*Authentication Cheat Sheet*).
![Prueba ](docs/img/reto2.png)

### Reto 3 — Ruta de ajustes con parámetros (avanzado)

- Se agregó una tercera sección `/settings` al menú de navegación, con subrutas para cada apartado.
- Se definieron tres secciones válidas: `cuenta`, `privacidad` y `tema`.
- La navegación se realiza mediante `goNamed` y `pathParameters`. Si se ingresa una sección no válida, la aplicación redirige a `/settings`.
- Se utilizó `StatefulShellRoute.indexedStack` para conservar el estado de las tres secciones al cambiar de una a otra.
- Las pruebas automatizadas se encuentran en `test/settings_test.dart`.
![Prueba ](docs/img/reto3.png)

## 11. Decisiones de diseño

- **Rutas centralizadas:** `AppRoutes` evita cadenas mágicas; `'/home'`, `'/login'` y `'/register'` solo aparecen en `app_routes.dart` y en el enrutador.
- **`redirect` reemplaza a `AuthGate`:** el guardián decide la ruta; ya no hace falta una pantalla intermedia que elija entre login y billetera.
- **`Loading` no redirige:** durante el envío de un formulario desmontaría la pantalla y se perdería lo escrito.
- **El shell organiza la interfaz, no protege:** el acceso lo decide `redirect`; los datos los protege el backend.
- **El enrutador no se crea en `build`:** cada reconstrucción crearía uno nuevo y perdería la pila y el estado de las pestañas.
- **Pantallas sin navegación manual:** el perfil solo envía `AuthLogoutRequested`; el registro no se cierra a mano al autenticarse, la redirección lo reemplaza.

## 12. Lista de verificación de D2

- [✓] Registro, acceso y cierre de sesión funcionan.
- [✓] Sesión persistente al reiniciar.
- [✓] Rutas protegidas con `redirect`.
- [✓] `refreshListenable` conectado.
- [✓] `MaterialApp.router` estable.
- [x] Shell con navegación inferior.
- [✓] Detalle con parámetro.
- [x] Página de error.
- [✓] Cinco pruebas de navegación.
- [✓] Suite completa en verde.
- [✓] `flutter analyze` sin observaciones.
- [✓] README y matriz de accesos, sin credenciales.

## 13. Declaración de uso de IA
se utilizo claude para poder solocionar los problemas dados durante el desarrollo de la guia sesion 4 y los tres retos, para generar ejemplos de implementacion y asi tener una idea de como desarrollar cada reto correctamente. y otro se tilizo tambien para poder ubicar la ubicacion exacta de cada archivo.dart.

