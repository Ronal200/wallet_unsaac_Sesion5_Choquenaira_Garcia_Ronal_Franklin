// ignore_for_file: prefer_initializing_formals
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/router/go_router_refresh_stream.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/register_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/route_error_page.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/splash_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/pages/profile_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/pages/settings_page.dart';
import 'package:wallet_unsaac/features/navigation/presentation/widgets/shell_scaffold.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/movement_detail_page.dart';
import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Configuración declarativa de rutas y guardián de sesión.
///
/// El `redirect` es la única autoridad de acceso: si no hay sesión, cualquier
/// ruta privada termina en `/login`; si hay sesión, `/login`, `/register` y
/// `/splash` terminan en `/home`.
class AppRouter {
  AppRouter({
    required AuthBloc authBloc,
    required FirebaseStatus firebaseStatus,
  }) : _authBloc = authBloc,
       _firebaseStatus = firebaseStatus {
    _refresh = GoRouterRefreshStream(authBloc.stream);
    router = GoRouter(
      initialLocation: AppRoutes.splash,
      refreshListenable: _refresh,
      redirect: _redirect,
      routes: _routes(),
      errorBuilder: (context, state) => RouteErrorPage(
        error: state.error?.toString() ?? 'La ruta solicitada no existe.',
      ),
    );
  }

  final AuthBloc _authBloc;
  final FirebaseStatus _firebaseStatus;

  late final GoRouter router;
  late final GoRouterRefreshStream _refresh;

  /// Decide la ruta efectiva después de cada evento de autenticación.
  String? _redirect(BuildContext context, GoRouterState state) {
    final authState = _authBloc.state;
    final location = state.matchedLocation;
    final isSplash = location == AppRoutes.splash;
    final isAuthPage =
        location == AppRoutes.login || location == AppRoutes.register;

    if (authState is AuthInitial) {
      return isSplash ? null : AppRoutes.splash;
    }

    // Loading puede ser el arranque o el envío de un formulario. En ambos casos
    // se conserva la pantalla actual; el botón del formulario muestra la carga.
    if (authState is AuthLoading) return null;

    if (authState is AuthAuthenticated) {
      return (isSplash || isAuthPage) ? AppRoutes.home : null;
    }

    if (authState is AuthUnauthenticated) {
      return isAuthPage ? null : AppRoutes.login;
    }

    return null;
  }

  List<RouteBase> _routes() {
    return [
      GoRoute(
        path: AppRoutes.splash,
        name: AppRoutes.splashName,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.login,
        name: AppRoutes.loginName,
        builder: (context, state) =>
            LoginPage(showDemoHint: !_firebaseStatus.isReady),
      ),
      GoRoute(
        path: AppRoutes.register,
        name: AppRoutes.registerName,
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: AppRoutes.movementDetail,
        name: AppRoutes.movementDetailName,
        builder: (context, state) =>
            MovementDetailPage(id: state.pathParameters['id'] ?? ''),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                name: AppRoutes.homeName,
                builder: (context, state) => BlocBuilder<AuthBloc, AuthState>(
                  // Mientras hay una operación en curso (por ejemplo, editar
                  // el nombre) se conserva el último usuario autenticado.
                  buildWhen: (previous, current) => current is! AuthLoading,
                  builder: (context, authState) => WalletHomePage(
                    firebaseStatus: _firebaseStatus,
                    user: authState is AuthAuthenticated
                        ? authState.user
                        : null,
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                name: AppRoutes.profileName,
                builder: (context, state) => const ProfilePage(),
              ),
            ],
          ),
          // Reto 3: tercera rama con subruta /settings/:section.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.settingsName,
                builder: (context, state) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: ':section',
                    name: AppRoutes.settingsSectionName,
                    redirect: (context, state) =>
                        AppRoutes.settingsSections.contains(
                          state.pathParameters['section'],
                        )
                        ? null
                        : AppRoutes.settings,
                    builder: (context, state) => SettingsSectionPage(
                      section: state.pathParameters['section'] ?? '',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ];
  }

  void dispose() {
    _refresh.dispose();
    router.dispose();
  }
}
