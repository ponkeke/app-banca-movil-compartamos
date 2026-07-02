import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/notification_tile.dart';
import 'notificaciones_provider.dart';

class NotificacionesScreen extends ConsumerStatefulWidget {
  const NotificacionesScreen({super.key});

  @override
  ConsumerState<NotificacionesScreen> createState() => _NotificacionesScreenState();
}

class _NotificacionesScreenState extends ConsumerState<NotificacionesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final state = ref.read(notificacionesProvider);
      if (state.noLeidas > 0) {
        ref.read(notificacionesProvider.notifier).marcarTodasLeidas();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificacionesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          if (state.noLeidas > 0)
            TextButton(
              onPressed: () =>
                  ref.read(notificacionesProvider.notifier).marcarTodasLeidas(),
              child: const Text('Marcar todas leídas'),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(notificacionesProvider.notifier).cargar(),
        child: _buildBody(context, ref, state),
      ),
    );
  }

  Widget _buildBody(
      BuildContext context, WidgetRef ref, NotificacionesState state) {
    if (state.isLoading) {
      return const LoadingCards(count: 5);
    }
    if (state.error != null) {
      return ErrorState(
        message: state.error!,
        onRetry: () => ref.read(notificacionesProvider.notifier).cargar(),
      );
    }
    if (state.notificaciones.isEmpty) {
      return ListView(
        children: [
          Center(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 120, height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.06),
                        ),
                      ),
                      Container(
                        width: 90, height: 90,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.12),
                        ),
                      ),
                      Container(
                        width: 60, height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: PhosphorIcon(PhosphorIconsRegular.bell, size: 30,
                            color: AppColors.primary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('Todo al día',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 20, fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  Text('No tienes notificaciones pendientes.\nTe avisaremos cuando haya novedades.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                          fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: state.notificaciones.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final n = state.notificaciones[i];
        final (icon, color) = _tipoData(n.tipo);
        return NotificationTile(
          icon: icon,
          title: n.titulo,
          message: n.mensaje,
          date: Formatters.dateTime(n.createdAt),
          color: color,
          isRead: n.leida,
          onTap: () {
            if (!n.leida) {
              ref.read(notificacionesProvider.notifier).marcarComoLeida(n.id);
            }
          },
        );
      },
    );
  }

  (PhosphorIconData, Color) _tipoData(String tipo) {
    switch (tipo) {
      case 'aprobado':
        return (PhosphorIconsRegular.checkCircle, AppColors.success);
      case 'rechazado':
        return (PhosphorIconsRegular.xCircle, AppColors.error);
      case 'pago_proximo':
        return (PhosphorIconsRegular.coin, AppColors.warning);
      case 'pago_realizado':
        return (PhosphorIconsRegular.checkCircle, AppColors.success);
      case 'cronograma':
        return (PhosphorIconsRegular.calendar, AppColors.primary);
      default:
        return (PhosphorIconsRegular.bell, AppColors.primary);
    }
  }
}
