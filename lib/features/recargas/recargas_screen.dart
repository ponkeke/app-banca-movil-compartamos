import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../cuentas/cuentas_provider.dart';
import '../dashboard/dashboard_provider.dart';
import '../../widgets/gradient_button.dart';

final _recargaLoading = StateProvider<bool>((ref) => false);

class RecargasScreen extends ConsumerStatefulWidget {
  const RecargasScreen({super.key});

  @override
  ConsumerState<RecargasScreen> createState() => _RecargasScreenState();
}

class _RecargasScreenState extends ConsumerState<RecargasScreen> {
  final _phoneCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();

  String? _operador;
  List<Map<String, dynamic>> _cuentas = [];
  Map<String, dynamic>? _cuentaSeleccionada;
  bool _cargandoCuentas = true;

  final List<String> _operadores = ['Claro', 'Movistar', 'Entel', 'Bitel'];
  final List<double> _montosPred = [5, 10, 20, 30, 50, 100];

  @override
  void initState() {
    super.initState();
    _cargarCuentas();
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarCuentas() async {
    try {
      final cuentas = await ApiService().getCuentas();
      if (mounted) {
        setState(() {
          _cuentas = cuentas.cast<Map<String, dynamic>>();
          _cargandoCuentas = false;
          if (_cuentas.isNotEmpty) _cuentaSeleccionada = _cuentas.first;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cargandoCuentas = false);
    }
  }

  Future<void> _recargar() async {
    if (_operador == null || _cuentaSeleccionada == null) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirmar recarga'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(Icons.phone_android, color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 12),
            Text('$_operador', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(_phoneCtrl.text, style: GoogleFonts.poppins(fontSize: 16)),
            const SizedBox(height: 8),
            Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          GradientButton(
            label: 'Recargar', icon: PhosphorIconsRegular.checkCircle,
            onPressed: () => Navigator.pop(ctx, true),
            width: 140, height: 44,
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    ref.read(_recargaLoading.notifier).state = true;
    try {
      final result = await ApiService().recargarCelular(
        cuentaOrigenId: _cuentaSeleccionada!['id'],
        operador: _operador!,
        telefono: _phoneCtrl.text.trim(),
        monto: double.parse(_montoCtrl.text),
      );
      ref.invalidate(cuentasProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) {
        HapticFeedback.heavyImpact();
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
                Text('Recarga exitosa', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text('$_operador · ${_phoneCtrl.text}', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.success)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Comp. ${result['comprobante'] ?? ''}',
                      style: GoogleFonts.poppins(fontSize: 11, color: AppColors.textSecondary)),
                ),
              ],
            ),
            actions: [
              GradientButton(
                label: 'Listo', icon: PhosphorIconsRegular.check,
                onPressed: () { Navigator.pop(ctx); context.pop(); },
                height: 44,
              ),
            ],
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) _mostrarError(e.message);
    } catch (_) {
      if (mounted) _mostrarError('Error de conexión');
    } finally {
      if (mounted) ref.read(_recargaLoading.notifier).state = false;
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enviando = ref.watch(_recargaLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Recarga celular')),
      body: _cargandoCuentas
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [AppColors.primaryDark, AppColors.primary],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.phone_android, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Recarga tu celular', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                          Text('Recibe al instante', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text('Cuenta origen', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                DropdownButtonFormField<Map<String, dynamic>>(
                  value: _cuentaSeleccionada,
                  isExpanded: true,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.account_balance)),
                  items: _cuentas.map((c) {
                    final saldo = (c['saldo_capital'] ?? 0).toDouble();
                    return DropdownMenuItem(
                      value: c,
                      child: Text('${c['cod_cuenta_ahorro'] ?? ''} · S/ ${saldo.toStringAsFixed(2)}', style: GoogleFonts.poppins(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _cuentaSeleccionada = v),
                ),
                const SizedBox(height: 20),
                Text('Operador', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _operadores.map((op) {
                    final selected = _operador == op;
                    return GestureDetector(
                      onTap: () => setState(() => _operador = op),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
                          boxShadow: selected ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : null,
                        ),
                        child: Text(op, style: GoogleFonts.poppins(
                          color: selected ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600, fontSize: 14,
                        )),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 9,
                  decoration: const InputDecoration(
                    labelText: 'Número de celular',
                    prefixIcon: Icon(Icons.phone),
                    counterText: '',
                  ),
                ),
                const SizedBox(height: 16),
                Text('Monto', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _montosPred.map((m) {
                    final selected = _montoCtrl.text == m.toStringAsFixed(0);
                    return GestureDetector(
                      onTap: () => setState(() => _montoCtrl.text = m.toStringAsFixed(0)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.success : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: selected ? AppColors.success : AppColors.divider),
                        ),
                        child: Text('S/ ${m.toStringAsFixed(0)}', style: GoogleFonts.poppins(
                          color: selected ? Colors.white : AppColors.textPrimary,
                          fontWeight: FontWeight.w600, fontSize: 14,
                        )),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _montoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monto personalizado',
                    prefixText: 'S/ ',
                    prefixIcon: Icon(Icons.edit),
                  ),
                ),
                const SizedBox(height: 28),
                GradientButton(
                  label: 'Recargar',
                  icon: PhosphorIconsRegular.deviceMobile,
                  isLoading: enviando,
                  onPressed: _operador != null && _phoneCtrl.text.isNotEmpty && _montoCtrl.text.isNotEmpty ? _recargar : null,
                ),
              ],
            ),
    );
  }
}
