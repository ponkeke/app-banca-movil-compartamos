import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/credit_card_widget.dart';
import '../../widgets/skeleton_loader.dart';
import '../../widgets/section_header.dart';
import '../../widgets/gradient_button.dart';
import '../auth/auth_provider.dart';
import '../estado_credito/estado_credito_provider.dart';
import 'dashboard_provider.dart';

String _greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Buenos días';
  if (h < 18) return 'Buenas tardes';
  return 'Buenas noches';
}

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> with SingleTickerProviderStateMixin {
  bool _saldoVisible = true;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);
    Future.delayed(const Duration(milliseconds: 50), () {
      if (mounted) _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final dash = ref.watch(dashboardProvider);
    final creditoState = ref.watch(estadoCreditoProvider);

    final nextCuota = creditoState.cronogramaActual?.cuotas
        .where((c) => c.numero > creditoState.cuotasPagadas)
        .firstOrNull;

    return Scaffold(
      body: dash.isLoading
          ? _loadingView(auth.cliente)
          : RefreshIndicator(
              onRefresh: () async {
                await ref.read(dashboardProvider.notifier).refresh();
                await ref.read(estadoCreditoProvider.notifier).cargar();
              },
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _DashboardHeader(
                        cliente: auth.cliente,
                        saldo: dash.saldoDisponible,
                        noLeidas: dash.notificacionesNoLeidas,
                        saldoVisible: _saldoVisible,
                        onToggleSaldo: () => setState(() => _saldoVisible = !_saldoVisible),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),
                            CreditCardWidget(
                              dash: dash,
                              proximaCuotaMonto: nextCuota?.total,
                              nextCuotaNumero: nextCuota?.numero,
                            ),
                            const SizedBox(height: 20),
                            _QuickActions(),
                            const SizedBox(height: 20),
                            _RecentActivity(dash: dash),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  Widget _loadingView(dynamic cliente) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          const _HeaderSkeleton(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              children: [
                const SizedBox(height: 16),
                SkeletonLoader(height: 200, borderRadius: 20),
                const SizedBox(height: 20),
                SkeletonLoader(height: 180, borderRadius: 16),
                const SizedBox(height: 20),
                SkeletonLoader(height: 150, borderRadius: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  final dynamic cliente;
  final double saldo;
  final int noLeidas;
  final bool saldoVisible;
  final VoidCallback onToggleSaldo;

  const _DashboardHeader({
    required this.cliente,
    required this.saldo,
    required this.noLeidas,
    required this.saldoVisible,
    required this.onToggleSaldo,
  });

  @override
  Widget build(BuildContext context) {
    final initial = (cliente?.nombres ?? 'C').substring(0, 1).toUpperCase();
    final nombre = cliente?.nombreCompleto ?? 'Cliente';

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                    child: Text(initial,
                        style: GoogleFonts.poppins(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_greeting(),
                            style: GoogleFonts.poppins(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12, fontWeight: FontWeight.w400)),
                        const SizedBox(height: 2),
                        Text(nombre,
                            style: GoogleFonts.poppins(
                                color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 44, height: 44,
                    child: Stack(
                      children: [
                        IconButton(
                          icon: PhosphorIcon(PhosphorIconsRegular.bell,
                              color: Colors.white.withValues(alpha: 0.85), size: 22),
                          onPressed: () => context.go('/notificaciones'),
                          padding: EdgeInsets.zero,
                        ),
                        if (noLeidas > 0)
                          Positioned(
                            right: 4, top: 2,
                            child: Container(
                              width: 18, height: 18,
                              decoration: BoxDecoration(
                                color: AppColors.error,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              child: Center(
                                child: Text('$noLeidas',
                                    style: GoogleFonts.poppins(
                                        color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Saldo disponible',
                          style: GoogleFonts.poppins(
                              color: Colors.white.withValues(alpha: 0.6),
                              fontSize: 12, fontWeight: FontWeight.w400)),
                      const SizedBox(height: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: ScaleTransition(scale: animation, child: child),
                        ),
                        child: Text(
                          saldoVisible ? Formatters.currency(saldo) : 'S/ •••••',
                          key: ValueKey(saldoVisible),
                          style: GoogleFonts.poppins(
                              color: Colors.white, fontSize: 30, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: PhosphorIcon(
                      saldoVisible ? PhosphorIconsRegular.eye : PhosphorIconsRegular.eyeSlash,
                      color: Colors.white.withValues(alpha: 0.7), size: 22,
                    ),
                    onPressed: onToggleSaldo,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28), bottomRight: Radius.circular(28),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 48, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 44, height: 44,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12)),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: 80, height: 10, borderRadius: 5),
                  const SizedBox(height: 4),
                  SkeletonLoader(width: 140, height: 16, borderRadius: 6),
                ],
              ),
              const Spacer(),
              Container(width: 40, height: 40,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.12)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SkeletonLoader(width: 100, height: 10, borderRadius: 5),
          const SizedBox(height: 6),
          SkeletonLoader(width: 180, height: 28, borderRadius: 8),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  void _contactar(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: PhosphorIcon(PhosphorIconsRegular.headset,
                  color: AppColors.primary, size: 22),
            ),
            const SizedBox(width: 12),
            Text('Contactar asesor',
                style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: PhosphorIcon(PhosphorIconsRegular.phone,
                    color: AppColors.primary, size: 20),
              ),
              title: Text('(01) 123-4567',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
              subtitle: Text('Llámanos en horario de oficina',
                  style: GoogleFonts.poppins(fontSize: 12)),
            ),
            const Divider(height: 1),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: PhosphorIcon(PhosphorIconsRegular.envelope,
                    color: AppColors.primary, size: 20),
              ),
              title: Text('asesoria@compartamos.pe',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
              subtitle: Text('Te responderemos en 24 horas',
                  style: GoogleFonts.poppins(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cerrar',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Acciones rápidas'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 4,
          mainAxisSpacing: 18,
          childAspectRatio: 0.82,
          children: [
            _ActionItem(
              label: 'Transferir',
              icon: PhosphorIconsRegular.arrowsLeftRight,
              color: AppColors.actionTransfer,
              onTap: () => context.push('/transferir'),
            ),
            _ActionItem(
              label: 'Yape',
              icon: PhosphorIconsRegular.lightning,
              color: AppColors.actionYape,
              onTap: () => context.push('/yape'),
            ),
            _ActionItem(
              label: 'Recargar',
              icon: PhosphorIconsRegular.deviceMobile,
              color: AppColors.actionRecarga,
              onTap: () => context.push('/recargas'),
            ),
            _ActionItem(
              label: 'Servicios',
              icon: PhosphorIconsRegular.receipt,
              color: AppColors.actionServicio,
              onTap: () => context.push('/servicios'),
            ),
            _ActionItem(
              label: 'Solicitar',
              icon: PhosphorIconsRegular.filePlus,
              color: AppColors.actionSolicitar,
              onTap: () => context.push('/solicitar'),
            ),
            _ActionItem(
              label: 'Simular',
              icon: PhosphorIconsRegular.calculator,
              color: AppColors.actionSimular,
              onTap: () => context.push('/simulador'),
            ),
            _ActionItem(
              label: 'Comprob.',
              icon: PhosphorIconsRegular.fileText,
              color: AppColors.actionComprobante,
              onTap: () => context.push('/comprobantes'),
            ),
            _ActionItem(
              label: 'Contacto',
              icon: PhosphorIconsRegular.headset,
              color: AppColors.actionContactar,
              onTap: () => _contactar(context),
            ),
          ],
        ),
      ],
    );
  }
}

class _ActionItem extends StatefulWidget {
  final String label;
  final PhosphorIconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  State<_ActionItem> createState() => _ActionItemState();
}

class _ActionItemState extends State<_ActionItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.9 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 56, height: 56,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [widget.color, widget.color.withValues(alpha: 0.6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withValues(alpha: 0.25),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: PhosphorIcon(widget.icon, color: Colors.white, size: 24),
            ),
            const SizedBox(height: 6),
            Text(widget.label,
                style: GoogleFonts.poppins(
                    fontSize: 10, fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary, height: 1.1),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _RecentActivity extends ConsumerWidget {
  final DashboardState dash;
  const _RecentActivity({required this.dash});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Actividad reciente',
          actionLabel: 'Ver todo',
          onAction: () => context.go('/notificaciones'),
        ),
        if (dash.movimientos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 0.5),
            ),
            child: Column(
              children: [
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: PhosphorIcon(PhosphorIconsRegular.receipt,
                      size: 36, color: AppColors.primary.withValues(alpha: 0.4)),
                ),
                const SizedBox(height: 16),
                Text('Sin movimientos recientes',
                    style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('Aún no tienes actividad en tus cuentas.',
                    style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                GradientButton(
                  label: 'Solicitar crédito',
                  onPressed: () => context.push('/solicitar'),
                  height: 44,
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider, width: 0.5),
            ),
            child: Column(
              children: dash.movimientos.asMap().entries.map((e) {
                final m = e.value as Map<String, dynamic>;
                final tipo = m['tipo'] ?? '';
                final concepto = m['concepto'] ?? '';
                final monto = (m['monto'] ?? 0).toDouble();
                final moneda = m['moneda'] ?? 'PEN';
                final fecha = m['fecha_operacion'] as String? ?? '';
                final isIngreso = tipo == 'DEPOSITO' || tipo == 'ABONO' || tipo == 'TRANSFERENCIA_ENTRANTE' || tipo == 'YAPE_ENTRANTE';
                final color = isIngreso ? AppColors.success : AppColors.error;
                final pref = moneda == 'PEN' ? 'S/' : '\$';
                final montoStr = '${isIngreso ? '+' : '-'}$pref ${monto.abs().toStringAsFixed(2)}';
                final fechaStr = fecha.length >= 10 ? fecha.substring(0, 10) : fecha;

                PhosphorIconData iconForTipo(String t, String c) {
                  switch (t) {
                    case 'DEPOSITO':
                    case 'ABONO':
                      return PhosphorIconsRegular.arrowFatDown;
                    case 'TRANSFERENCIA':
                      return PhosphorIconsRegular.arrowSquareOut;
                    case 'TRANSFERENCIA_ENTRANTE':
                      return PhosphorIconsRegular.arrowSquareIn;
                    case 'YAPE':
                    case 'YAPE_ENTRANTE':
                      return PhosphorIconsRegular.lightning;
                    case 'PAGO_CREDITO':
                      return PhosphorIconsRegular.calendarCheck;
                    case 'RECARGA':
                      return PhosphorIconsRegular.deviceMobile;
                    case 'PAGO_SERVICIO':
                      return PhosphorIconsRegular.receipt;
                    case 'PAGO':
                      if (c.toLowerCase().contains('cuota')) return PhosphorIconsRegular.calendarCheck;
                      if (c.toLowerCase().contains('recarga') || c.toLowerCase().contains('celular')) return PhosphorIconsRegular.deviceMobile;
                      if (c.toLowerCase().contains('luz') || c.toLowerCase().contains('gasolina') || c.toLowerCase().contains('servicio')) return PhosphorIconsRegular.receipt;
                      return PhosphorIconsRegular.arrowSquareOut;
                    default:
                      return PhosphorIconsRegular.arrowSquareOut;
                  }
                }

                final activityIcon = iconForTipo(tipo, concepto);

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: e.key < dash.movimientos.length - 1
                      ? BoxDecoration(
                          border: Border(bottom: BorderSide(color: AppColors.divider, width: 0.5)),
                        )
                      : null,
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: PhosphorIcon(activityIcon, color: color, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(concepto.isNotEmpty ? concepto : tipo,
                                style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.textPrimary)),
                            const SizedBox(height: 2),
                            Text(fechaStr,
                                style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                          ],
                        ),
                      ),
                      Text(montoStr,
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700, fontSize: 15, color: color)),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
