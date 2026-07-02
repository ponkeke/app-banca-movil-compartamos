import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/loading_view.dart';

final _comprobantesProvider = FutureProvider.autoDispose<List<dynamic>>((ref) {
  return ApiService().getComprobantes();
});

class ComprobantesScreen extends ConsumerWidget {
  const ComprobantesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final comps = ref.watch(_comprobantesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Comprobantes')),
      body: comps.when(
        loading: () => const LoadingCards(count: 3),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PhosphorIcon(PhosphorIconsRegular.warning, color: AppColors.textSecondary.withValues(alpha: 0.4), size: 48),
              const SizedBox(height: 12),
              Text('Error al cargar', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            ],
          ),
        ),
        data: (data) {
          if (data.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PhosphorIcon(PhosphorIconsRegular.fileText, color: AppColors.textSecondary.withValues(alpha: 0.4), size: 64),
                  const SizedBox(height: 16),
                  Text('Sin comprobantes', style: GoogleFonts.poppins(fontSize: 16, color: AppColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('Realiza operaciones para ver comprobantes',
                      style: GoogleFonts.poppins(fontSize: 13, color: AppColors.textTertiary)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: data.length,
            itemBuilder: (_, i) {
              final item = data[i] as Map<String, dynamic>;
              return _ComprobanteCard(item: item);
            },
          );
        },
      ),
    );
  }
}

class _ComprobanteCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _ComprobanteCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final tipo = item['tipo'] ?? '';
    final monto = (item['monto'] ?? 0).toDouble();
    final createdAt = item['created_at'] ?? '';
    final codigo = item['codigo_operacion'] ?? '';

    final tipoLabel = tipo == 'TRANSFERENCIA' ? 'Transferencia'
        : tipo == 'PAGO_SERVICIO' ? 'Pago servicio'
        : tipo == 'RECARGA' ? 'Recarga'
        : tipo == 'PAGO_CREDITO' ? 'Pago crédito'
        : tipo;

    PhosphorIconData icon;
    Color color;
    switch (tipo) {
      case 'TRANSFERENCIA':
        icon = PhosphorIconsRegular.arrowsLeftRight;
        color = AppColors.primary;
        break;
      case 'PAGO_CREDITO':
        icon = PhosphorIconsRegular.creditCard;
        color = AppColors.warning;
        break;
      case 'RECARGA':
        icon = PhosphorIconsRegular.deviceMobile;
        color = AppColors.success;
        break;
      case 'PAGO_SERVICIO':
        icon = PhosphorIconsRegular.receipt;
        color = AppColors.info;
        break;
      default:
        icon = PhosphorIconsRegular.fileText;
        color = AppColors.textSecondary;
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _verDetalle(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: PhosphorIcon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tipoLabel, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                    const SizedBox(height: 2),
                    Text('#$codigo', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12)),
                    const SizedBox(height: 2),
                    Text(createdAt.length >= 16 ? createdAt.substring(0, 16).replaceAll('T', ' ') : createdAt,
                        style: GoogleFonts.poppins(color: AppColors.textTertiary, fontSize: 11)),
                  ],
                ),
              ),
              Text('S/ ${monto.toStringAsFixed(2)}',
                  style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary)),
            ],
          ),
        ),
      ),
    );
  }

  void _verDetalle(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(
      builder: (_) => _ComprobanteDetalleScreen(operacionId: item['id']),
    ));
  }
}

class _ComprobanteDetalleScreen extends StatelessWidget {
  final String operacionId;
  const _ComprobanteDetalleScreen({required this.operacionId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comprobante')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: ApiService().getComprobante(operacionId),
        builder: (ctx, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const LoadingCards(count: 1);
          }
          if (snap.hasError || !snap.hasData) {
            return Center(
              child: Text('Error al cargar comprobante',
                  style: GoogleFonts.poppins(color: AppColors.textSecondary)),
            );
          }
          final d = snap.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 20, offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const PhosphorIcon(PhosphorIconsRegular.fileText, color: AppColors.primary, size: 36),
                      ),
                      const SizedBox(height: 12),
                      Text('Compartamos Clientes', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.primary)),
                      const SizedBox(height: 4),
                      Text('Comprobante de operación',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 20),
                      _detRow('N° operación', '#${d['codigo_operacion'] ?? ''}'),
                      _detRow('Fecha', (d['created_at'] ?? '').toString().substring(0, 10)),
                      _detRow('Hora', (d['created_at'] ?? '').toString().length > 11
                          ? (d['created_at'] ?? '').toString().substring(11, 16) : ''),
                      _detRow('Cliente', d['cliente_nombre'] ?? ''),
                      _detRow('Documento', d['cliente_documento'] ?? ''),
                      _detRow('Cuenta origen', d['cuenta_origen'] ?? '-'),
                      if (d['cuenta_destino'] != null) _detRow('Cuenta destino', d['cuenta_destino']),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Monto', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                          Text('S/ ${(d['monto'] ?? 0).toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Comisión', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                          Text('S/ ${(d['comision'] ?? 0).toStringAsFixed(2)}',
                              style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary)),
                        ],
                      ),
                      const Divider(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const PhosphorIcon(PhosphorIconsRegular.checkCircle, color: AppColors.success, size: 18),
                            const SizedBox(width: 8),
                            Text('PAGADO', style: GoogleFonts.poppins(
                                color: AppColors.success, fontWeight: FontWeight.w700, fontSize: 14)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: GradientButton(
                        label: 'Compartir',
                        icon: PhosphorIconsRegular.shareNetwork,
                        onPressed: () {
                          HapticFeedback.heavyImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Compartir próximo en actualización')),
                          );
                        },
                        height: 48,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GradientButton(
                        label: 'Descargar PDF',
                        icon: PhosphorIconsRegular.downloadSimple,
                        gradient: AppColors.successGradient,
                        onPressed: () {
                          HapticFeedback.heavyImpact();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('PDF próximo en actualización')),
                          );
                        },
                        height: 48,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _detRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }
}
