import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/constants/app_colors.dart';
import '../core/services/api_service.dart';

String _fmt(double n) {
  return '${n < 0 ? "-" : ""}${n.abs().toStringAsFixed(2)}';
}

class UltimosMovimientos extends StatelessWidget {
  const UltimosMovimientos({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<dynamic>>(
      future: ApiService().getMovimientos(limit: 5),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
          );
        }
        if (snapshot.hasError || !snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }
        final movs = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Últimos movimientos',
                style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            ...movs.map((m) {
              final item = m as Map<String, dynamic>;
              final tipo = item['tipo'] ?? '';
              final concepto = item['concepto'] ?? '';
              final monto = (item['monto'] ?? 0).toDouble();
              final moneda = item['moneda'] ?? 'PEN';
              final fecha = item['fecha_operacion'] as String? ?? '';
              final isIngreso = tipo == 'DEPOSITO' || tipo == 'ABONO' || tipo == 'TRANSFERENCIA_ENTRANTE';
              final color = isIngreso ? AppColors.success : AppColors.error;
              final icon = isIngreso ? Icons.arrow_downward : Icons.arrow_upward;
              final pref = moneda == 'PEN' ? 'S/' : '\$';
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(icon, color: color, size: 16),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(concepto.isNotEmpty ? concepto : tipo,
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 13)),
                              Text(fecha.length >= 10 ? fecha.substring(0, 10) : '',
                                  style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 11)),
                            ],
                          ),
                        ),
                        Text('${isIngreso ? '+' : '-'}$pref ${_fmt(monto)}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13, color: color)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}
