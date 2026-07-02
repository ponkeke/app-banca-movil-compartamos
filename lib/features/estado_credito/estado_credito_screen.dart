import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../core/utils/formatters.dart';
import '../cuentas/cuentas_provider.dart';
import '../dashboard/dashboard_provider.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/credit_progress.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_header.dart';
import 'estado_credito_provider.dart';

final _pagoCuotaLoading = StateProvider<String?>((ref) => null);

class EstadoCreditoScreen extends ConsumerWidget {
  const EstadoCreditoScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(estadoCreditoProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Créditos')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(estadoCreditoProvider.notifier).cargar(),
        child: state.isLoading
            ? const LoadingCards(count: 4)
            : state.error != null
                ? ErrorState(
                    message: state.error!,
                    onRetry: () => ref.read(estadoCreditoProvider.notifier).cargar(),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (state.creditosActivos.isNotEmpty) ...[
                        _CreditProgressCard(state: state),
                        const SizedBox(height: 16),
                        SectionHeader(title: 'Cronograma de pagos'),
                        if (state.cronogramaActual != null) ...[
                          _CronogramaCard(state: state),
                        ],
                        const SizedBox(height: 20),
                      ],
                      SectionHeader(title: 'Solicitudes'),
                      const SizedBox(height: 4),
                      if (state.solicitudes.isEmpty)
                        _EmptyCard()
                      else
                        ...state.solicitudes
                            .map((s) => _SolicitudCard(solicitud: s)),
                    ],
                  ),
      ),
    );
  }
}

class _CreditProgressCard extends StatelessWidget {
  final EstadoCreditoState state;
  const _CreditProgressCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final credito = state.creditosActivos.first;
    final nextCuota = state.cronogramaActual?.cuotas
        .where((c) => c.numero > state.cuotasPagadas)
        .firstOrNull;

    final pct = state.progresoCredito;
    final progressColor = pct > 0.6
        ? AppColors.success
        : pct > 0.3
            ? AppColors.warning
            : AppColors.primary;

    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Crédito activo',
                  style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text('ACTIVO',
                    style: GoogleFonts.poppins(
                        color: AppColors.success, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(Formatters.currency(credito.monto),
              style: GoogleFonts.poppins(
                  fontSize: 26, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          Text('${credito.plazoMeses} meses · ${(credito.tasa * 100).toStringAsFixed(1)}% TEA · Cuota ${Formatters.currency(credito.cuota)}',
              style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Progreso de pago',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
              Text('${(pct * 100).toStringAsFixed(0)}% · ${state.cuotasPagadas}/${state.totalCuotas} cuotas',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: progressColor)),
            ],
          ),
          const SizedBox(height: 6),
          CreditProgress(value: pct, color: progressColor),
          if (nextCuota != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.warning.withValues(alpha: 0.2)),
              ),
                child: Row(
                  children: [
                    const PhosphorIcon(PhosphorIconsRegular.calendar, color: AppColors.warning, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Próxima cuota',
                            style: GoogleFonts.poppins(
                                color: AppColors.warning, fontSize: 12, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        Text('Cuota ${nextCuota.numero}: ${Formatters.currency(nextCuota.capital + nextCuota.interes)}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('PENDIENTE',
                        style: GoogleFonts.poppins(
                            color: AppColors.warning, fontSize: 10, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DelayedAnimation extends StatefulWidget {
  final int delayMs;
  final Widget child;
  const _DelayedAnimation({required this.delayMs, required this.child});

  @override
  State<_DelayedAnimation> createState() => _DelayedAnimationState();
}

class _DelayedAnimationState extends State<_DelayedAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    Future.delayed(Duration(milliseconds: widget.delayMs), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

class _CronogramaCard extends ConsumerWidget {
  final EstadoCreditoState state;
  const _CronogramaCard({required this.state});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cron = state.cronogramaActual!;
    final credito = state.creditosActivos.first;
    final loadingCuota = ref.watch(_pagoCuotaLoading);

    return Column(
      children: [
        _DelayedAnimation(
          delayMs: 0,
          child: CustomCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(child: _Stat(label: 'Total a pagar', value: Formatters.currency(cron.totalPagar))),
                Container(width: 1, height: 32, color: AppColors.divider),
                Expanded(child: _Stat(label: 'Intereses', value: Formatters.currency(cron.totalInteres))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...cron.cuotas.asMap().entries.map((e) {
          final cuota = e.value;
          final i = e.key;
          final isPagada = cuota.pagada;
          final isNext = cuota.numero == state.cuotasPagadas + 1 && !isPagada;
          final estadoColor = isPagada ? AppColors.success : isNext ? AppColors.warning : AppColors.textSecondary;

          return _DelayedAnimation(
            delayMs: 80 + i * 60,
            child: Container(
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: isNext ? AppColors.warning.withValues(alpha: 0.04) : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isNext ? AppColors.warning.withValues(alpha: 0.3) : AppColors.divider,
                  width: isNext ? 1.5 : 0.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8, offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 32, height: 32,
                                decoration: BoxDecoration(
                                  color: isPagada ? AppColors.success.withValues(alpha: 0.1)
                                      : isNext ? AppColors.warning.withValues(alpha: 0.1)
                                      : AppColors.primary.withValues(alpha: 0.05),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                  child: isPagada
                      ? const PhosphorIcon(PhosphorIconsRegular.checkCircle, color: AppColors.success, size: 18)
                                      : Text('${cuota.numero}',
                                          style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.w700, fontSize: 14,
                                              color: isNext ? AppColors.warning : AppColors.textSecondary)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Cuota ${cuota.numero}',
                                      style: GoogleFonts.poppins(
                                          fontWeight: FontWeight.w600, fontSize: 14,
                                          color: AppColors.textPrimary)),
                                  Text(isPagada ? 'Pagada' : isNext ? 'Próximo vencimiento' : 'Pendiente',
                                      style: GoogleFonts.poppins(
                                          fontSize: 11, color: estadoColor)),
                                ],
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              if (!isPagada)
                                Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: loadingCuota == cuota.id
                                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                      : GestureDetector(
                                          onTap: () => _pagarCuota(context, ref, credito.id, cuota),
                                          child: Text('Pagar',
                                              style: GoogleFonts.poppins(
                                                  color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700)),
                                        ),
                                ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: estadoColor.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(isPagada ? 'Pagada' : isNext ? 'Pendiente' : '',
                                    style: GoogleFonts.poppins(
                                        fontSize: 10, fontWeight: FontWeight.w700, color: estadoColor)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Chip('Capital', Formatters.currency(cuota.capital)),
                          const SizedBox(width: 8),
                          _Chip('Interés', Formatters.currency(cuota.interes)),
                          const SizedBox(width: 8),
                          _Chip('Importe', Formatters.currency(cuota.total)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _pagarCuota(BuildContext context, WidgetRef ref, String creditoId, dynamic cuota) async {
    try {
      final cuentas = await ApiService().getCuentas();
      if (!context.mounted) return;
      if (cuentas.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No tienes cuentas disponibles'), backgroundColor: AppColors.error),
        );
        return;
      }

      final cuentaSel = await showModalBottomSheet<Map<String, dynamic>>(
        context: context,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
        builder: (ctx) => _CuentaSelectorSheet(cuentas: cuentas.cast<Map<String, dynamic>>()),
      );
      if (cuentaSel == null || !context.mounted) return;

      ref.read(_pagoCuotaLoading.notifier).state = cuota.id;
      await ApiService().pagarCuota(
        cuentaOrigenId: cuentaSel['id'],
        creditoId: creditoId,
        cuotaId: cuota.id,
      );
      if (!context.mounted) return;

      ref.invalidate(cuentasProvider);
      ref.invalidate(dashboardProvider);
      ref.read(estadoCreditoProvider.notifier).cargar();
      HapticFeedback.heavyImpact();

      if (!context.mounted) return;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: const Icon(Icons.check_circle, color: AppColors.success, size: 48),
              ),
              const SizedBox(height: 16),
              Text('Cuota pagada', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text(Formatters.currency(cuota.total),
                  style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.success)),
              const SizedBox(height: 4),
              Text('Cuota ${cuota.numero} - ${(cuota.capital / cuota.total * 100).toStringAsFixed(0)}% capital',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
            ],
          ),
          actions: [
            GradientButton(
              label: 'Continuar',
              icon: PhosphorIconsRegular.check,
              onPressed: () {
                Navigator.pop(ctx);
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted) context.go('/');
                });
              },
              height: 44,
            ),
          ],
        ),
      );
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error de conexión'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (context.mounted) ref.read(_pagoCuotaLoading.notifier).state = null;
    }
  }
}

class _CuentaSelectorSheet extends StatelessWidget {
  final List<Map<String, dynamic>> cuentas;
  const _CuentaSelectorSheet({required this.cuentas});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(4)),
            ),
          ),
          const SizedBox(height: 16),
          Text('Seleccionar cuenta', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ...cuentas.map((c) {
            final saldo = (c['saldo_capital'] ?? 0).toDouble();
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const PhosphorIcon(PhosphorIconsRegular.bank, color: AppColors.primary),
                ),
                title: Text(c['cod_cuenta_ahorro'] ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                subtitle: Text('S/ ${saldo.toStringAsFixed(2)} disponible', style: GoogleFonts.poppins(fontSize: 13)),
                trailing: const PhosphorIcon(PhosphorIconsRegular.caretRight, size: 16),
                onTap: () => Navigator.pop(context, c),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final String value;
  const _Chip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(value,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 12, color: AppColors.textPrimary)),
            Text(label,
                style: GoogleFonts.poppins(fontSize: 9, color: AppColors.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: AppColors.textPrimary)),
        Text(label,
            style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }
}

class _SolicitudCard extends StatelessWidget {
  final dynamic solicitud;
  const _SolicitudCard({required this.solicitud});

  @override
  Widget build(BuildContext context) {
    final color = solicitud.estado == 'APROBADO'
        ? AppColors.success
        : solicitud.estado == 'RECHAZADO'
            ? AppColors.error
            : AppColors.warning;
    final icon = solicitud.estado == 'APROBADO'
        ? PhosphorIconsRegular.checkCircle
        : solicitud.estado == 'RECHAZADO'
            ? PhosphorIconsRegular.xCircle
            : PhosphorIconsRegular.hourglass;

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: PhosphorIcon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(Formatters.currency(solicitud.monto),
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16)),
                    Text(solicitud.destino,
                        style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(solicitud.estado,
                    style: GoogleFonts.poppins(color: color, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          if (solicitud.motivoRechazo != null &&
              solicitud.motivoRechazo.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.error.withValues(alpha: 0.15)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: AppColors.error, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(solicitud.motivoRechazo,
                        style: GoogleFonts.poppins(color: AppColors.error, fontSize: 12, height: 1.4)),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(Formatters.date(solicitud.createdAt),
              style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.inbox_outlined,
                color: AppColors.textSecondary.withValues(alpha: 0.4), size: 48),
            const SizedBox(height: 12),
            Text('No tiene solicitudes',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}
