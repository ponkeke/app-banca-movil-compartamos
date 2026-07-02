import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/simulador_credito.dart';
import 'solicitud_provider.dart';

class SolicitudFormScreen extends ConsumerStatefulWidget {
  const SolicitudFormScreen({super.key});

  @override
  ConsumerState<SolicitudFormScreen> createState() => _SolicitudFormScreenState();
}

class _SolicitudFormScreenState extends ConsumerState<SolicitudFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _montoCtrl = TextEditingController(text: '5000');
  final _negocioCtrl = TextEditingController();
  final _gastosCtrl = TextEditingController();
  double _plazo = 12;
  double _tasa = 0.25;
  String _destino = 'Capital de trabajo';
  double _ingresos = 2500;
  double? _cuotaCalculada;
  String _tipoNegocio = 'Comercio';
  int _antiguedadAnios = 1;
  int _antiguedadMeses = 0;
  String _garantia = 'sin_garantia';
  bool _tieneRecibo = false;
  bool _tieneIgv = false;
  bool _tienePdt = false;

  int get _antiguedadTotalMeses => _antiguedadAnios * 12 + _antiguedadMeses;

  final _destinos = ['Capital de trabajo', 'Compra de mercadería', 'Maquinaria y equipo', 'Refinanciación', 'Otros'];

  void _calcularCuota() {
    final monto = double.tryParse(_montoCtrl.text) ?? 0;
    if (monto <= 0) return;
    final sim = SimuladorCredito(monto: monto, plazoMeses: _plazo.round(), tea: _tasa);
    setState(() => _cuotaCalculada = sim.cuotaMensual);
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    final monto = double.tryParse(_montoCtrl.text) ?? 0;
    await ref.read(solicitudFormProvider.notifier).enviar(
      monto: monto,
      plazoMeses: _plazo.round(),
      tasa: _tasa,
      destino: _destino,
      ingresosDeclarados: _ingresos,
      nombreNegocio: _negocioCtrl.text.isEmpty ? null : _negocioCtrl.text,
      gastosMensuales: double.tryParse(_gastosCtrl.text) ?? 0,
      antiguedadNegocioMeses: _antiguedadTotalMeses,
      tipoNegocio: _tipoNegocio,
      garantia: _garantia,
      tipoCuota: 'mensual',
      tieneReciboServicio: _tieneRecibo,
      tieneDeclaracionIgv: _tieneIgv,
      tienePdt: _tienePdt,
    );
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    _negocioCtrl.dispose();
    _gastosCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(solicitudFormProvider);

    if (state.creada != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Solicitud enviada'),
          leading: IconButton(
            icon: const PhosphorIcon(PhosphorIconsRegular.arrowLeft),
            onPressed: () => context.pop(),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const PhosphorIcon(PhosphorIconsRegular.checkCircle, color: AppColors.success, size: 80),
                const SizedBox(height: 24),
                Text('¡Solicitud enviada con éxito!',
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text('Su solicitud será evaluada en breve.',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text('Monto: ${Formatters.currency(state.creada!.monto)}',
                  style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                ),
                Text('Cuota mensual: ${Formatters.currency(state.creada!.cuota)}',
                  style: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Volver al inicio'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Solicitar Crédito PYME'),
        leading: IconButton(
          icon: const PhosphorIcon(PhosphorIconsRegular.arrowLeft),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Datos del crédito',
                        style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _montoCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Monto solicitado (S/)',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.coin),
                        ),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n < 500) return 'Mínimo S/ 500';
                          if (n > 100000) return 'Máximo S/ 100,000';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text('Plazo: ${_plazo.round()} meses',
                          style: GoogleFonts.poppins(color: AppColors.textSecondary, fontSize: 14)),
                      Slider(
                        value: _plazo, min: 3, max: 72, divisions: 23,
                        activeColor: AppColors.primary,
                        label: '${_plazo.round()} meses',
                        onChanged: (v) => setState(() => _plazo = v),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: (_tasa * 100).toStringAsFixed(2),
                        decoration: const InputDecoration(
                          labelText: 'TEA (%)',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.percent),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        onChanged: (v) {
                          final n = double.tryParse(v);
                          if (n != null) setState(() => _tasa = n / 100);
                        },
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _destino,
                        decoration: const InputDecoration(
                          labelText: 'Destino del crédito',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.briefcase),
                        ),
                        items: _destinos.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (v) => setState(() => _destino = v ?? _destino),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Ingresos mensuales declarados (S/)',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.trendUp),
                        ),
                        keyboardType: TextInputType.number,
                        initialValue: '2500',
                        onChanged: (v) => _ingresos = double.tryParse(v) ?? 0,
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          if (n == null || n < 500) return 'Ingrese un monto válido';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Datos del negocio (opcional)',
                        style: GoogleFonts.poppins(fontSize: 17, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _negocioCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Nombre del negocio',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.storefront),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _gastosCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Gastos mensuales (S/)',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.coin),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _tipoNegocio,
                        decoration: const InputDecoration(
                          labelText: 'Tipo de negocio',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.tag),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Comercio', child: Text('Comercio')),
                          DropdownMenuItem(value: 'Servicios', child: Text('Servicios')),
                          DropdownMenuItem(value: 'Produccion', child: Text('Producción')),
                          DropdownMenuItem(value: 'Agropecuario', child: Text('Agropecuario')),
                        ],
                        onChanged: (v) => setState(() => _tipoNegocio = v ?? 'Comercio'),
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _antiguedadAnios,
                            decoration: const InputDecoration(labelText: 'Antigüedad (años)'),
                            items: List.generate(31, (i) => i)
                                .map((a) => DropdownMenuItem(value: a, child: Text('$a')))
                                .toList(),
                            onChanged: (v) => setState(() => _antiguedadAnios = v ?? 0),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<int>(
                            value: _antiguedadMeses,
                            decoration: const InputDecoration(labelText: 'Meses'),
                            items: List.generate(12, (i) => i)
                                .map((m) => DropdownMenuItem(value: m, child: Text('$m')))
                                .toList(),
                            onChanged: (v) => setState(() => _antiguedadMeses = v ?? 0),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _garantia,
                        decoration: const InputDecoration(
                          labelText: 'Garantía',
                          prefixIcon: PhosphorIcon(PhosphorIconsRegular.shieldCheck),
                        ),
                        items: const [
                          DropdownMenuItem(value: 'sin_garantia', child: Text('Sin garantía')),
                          DropdownMenuItem(value: 'prenda', child: Text('Prenda')),
                          DropdownMenuItem(value: 'hipotecaria', child: Text('Hipotecaria')),
                          DropdownMenuItem(value: 'aval', child: Text('Aval')),
                        ],
                        onChanged: (v) => setState(() => _garantia = v ?? 'sin_garantia'),
                      ),
                      const SizedBox(height: 12),
                      Text('Formalidad:', style: GoogleFonts.poppins(fontWeight: FontWeight.w500, fontSize: 14)),
                      CheckboxListTile(
                        value: _tieneRecibo,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Recibo de servicio (agua/luz)', style: TextStyle(fontSize: 13)),
                        onChanged: (v) => setState(() => _tieneRecibo = v ?? false),
                      ),
                      CheckboxListTile(
                        value: _tieneIgv,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('Declaración IGV', style: TextStyle(fontSize: 13)),
                        onChanged: (v) => setState(() => _tieneIgv = v ?? false),
                      ),
                      CheckboxListTile(
                        value: _tienePdt,
                        activeColor: AppColors.primary,
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        title: const Text('PDT (declaración anual)', style: TextStyle(fontSize: 13)),
                        onChanged: (v) => setState(() => _tienePdt = v ?? false),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    _calcularCuota();
                    _enviar();
                  },
                  icon: state.enviando
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const PhosphorIcon(PhosphorIconsRegular.paperPlaneTilt),
                  label: Text(state.enviando ? 'Enviando...' : 'Enviar Solicitud'),
                ),
              ),
              if (state.error != null) ...[
                const SizedBox(height: 12),
                Text(state.error!, style: GoogleFonts.poppins(color: AppColors.error, fontSize: 13)),
              ],
              if (_cuotaCalculada != null) ...[
                const SizedBox(height: 16),
                Card(
                  margin: EdgeInsets.zero,
                  color: AppColors.primary.withValues(alpha: 0.08),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const PhosphorIcon(PhosphorIconsRegular.info, color: AppColors.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Cuota mensual estimada: ${Formatters.currency(_cuotaCalculada!)}',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
