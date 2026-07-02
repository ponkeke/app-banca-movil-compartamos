import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/services/api_service.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/ultimos_movimientos.dart';

final _pagarProvider = StateProvider<bool>((ref) => false);

class PagoScreen extends ConsumerStatefulWidget {
  const PagoScreen({super.key});

  @override
  ConsumerState<PagoScreen> createState() => _PagoScreenState();
}

class _PagoScreenState extends ConsumerState<PagoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _cuentaCtrl = TextEditingController();
  final _destinoCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  String _moneda = 'PEN';

  @override
  void dispose() {
    _cuentaCtrl.dispose();
    _destinoCtrl.dispose();
    _montoCtrl.dispose();
    super.dispose();
  }

  Future<void> _pagar() async {
    if (!_formKey.currentState!.validate()) return;
    ref.read(_pagarProvider.notifier).state = true;
    try {
      await ApiService().crearOperacion(
        tipo: 'PAGO',
        monto: double.parse(_montoCtrl.text),
        cuentaOrigen: _cuentaCtrl.text,
        cuentaDestino: _destinoCtrl.text.isNotEmpty ? _destinoCtrl.text : null,
        moneda: _moneda,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pago registrado'), backgroundColor: AppColors.success),
        );
        context.pop();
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
      if (mounted) ref.read(_pagarProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final enviando = ref.watch(_pagarProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Pago')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _cuentaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Cuenta origen',
                  prefixIcon: Icon(Icons.account_balance),
                ),
                validator: (v) => v == null || v.isEmpty ? 'Campo requerido' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _destinoCtrl,
                decoration: const InputDecoration(
                  labelText: 'Destino (opcional)',
                  prefixIcon: Icon(Icons.credit_card),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _montoCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  prefixIcon: Icon(Icons.monetization_on_outlined),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Ingrese monto';
                  final n = double.tryParse(v);
                  if (n == null || n <= 0) return 'Monto inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _moneda,
                items: const [
                  DropdownMenuItem(value: 'PEN', child: Text('Soles (PEN)')),
                  DropdownMenuItem(value: 'USD', child: Text('Dólares (USD)')),
                ],
                onChanged: (v) => setState(() => _moneda = v ?? 'PEN'),
                decoration: const InputDecoration(
                  labelText: 'Moneda',
                  prefixIcon: Icon(Icons.currency_exchange),
                ),
              ),
              const SizedBox(height: 32),
              GradientButton(
                label: 'Pagar',
                icon: PhosphorIconsRegular.creditCard,
                isLoading: enviando,
                onPressed: _pagar,
              ),
              const SizedBox(height: 32),
              const UltimosMovimientos(),
            ],
          ),
        ),
      ),
    );
  }
}
