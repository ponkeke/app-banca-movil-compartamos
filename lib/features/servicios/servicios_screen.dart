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

final _servicioLoading = StateProvider<bool>((ref) => false);

class Servicio {
  final String nombre;
  final IconData icon;
  final List<String> codigos;

  const Servicio(this.nombre, this.icon, this.codigos);
}

const _servicios = [
  Servicio('Luz', Icons.lightbulb_outline, ['LUZ-001', 'LUZ-002', 'LUZ-003']),
  Servicio('Agua', Icons.water_drop_outlined, ['AGUA-001', 'AGUA-002', 'AGUA-003']),
  Servicio('Internet', Icons.wifi_outlined, ['INT-001', 'INT-002', 'INT-003']),
  Servicio('Gas', Icons.local_fire_department_outlined, ['GAS-001', 'GAS-002']),
  Servicio('Universidad', Icons.school_outlined, ['UNI-001', 'UNI-002']),
  Servicio('Teléfono', Icons.phone_outlined, ['TEL-001', 'TEL-002', 'TEL-003']),
];

class ServiciosScreen extends ConsumerStatefulWidget {
  const ServiciosScreen({super.key});

  @override
  ConsumerState<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends ConsumerState<ServiciosScreen> {
  final _montoCtrl = TextEditingController();
  String? _servicioSeleccionado;
  String? _codigoSeleccionado;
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

  Future<void> _pagar() async {
    if (_servicioSeleccionado == null || _codigoSeleccionado == null || _cuentaSeleccionada == null) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Confirmar pago'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(_servicios.firstWhere((s) => s.nombre == _servicioSeleccionado).icon,
                  color: AppColors.primary, size: 40),
            ),
            const SizedBox(height: 12),
            Text(_servicioSeleccionado!, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Código: $_codigoSeleccionado', style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 8),
            Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          GradientButton(
            label: 'Pagar', icon: PhosphorIconsRegular.checkCircle,
            onPressed: () => Navigator.pop(ctx, true),
            width: 120, height: 44,
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    ref.read(_servicioLoading.notifier).state = true;
    try {
      final result = await ApiService().pagarServicio(
        cuentaOrigenId: _cuentaSeleccionada!['id'],
        servicio: _servicioSeleccionado!,
        codigoServicio: _codigoSeleccionado!,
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
                Text('Pago exitoso', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(_servicioSeleccionado!, style: GoogleFonts.poppins(color: AppColors.textSecondary)),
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
      if (mounted) ref.read(_servicioLoading.notifier).state = false;
    }
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enviando = ref.watch(_servicioLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Pagar servicios')),
      body: _cargandoCuentas
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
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
                        child: const Icon(Icons.receipt_long, color: Colors.white, size: 32),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Pago de servicios', style: GoogleFonts.poppins(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w600)),
                          Text('Paga rápido y seguro', style: GoogleFonts.poppins(color: Colors.white70, fontSize: 13)),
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
                Text('Servicio', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 0.85,
                  children: _servicios.map((s) {
                    final selected = _servicioSeleccionado == s.nombre;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _servicioSeleccionado = s.nombre;
                        _codigoSeleccionado = s.codigos.first;
                      }),
                      child: Container(
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: selected ? AppColors.primary : AppColors.divider),
                          boxShadow: selected ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.2), blurRadius: 8, offset: const Offset(0, 4))] : null,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(s.icon, color: selected ? Colors.white : AppColors.primary, size: 28),
                            const SizedBox(height: 6),
                            Text(s.nombre, style: GoogleFonts.poppins(
                              color: selected ? Colors.white : AppColors.textPrimary,
                              fontSize: 11, fontWeight: FontWeight.w600,
                            ), textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_servicioSeleccionado != null) ...[
                  const SizedBox(height: 20),
                  Text('Código de servicio', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: _codigoSeleccionado,
                    isExpanded: true,
                    decoration: const InputDecoration(prefixIcon: Icon(Icons.qr_code)),
                    items: _servicios.firstWhere((s) => s.nombre == _servicioSeleccionado).codigos.map((c) {
                      return DropdownMenuItem(value: c, child: Text(c));
                    }).toList(),
                    onChanged: (v) => setState(() => _codigoSeleccionado = v),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _montoCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Monto a pagar',
                      prefixText: 'S/ ',
                      prefixIcon: Icon(Icons.monetization_on_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Ingrese monto';
                      final n = double.tryParse(v);
                      if (n == null || n <= 0) return 'Monto inválido';
                      return null;
                    },
                  ),
                  const SizedBox(height: 28),
                  GradientButton(
                    label: 'Pagar',
                    icon: PhosphorIconsRegular.creditCard,
                    isLoading: enviando,
                    onPressed: _montoCtrl.text.isNotEmpty ? _pagar : null,
                  ),
                ],
              ],
            ),
    );
  }
}
