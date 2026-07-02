import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/bank_card.dart';
import '../../widgets/error_state.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/section_header.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/summary_card.dart';
import 'cuentas_provider.dart';

class CuentasScreen extends ConsumerWidget {
  const CuentasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(cuentasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Cuentas')),
      body: RefreshIndicator(
        onRefresh: () => ref.read(cuentasProvider.notifier).refresh(),
        child: state.isLoading
            ? const LoadingCards(count: 4)
            : state.error != null
                ? ErrorState(
                    message: state.error!,
                    onRetry: () => ref.read(cuentasProvider.notifier).refresh(),
                  )
                : state.cuentas.isEmpty
                    ? _buildEmpty(context, ref)
                    : _buildCuentasList(context, ref, state),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context, WidgetRef ref) {
    return ListView(
      children: [
        Center(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(32, 48, 32, 48),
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
                      child: PhosphorIcon(PhosphorIconsRegular.bank, size: 30,
                          color: AppColors.primary),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text('No tienes cuentas bancarias',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontSize: 20, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 10),
                Text('Abre una cuenta de ahorros o corriente\ny empieza a gestionar tu dinero desde cualquier lugar.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
                const SizedBox(height: 28),
                SizedBox(
                  width: 220, height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => context.push('/solicitar'),
                    icon: PhosphorIcon(PhosphorIconsRegular.plusCircle, size: 20),
                    label: const Text('Solicitar cuenta'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCuentasList(
      BuildContext context, WidgetRef ref, CuentasState state) {
    final cuentasPen = state.cuentas.where((c) => c['moneda'] == 'PEN').toList();
    final saldoTotal = cuentasPen.fold<double>(
        0, (s, c) => s + (c['saldo_capital'] ?? c['saldo'] ?? 0).toDouble());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SummaryCard(
          label: 'Saldo total disponible',
          amount: Formatters.currency(saldoTotal),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: 'Tus cuentas'),
        ...state.cuentas.map((c) => BankCard(
          cuenta: c as Map<String, dynamic>,
          onTap: () => context.go(
              '/cuentas/${c['cod_cuenta_ahorro'] ?? c['id']}/movimientos'),
        )),
        const SizedBox(height: 8),
        CustomCard(
          onTap: () => context.go('/tarjetas'),
          child: ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const PhosphorIcon(PhosphorIconsRegular.creditCard, color: AppColors.primary),
            ),
            title: const Text('Mis Tarjetas'),
            subtitle: const Text('Líneas de crédito, límites y estado'),
            trailing: const PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 20),
        SectionHeader(title: 'Operaciones'),
        Row(
          children: [
            Expanded(
              child: CustomCard(
                padding: EdgeInsets.zero,
                onTap: () => context.push('/transferir'),
                child: const ListTile(
                  leading: PhosphorIcon(PhosphorIconsRegular.arrowsLeftRight, color: AppColors.primary),
                  title: Text('Transferir'),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomCard(
                padding: EdgeInsets.zero,
                onTap: () => context.push('/pagar'),
                child: const ListTile(
                  leading: PhosphorIcon(PhosphorIconsRegular.receipt, color: AppColors.primary),
                  title: Text('Pagar'),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
