import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../features/cuentas/cuentas_provider.dart';
import '../../features/dashboard/dashboard_provider.dart';
import '../../widgets/gradient_button.dart';

final _yapeLoading = StateProvider<bool>((ref) => false);

class YapeScreen extends ConsumerStatefulWidget {
  const YapeScreen({super.key});

  @override
  ConsumerState<YapeScreen> createState() => _YapeScreenState();
}

class _YapeScreenState extends ConsumerState<YapeScreen> {
  final _phoneCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();

  List<Map<String, dynamic>> _cuentas = [];
  Map<String, dynamic>? _cuentaSeleccionada;
  bool _cargandoCuentas = true;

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

  Future<void> _enviarYape() async {
    if (_cuentaSeleccionada == null) return;
    if (!_montoCtrl.text.isNotEmpty) return;
    final phone = _phoneCtrl.text.trim();
    if (phone.length < 6) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirmar Yape'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 36,
              backgroundColor: AppColors.primary,
              child: Icon(Icons.send_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(height: 12),
            Text(phone, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          GradientButton(
            label: 'Enviar Yape',
            icon: PhosphorIconsRegular.checkCircle,
            onPressed: () => Navigator.pop(ctx, true),
            width: 150, height: 44,
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    ref.read(_yapeLoading.notifier).state = true;
    try {
      await ApiService().yape(
        cuentaOrigenId: _cuentaSeleccionada!['id'],
        telefonoDestino: phone,
        monto: double.parse(_montoCtrl.text),
      );
      ref.invalidate(cuentasProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) {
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
                Text('Yape enviado', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                    style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primary)),
                const SizedBox(height: 4),
                Text('a $phone', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
              ],
            ),
            actions: [
              GradientButton(
                label: 'Listo',
                icon: PhosphorIconsRegular.check,
                onPressed: () { Navigator.pop(ctx); context.pop(); },
                height: 44,
              ),
            ],
          ),
        );
      }
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error de conexión'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) ref.read(_yapeLoading.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enviando = ref.watch(_yapeLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Yape')),
      body: _cargandoCuentas
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.flash_on, color: Colors.white.withValues(alpha: 0.9), size: 48),
                      const SizedBox(height: 8),
                      Text('Yape', style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
                      Text('Transferencia al instante', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14)),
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
                      child: Text('${c['cod_cuenta_ahorro'] ?? ''} · S/ ${saldo.toStringAsFixed(2)}',
                          style: GoogleFonts.poppins(fontSize: 13)),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _cuentaSeleccionada = v),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 9,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.phone_android),
                    hintText: '999 000 111',
                    counterText: '',
                    labelText: 'Número de celular',
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _montoCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Monto',
                    prefixText: 'S/ ',
                    prefixIcon: Icon(Icons.monetization_on_outlined),
                  ),
                ),
                const SizedBox(height: 24),
                GradientButton(
                  label: 'Enviar Yape',
                  icon: PhosphorIconsRegular.lightning,
                  isLoading: enviando,
                  onPressed: _enviarYape,
                ),
              ],
            ),
    );
  }
}
