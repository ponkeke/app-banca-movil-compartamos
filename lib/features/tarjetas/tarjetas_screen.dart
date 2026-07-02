import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';

final tarjetasProvider = FutureProvider<List<dynamic>>((ref) {
  return ApiService().getTarjetas();
});

String _fmt(double n) => n.toStringAsFixed(2);

class TarjetasScreen extends ConsumerWidget {
  const TarjetasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(tarjetasProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mis Tarjetas')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (tarjetas) {
          if (tarjetas.isEmpty) {
            return const Center(child: Text('No tienes tarjetas registradas'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: tarjetas.map((t) {
              final card = t as Map<String, dynamic>;
              final linea = (card['linea_credito'] ?? 0).toDouble();
              final usado = (card['saldo_utilizado'] ?? 0).toDouble();
              final disponible = linea - usado;
              final pct = linea > 0 ? (usado / linea) * 100 : 0.0;
              final barColor = pct > 80
                  ? AppColors.warning
                  : pct > 50
                      ? AppColors.primary
                      : AppColors.success;

              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(card['marca'] == 'VISA'
                                  ? Icons.credit_card
                                  : Icons.credit_card_rounded,
                                  color: AppColors.primary),
                              const SizedBox(width: 8),
                              Text(card['marca'] ?? 'TARJETA',
                                  style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (card['estado'] == 'ACTIVA'
                                      ? AppColors.success
                                      : AppColors.warning)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(card['estado'] ?? '',
                                style: GoogleFonts.poppins(
                                    fontSize: 10, fontWeight: FontWeight.w600,
                                    color: card['estado'] == 'ACTIVA'
                                        ? AppColors.success : AppColors.warning)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(card['numero_enmascarado'] ?? '****',
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              letterSpacing: 2)),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _Label('Línea', 'S/ ${_fmt(linea)}'),
                          _Label('Usado', 'S/ ${_fmt(usado)}'),
                          _Label('Disponible', 'S/ ${_fmt(disponible)}'),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: pct / 100,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(barColor),
                          minHeight: 6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text('${pct.toStringAsFixed(0)}% utilizado',
                          style: GoogleFonts.poppins(
                              color: AppColors.textSecondary, fontSize: 11)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _Chip('Corte: ${card['fecha_corte'] ?? "-"}'),
                          const SizedBox(width: 8),
                          _Chip('Pago: ${card['fecha_pago'] ?? "-"}'),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String label;
  final String value;
  const _Label(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label,
            style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 11)),
        const SizedBox(height: 2),
        Text(value,
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  const _Chip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}
