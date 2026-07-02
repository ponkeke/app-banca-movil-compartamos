import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/formatters.dart';

class BankCard extends StatelessWidget {
  final Map<String, dynamic> cuenta;
  final VoidCallback? onTap;
  const BankCard({super.key, required this.cuenta, this.onTap});

  @override
  Widget build(BuildContext context) {
    final saldo = (cuenta['saldo_capital'] ?? cuenta['saldo'] ?? 0).toDouble();
    final moneda = cuenta['moneda'] ?? 'PEN';
    final tipo = cuenta['tipo'] ?? 'AHORRO';
    final activoVal = cuenta['activo'];
    final estadoStr = (cuenta['estado'] as String? ?? '').toLowerCase();
    final isActiva = activoVal == true || activoVal == 1
        || (activoVal is String && activoVal.toLowerCase() == 'true')
        || estadoStr == 'activa' || estadoStr == 'activo';
    final estado = isActiva ? 'ACTIVA' : 'INACTIVA';

    final bgGradient = estado == 'ACTIVA'
        ? [AppColors.primaryDark, AppColors.primary, AppColors.secondary]
        : [AppColors.textTertiary, AppColors.textSecondary];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: bgGradient, begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 8)),
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                          child: PhosphorIcon(PhosphorIconsRegular.bank, color: Colors.white, size: 18),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tipo == 'AHORRO' ? 'Cuenta de Ahorros' : 'Cuenta Corriente',
                              style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.7), fontSize: 12, fontWeight: FontWeight.w500),
                            ),
                            Text(
                              moneda == 'PEN' ? 'Soles' : 'Dólares',
                              style: GoogleFonts.poppins(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (estado == 'ACTIVA' ? AppColors.success : AppColors.warning).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(estado,
                        style: GoogleFonts.poppins(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  Formatters.currency(saldo),
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text('Saldo disponible',
                  style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.6), fontSize: 12),
                ),
                if (onTap != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Ver movimientos',
                          style: GoogleFonts.poppins(color: Colors.white.withValues(alpha: 0.8), fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 4),
                          PhosphorIcon(PhosphorIconsRegular.caretRight, color: Colors.white.withValues(alpha: 0.8), size: 16),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
