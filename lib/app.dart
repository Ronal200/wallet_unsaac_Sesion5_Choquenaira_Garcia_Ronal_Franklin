import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wallet_unsaac/core/config/firebase_status.dart';
import 'package:wallet_unsaac/core/router/app_router.dart';
import 'package:wallet_unsaac/core/router/app_routes.dart';
import 'package:wallet_unsaac/core/theme/app_theme.dart';
import 'package:wallet_unsaac/core/theme/theme_cubit.dart';
import 'package:wallet_unsaac/core/theme/theme_preferences.dart';
import 'package:wallet_unsaac/core/theme/theme_state.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/data/repositories/in_memory_auth_repository.dart';
import 'package:wallet_unsaac/features/auth/domain/repositories/auth_repository.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_event.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/firestore_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/data/repositories/in_memory_wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';

/// Raíz de la aplicación.
///
/// Inyecta los repositorios, crea los blocs y monta `MaterialApp.router`.
/// Si Firebase está listo se usa Firestore; si no, el modo local en memoria.
/// Los parámetros opcionales permiten sustituir los repositorios en pruebas.
class WalletApp extends StatelessWidget {
  const WalletApp({
    super.key,
    required this.firebaseStatus,
    this.initialThemeMode = ThemeMode.system,
    this.themePreferences,
    this.repository,
    this.walletRepository,
    this.authRepository,
  });

  final FirebaseStatus firebaseStatus;
  final ThemeMode initialThemeMode;
  final ThemePreferences? themePreferences;

  /// Nombre usado por las pruebas de sesiones anteriores.
  final WalletRepository? repository;

  /// Nombre usado por las pruebas de navegación de la Sesión 4.
  final WalletRepository? walletRepository;
  final AuthRepository? authRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<WalletRepository>(
          create: (_) =>
              walletRepository ??
              repository ??
              (firebaseStatus.isReady
                  ? FirestoreWalletRepository()
                  : InMemoryWalletRepository()),
        ),
        RepositoryProvider<AuthRepository>(
          create: (_) =>
              authRepository ??
              (firebaseStatus.isReady
                  ? FirebaseAuthRepository()
                  : InMemoryAuthRepository()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            lazy: false,
            create: (context) =>
                AuthBloc(repository: context.read<AuthRepository>())
                  ..add(const AuthStarted()),
          ),
          BlocProvider<MovementsBloc>(
            lazy: false,
            create: (context) =>
                MovementsBloc(repository: context.read<WalletRepository>())
                  ..add(const MovementsStarted()),
          ),
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(
              initialMode: initialThemeMode,
              preferences: themePreferences,
            ),
          ),
        ],
        child: _WalletView(firebaseStatus: firebaseStatus),
      ),
    );
  }
}

class _WalletView extends StatefulWidget {
  const _WalletView({required this.firebaseStatus});

  final FirebaseStatus firebaseStatus;

  @override
  State<_WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<_WalletView> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final AppRouter _router;

  /// `true` mientras hubo una sesión iniciada desde el último cierre.
  bool _hadSession = false;

  @override
  void initState() {
    super.initState();
    _router = AppRouter(
      authBloc: context.read<AuthBloc>(),
      firebaseStatus: widget.firebaseStatus,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  /// Aislamiento entre usuarios en el cliente.
  ///
  /// Al cerrar sesión, el bloc vuelve a cargar: el repositorio de Firestore
  /// espera la siguiente sesión, así el usuario B nunca ve la lista en
  /// memoria del usuario A. Solo aplica en modo Firestore.
  void _onSessionChanged(BuildContext context, AuthState state) {
    if (state is AuthAuthenticated) {
      _hadSession = true;
      return;
    }

    if (state is AuthUnauthenticated && _hadSession) {
      _hadSession = false;
      if (widget.firebaseStatus.isReady) {
        context.read<MovementsBloc>().add(const MovementsStarted());
      }
    }
  }

  void _onAuthMessage(BuildContext context, AuthState state) {
    final message = _messageOf(state);
    if (message == null) return;
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;

    // Reto 2 / Reto 3 de S3: distingue «sesión expirada» de un aviso normal.
    final expired = state is AuthUnauthenticated && state.sessionExpired;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: Key(expired ? 'snack_session_expired' : 'snack_info'),
          content: Text(message),
          duration: expired
              ? const Duration(seconds: 8)
              : const Duration(seconds: 4),
          action: expired
              ? SnackBarAction(
                  label: 'Volver a iniciar sesión',
                  onPressed: () =>
                      _router.router.goNamed(AppRoutes.loginName),
                )
              : null,
        ),
      );
  }

  void _onMovementsFailure(BuildContext context, MovementsState state) {
    if (state is! MovementsFailure) return;
    final messenger = _messengerKey.currentState;
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(state.message),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () {
              context.read<MovementsBloc>().add(const MovementsStarted());
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) {
        return MaterialApp.router(
          title: 'Wallet UNSAAC',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(seedColor: themeState.seedColor),
          darkTheme: AppTheme.dark(seedColor: themeState.seedColor),
          themeMode: themeState.mode,
          scaffoldMessengerKey: _messengerKey,
          routerConfig: _router.router,
          builder: (context, child) {
            return MultiBlocListener(
              listeners: [
                BlocListener<AuthBloc, AuthState>(
                  listenWhen: (previous, current) {
                    final message = _messageOf(current);
                    return message != null && message != _messageOf(previous);
                  },
                  listener: _onAuthMessage,
                ),
                BlocListener<AuthBloc, AuthState>(
                  listener: _onSessionChanged,
                ),
                BlocListener<MovementsBloc, MovementsState>(
                  listenWhen: (previous, current) =>
                      current is MovementsFailure && previous != current,
                  listener: _onMovementsFailure,
                ),
              ],
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

String? _messageOf(AuthState state) => switch (state) {
  AuthAuthenticated(:final message) => message,
  AuthUnauthenticated(:final message) => message,
  _ => null,
};
