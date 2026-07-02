import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../core/constants/app_colors.dart';
import '../features/notificaciones/notificaciones_provider.dart';

class MainScaffold extends ConsumerWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    final notifState = ref.watch(notificacionesProvider);
    final noLeidas = notifState.noLeidas;

    int currentIndex = 0;
    if (location == '/cuentas') {
      currentIndex = 1;
    } else if (location == '/creditos') {
      currentIndex = 2;
    } else if (location == '/notificaciones') {
      currentIndex = 3;
    } else if (location == '/perfil') {
      currentIndex = 4;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
            child: NavigationBar(
              selectedIndex: currentIndex,
              animationDuration: const Duration(milliseconds: 350),
              backgroundColor: Colors.transparent,
              elevation: 0,
              indicatorColor: AppColors.primary.withValues(alpha: 0.10),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              height: 62,
              onDestinationSelected: (index) {
                HapticFeedback.selectionClick();
                switch (index) {
                  case 0: context.go('/');
                  case 1: context.go('/cuentas');
                  case 2: context.go('/creditos');
                  case 3: context.go('/notificaciones');
                  case 4: context.go('/perfil');
                }
              },
              destinations: [
                NavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.house, size: 22),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.house, size: 22),
                  label: 'Inicio',
                ),
                NavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.bank, size: 22),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.bank, size: 22),
                  label: 'Cuentas',
                ),
                NavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.creditCard, size: 22),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.creditCard, size: 22),
                  label: 'Créditos',
                ),
                NavigationDestination(
                  icon: noLeidas > 0
                      ? Badge(
                          label: Text('$noLeidas', style: const TextStyle(fontSize: 10)),
                          child: PhosphorIcon(PhosphorIconsRegular.bell, size: 22),
                        )
                      : PhosphorIcon(PhosphorIconsRegular.bell, size: 22),
                  selectedIcon: noLeidas > 0
                      ? Badge(
                          label: Text('$noLeidas', style: const TextStyle(fontSize: 10)),
                          child: PhosphorIcon(PhosphorIconsFill.bell, size: 22),
                        )
                      : PhosphorIcon(PhosphorIconsFill.bell, size: 22),
                  label: 'Notificaciones',
                ),
                NavigationDestination(
                  icon: PhosphorIcon(PhosphorIconsRegular.user, size: 22),
                  selectedIcon: PhosphorIcon(PhosphorIconsFill.user, size: 22),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
