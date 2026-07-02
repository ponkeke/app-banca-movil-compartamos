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

final _transferirLoading = StateProvider<bool>((ref) => false);

class TransferenciaScreen extends ConsumerStatefulWidget {
  const TransferenciaScreen({super.key});

  @override
  ConsumerState<TransferenciaScreen> createState() => _TransferenciaScreenState();
}

class _TransferenciaScreenState extends ConsumerState<TransferenciaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _searchCtrl = TextEditingController();
  final _montoCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  List<Map<String, dynamic>> _cuentas = [];
  Map<String, dynamic>? _cuentaSeleccionada;
  List<dynamic> _resultados = [];
  Map<String, dynamic>? _destinatarioSeleccionado;
  bool _buscando = false;
  bool _cargandoCuentas = true;

  @override
  void initState() {
    super.initState();
    _cargarCuentas();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _montoCtrl.dispose();
    _descCtrl.dispose();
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

  Future<void> _buscar(String q) async {
    if (q.trim().isEmpty) {
      setState(() { _resultados = []; _destinatarioSeleccionado = null; });
      return;
    }
    setState(() => _buscando = true);
    try {
      final r = await ApiService().buscarDestinatario(q.trim());
      if (mounted) setState(() { _resultados = r; _buscando = false; });
    } catch (_) {
      if (mounted) setState(() => _buscando = false);
    }
  }

  Future<void> _transferir() async {
    if (!_formKey.currentState!.validate()) return;
    if (_cuentaSeleccionada == null) return;

    final confirmado = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.swap_horiz, color: AppColors.primary, size: 24),
            ),
            const SizedBox(width: 12),
            const Text('Confirmar'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _resumenItem('Origen', _cuentaSeleccionada!['cod_cuenta_ahorro'] ?? ''),
            const SizedBox(height: 8),
            _resumenItem('Destino', _destinatarioSeleccionado != null
                ? '${_destinatarioSeleccionado!['nombres']} ${_destinatarioSeleccionado!['apellidos']}'
                : _searchCtrl.text),
            const SizedBox(height: 8),
            _resumenItem('Cuenta destino', _destinatarioSeleccionado?['cod_cuenta'] ?? _searchCtrl.text),
            const SizedBox(height: 8),
            _resumenItem('Monto', 'S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}'),
            if (_descCtrl.text.isNotEmpty) ...[
              const SizedBox(height: 8),
              _resumenItem('Descripción', _descCtrl.text),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancelar', style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ),
          GradientButton(
            label: 'Transferir',
            icon: PhosphorIconsRegular.checkCircle,
            onPressed: () => Navigator.pop(ctx, true),
            width: 140,
            height: 44,
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    ref.read(_transferirLoading.notifier).state = true;
    try {
      await ApiService().transferir(
        cuentaOrigenId: _cuentaSeleccionada!['id'],
        cuentaDestinoCod: _destinatarioSeleccionado?['cod_cuenta'] ?? _searchCtrl.text,
        monto: double.parse(_montoCtrl.text),
        descripcion: _descCtrl.text,
        destinatarioNombre: _destinatarioSeleccionado != null
            ? '${_destinatarioSeleccionado!['nombres']} ${_destinatarioSeleccionado!['apellidos']}'
            : _searchCtrl.text,
      );
      ref.invalidate(cuentasProvider);
      ref.invalidate(dashboardProvider);
      if (mounted) {
        _mostrarExito();
      }
    } on ApiException catch (e) {
      if (mounted) _mostrarError(e.message);
    } catch (_) {
      if (mounted) _mostrarError('Error de conexión');
    } finally {
      if (mounted) ref.read(_transferirLoading.notifier).state = false;
    }
  }

  void _mostrarExito() {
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
            Text('Transferencia exitosa',
                style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('S/ ${double.parse(_montoCtrl.text).toStringAsFixed(2)}',
                style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.primary)),
            const SizedBox(height: 4),
            Text('a ${_destinatarioSeleccionado!['nombres']} ${_destinatarioSeleccionado!['apellidos']}',
                style: GoogleFonts.poppins(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          GradientButton(
            label: 'Ver comprobante',
            icon: PhosphorIconsRegular.fileText,
            onPressed: () {
              Navigator.pop(ctx);
              context.pop();
            },
            height: 44,
          ),
        ],
      ),
    );
  }

  void _mostrarError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enviando = ref.watch(_transferirLoading);

    return Scaffold(
      appBar: AppBar(title: const Text('Transferencia')),
      body: _cargandoCuentas
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  _buildSelectorCuenta(),
                  const SizedBox(height: 20),
                  _buildBuscadorDestinatario(),
                  const SizedBox(height: 20),
                  if (_destinatarioSeleccionado != null) _buildDestinatarioCard(),
                  if (_destinatarioSeleccionado != null) ...[
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _montoCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Monto',
                        prefixText: 'S/ ',
                        prefixIcon: Icon(Icons.monetization_on_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Ingrese monto';
                        final n = double.tryParse(v);
                        if (n == null || n <= 0) return 'Monto inválido';
                        final saldo = (_cuentaSeleccionada?['saldo_capital'] ?? 0).toDouble();
                        if (n > saldo) return 'Saldo insuficiente (S/ ${saldo.toStringAsFixed(2)})';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      maxLength: 50,
                      decoration: const InputDecoration(
                        labelText: 'Descripción (opcional)',
                        prefixIcon: Icon(Icons.description_outlined),
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 28),
                    GradientButton(
                      label: 'Transferir',
                      icon: PhosphorIconsRegular.paperPlaneTilt,
                      isLoading: enviando,
                      onPressed: _transferir,
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  Widget _buildSelectorCuenta() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
      ],
    );
  }

  Widget _buildBuscadorDestinatario() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Destinatario', style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        TextFormField(
          controller: _searchCtrl,
          decoration: InputDecoration(
            hintText: 'Buscar por DNI, nombre, cuenta o CCI',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _buscando
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                : _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () { _searchCtrl.clear(); _buscar(''); },
                      )
                    : null,
          ),
          onChanged: _buscar,
        ),
        if (_resultados.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.divider),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: _resultados.take(5).map((r) {
                final isSelected = _destinatarioSeleccionado?['cliente_id'] == r['cliente_id'];
                return ListTile(
                  selected: isSelected,
                  selectedTileColor: AppColors.primary.withValues(alpha: 0.06),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text('${r['nombres'][0]}${r['apellidos'][0]}',
                        style: GoogleFonts.poppins(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
                  ),
                  title: Text('${r['nombres']} ${r['apellidos']}',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('${r['numero_documento']} · ${r['cod_cuenta'] ?? ''}',
                      style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                  onTap: () {
                    setState(() {
                      _destinatarioSeleccionado = r as Map<String, dynamic>;
                      _searchCtrl.text = '${r['nombres']} ${r['apellidos']}';
                      _resultados = [];
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDestinatarioCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.success.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.person, color: AppColors.success, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${_destinatarioSeleccionado!['nombres']} ${_destinatarioSeleccionado!['apellidos']}',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15)),
                Text('Cuenta: ${_destinatarioSeleccionado!['cod_cuenta'] ?? ''}',
                    style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 12)),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => setState(() { _destinatarioSeleccionado = null; _searchCtrl.clear(); }),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.close, size: 18, color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resumenItem(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(label, style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 13)),
        ),
        Expanded(
          child: Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 13)),
        ),
      ],
    );
  }
}
