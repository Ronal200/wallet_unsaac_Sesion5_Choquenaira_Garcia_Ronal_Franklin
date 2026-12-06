import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:wallet_unsaac/core/config/firebase_status.dart';

import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_bloc.dart';
import 'package:wallet_unsaac/features/auth/presentation/blocs/auth/auth_state.dart';
import 'package:wallet_unsaac/features/auth/presentation/pages/login_page.dart';

import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_bloc.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_state.dart';
import 'package:wallet_unsaac/features/wallet/presentation/blocs/movements/movements_event.dart';

import 'package:wallet_unsaac/features/wallet/presentation/pages/wallet_home_page.dart';

/// Decide qué pantalla corresponde según la sesión.
///
/// También escucha los errores de movimientos para que los SnackBars
/// puedan mostrarse aunque WalletHomePage todavía no esté construida.
///
/// Cuando la sesión expira (Reto 3) cierra las rutas abiertas y muestra
/// un SnackBar con la acción «Volver a iniciar sesión».
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.firebaseStatus,
  });

  final FirebaseStatus firebaseStatus;

  static String? _messageOf(AuthState state) => switch (state) {
        AuthAuthenticated(:final message) => message,
        AuthUnauthenticated(:final message) => message,
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) {
        final message = _messageOf(current);
        return message != null && message != _messageOf(previous);
      },
      listener: (context, state) {
        final message = _messageOf(state);

        if (message == null) return;

        final expired = state is AuthUnauthenticated && state.sessionExpired;
        final navigator = Navigator.of(context);

        // Si la sesión expira con diálogos o pantallas abiertas,
        // se vuelve a la raíz para que el usuario vea el acceso.
        if (expired) {
          navigator.popUntil((route) => route.isFirst);
        }

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(message),
              duration: expired
                  ? const Duration(seconds: 8)
                  : const Duration(seconds: 4),
              action: expired
                  ? SnackBarAction(
                      label: 'Volver a iniciar sesión',
                      onPressed: () {
                        navigator.popUntil((route) => route.isFirst);
                      },
                    )
                  : null,
            ),
          );
      },
      child: BlocListener<MovementsBloc, MovementsState>(
        listenWhen: (previous, current) =>
            current is MovementsFailure && previous != current,
        listener: (context, state) {
          if (state is! MovementsFailure) return;

          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.message),
                action: SnackBarAction(
                  label: 'Reintentar',
                  onPressed: () {
                    context.read<MovementsBloc>().add(
                          const MovementsStarted(),
                        );
                  },
                ),
              ),
            );
        },
        child: BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) => current is! AuthLoading,
          builder: (context, state) {
            return switch (state) {
              AuthInitial() || AuthLoading() => const _AuthSplash(),
              AuthAuthenticated(:final user) => WalletHomePage(
                  firebaseStatus: firebaseStatus,
                  user: user,
                ),
              AuthUnauthenticated() => LoginPage(
                  showDemoHint: !firebaseStatus.isReady,
                ),
            };
          },
        ),
      ),
    );
  }
}

/// Pantalla de recuperación de sesión.
class _AuthSplash extends StatelessWidget {
  const _AuthSplash();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 32,
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                Icons.account_balance_wallet_rounded,
                size: 34,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Wallet UNSAAC',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 18),
            const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Recuperando sesión...',
              style: TextStyle(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
