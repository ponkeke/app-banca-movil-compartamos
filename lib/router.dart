import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/splash/splash_screen.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'features/simulador/simulador_screen.dart';
import 'features/solicitud/solicitud_form_screen.dart';
import 'features/cuentas/cuentas_screen.dart';
import 'features/movimientos/movimientos_screen.dart';
import 'features/tarjetas/tarjetas_screen.dart';
import 'features/estado_credito/estado_credito_screen.dart';
import 'features/transferencia/transferencia_screen.dart';
import 'features/pago/pago_screen.dart';
import 'features/perfil/perfil_screen.dart';
import 'features/notificaciones/notificaciones_screen.dart';
import 'features/yape/yape_screen.dart';
import 'features/recargas/recargas_screen.dart';
import 'features/servicios/servicios_screen.dart';
import 'features/comprobante/comprobante_screen.dart';
import 'widgets/main_scaffold.dart';

Page<dynamic> _slideFade(Widget page) {
  return CustomTransitionPage<dynamic>(
    child: page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.03, 0);
      const end = Offset.zero;
      const curve = Curves.easeOutCubic;
      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      var fadeTween = Tween<double>(begin: 0, end: 1);
      return SlideTransition(
        position: animation.drive(tween),
        child: FadeTransition(
          opacity: animation.drive(fadeTween),
          child: child,
        ),
      );
    },
  );
}

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      final registering = state.matchedLocation == '/register';
      final isSplash = state.matchedLocation == '/splash';

      if (isSplash) {
        if (auth.isLoading) return null;
        return auth.isLoggedIn ? '/' : '/login';
      }

      if (!auth.isLoggedIn && !loggingIn && !registering) return '/login';
      if (auth.isLoggedIn && (loggingIn || registering)) return '/';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', pageBuilder: (_, __) => _slideFade(const SplashScreen())),
      GoRoute(path: '/login', pageBuilder: (_, __) => _slideFade(const LoginScreen())),
      GoRoute(path: '/register', pageBuilder: (_, __) => _slideFade(const RegisterScreen())),
      ShellRoute(
        builder: (_, __, child) => MainScaffold(child: child),
        routes: [
          GoRoute(path: '/', pageBuilder: (_, __) => _slideFade(const DashboardScreen())),
          GoRoute(path: '/cuentas', pageBuilder: (_, __) => _slideFade(const CuentasScreen())),
          GoRoute(path: '/cuentas/:codCuenta/movimientos', pageBuilder: (_, state) {
            final codCuenta = state.pathParameters['codCuenta']!;
            return _slideFade(MovimientosScreen(codCuenta: codCuenta));
          }),
          GoRoute(path: '/tarjetas', pageBuilder: (_, __) => _slideFade(const TarjetasScreen())),
          GoRoute(path: '/creditos', pageBuilder: (_, __) => _slideFade(const EstadoCreditoScreen())),
          GoRoute(path: '/notificaciones', pageBuilder: (_, __) => _slideFade(const NotificacionesScreen())),
          GoRoute(path: '/perfil', pageBuilder: (_, __) => _slideFade(const PerfilScreen())),
        ],
      ),
      GoRoute(path: '/transferir', pageBuilder: (_, __) => _slideFade(const TransferenciaScreen())),
      GoRoute(path: '/pagar', pageBuilder: (_, __) => _slideFade(const PagoScreen())),
      GoRoute(path: '/yape', pageBuilder: (_, __) => _slideFade(const YapeScreen())),
      GoRoute(path: '/recargas', pageBuilder: (_, __) => _slideFade(const RecargasScreen())),
      GoRoute(path: '/servicios', pageBuilder: (_, __) => _slideFade(const ServiciosScreen())),
      GoRoute(path: '/comprobantes', pageBuilder: (_, __) => _slideFade(const ComprobantesScreen())),
      GoRoute(path: '/simulador', pageBuilder: (_, __) => _slideFade(const SimuladorScreen())),
      GoRoute(path: '/solicitar', pageBuilder: (_, __) => _slideFade(const SolicitudFormScreen())),
    ],
  );
});
