import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

final movimientosProvider = FutureProvider.family.autoDispose<List<dynamic>, String>(
  (ref, codCuenta) => ApiService().getMovimientosPorCuenta(codCuenta),
);

String _fmt(double n) {
  return '${n < 0 ? "-" : ""}${n.abs().toStringAsFixed(2)}';
}

class MovimientosScreen extends ConsumerWidget {
  final String codCuenta;
  const MovimientosScreen({super.key, required this.codCuenta});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(movimientosProvider(codCuenta));

    return Scaffold(
      appBar: AppBar(title: const Text('Movimientos')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (movs) {
          if (movs.isEmpty) {
            return const Center(child: Text('Sin movimientos recientes'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: movs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 6),
            itemBuilder: (_, i) {
              final m = movs[i] as Map<String, dynamic>;
              final tipo = m['tipo'] ?? '';
              final concepto = m['concepto'] ?? '';
              final monto = (m['monto'] ?? 0).toDouble();
              final moneda = m['moneda'] ?? 'PEN';
              final fecha = m['fecha_operacion'] ?? '';
              final canal = m['canal'] ?? '';
              final fechaStr = fecha.length >= 10 ? fecha.substring(0, 10) : fecha;

              final isIngreso = tipo == 'DEPOSITO' || tipo == 'ABONO' || tipo == 'TRANSFERENCIA_ENTRANTE';
              final color = isIngreso ? AppColors.success : AppColors.error;
              final icon = isIngreso ? PhosphorIconsRegular.arrowFatDown : PhosphorIconsRegular.arrowFatUp;
              final pref = moneda == 'PEN' ? 'S/' : '\$';

              return Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: PhosphorIcon(icon, color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(concepto.isNotEmpty ? concepto : tipo,
                                style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text('$canal · $fechaStr',
                                style: GoogleFonts.poppins(
                                    color: AppColors.textSecondary, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text('${isIngreso ? '+' : '-'}$pref ${_fmt(monto)}',
                          style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700, fontSize: 15,
                              color: color)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
