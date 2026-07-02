import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/gradient_button.dart';
import '../auth/auth_provider.dart';

class PerfilScreen extends ConsumerWidget {
  const PerfilScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final c = auth.cliente;

    final score = (c?.scoreCrediticio ?? 0);
    final nivel = _calcularNivel(score);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const SizedBox(height: 8),
          Center(
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      (c?.nombres ?? 'C').substring(0, 1).toUpperCase(),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(c?.nombreCompleto ?? 'Cliente',
                    style: GoogleFonts.poppins(
                        fontSize: 22, fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                if (c?.email != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(c!.email!,
                        style: GoogleFonts.poppins(
                            color: AppColors.textSecondary, fontSize: 14)),
                  ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [nivel.color.withValues(alpha: 0.15), nivel.color.withValues(alpha: 0.05)],
                      begin: Alignment.centerLeft, end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: nivel.color.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PhosphorIcon(nivel.icon, color: nivel.color, size: 18),
                      const SizedBox(width: 6),
                      Text(nivel.nombre,
                          style: GoogleFonts.poppins(
                              color: nivel.color, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          CustomCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 72, height: 72,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 72, height: 72,
                        child: CircularProgressIndicator(
                          value: score > 0 ? score / 1000 : 0,
                          strokeWidth: 6,
                          backgroundColor: AppColors.divider,
                          valueColor: AlwaysStoppedAnimation<Color>(nivel.color),
                        ),
                      ),
                      Text(score > 0 ? '$score' : '--',
                          style: GoogleFonts.poppins(
                              fontSize: 20, fontWeight: FontWeight.w700,
                              color: nivel.color)),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Score crediticio',
                          style: GoogleFonts.poppins(
                              color: AppColors.textSecondary, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(nivel.nombre,
                          style: GoogleFonts.poppins(
                              fontSize: 18, fontWeight: FontWeight.w700,
                              color: nivel.color)),
                      const SizedBox(height: 4),
                      Text(nivel.descripcion,
                          style: GoogleFonts.poppins(
                              color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'Datos personales',
            icon: PhosphorIconsRegular.user,
            children: [
              _Field('DNI', c?.numeroDocumento ?? '-'),
              _Field('Nombres', c?.nombres ?? '-'),
              _Field('Apellidos', c?.apellidos ?? '-'),
              _Field('Email', c?.email ?? '-'),
              _Field('Teléfono', c?.telefono ?? '-'),
              _Field('Dirección', c?.direccion ?? '-'),
              _Field('Cliente desde', Formatters.date(c?.createdAt)),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 150,
                      child: Text('Estado',
                          style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                    ),
                    Container(
                      width: 8, height: 8,
                      decoration: BoxDecoration(
                        color: (c?.activo ?? true) ? AppColors.success : AppColors.error,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text((c?.activo ?? true) ? 'Activo' : 'Inactivo',
                        style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w500, fontSize: 13,
                            color: AppColors.textPrimary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'Datos del negocio',
            icon: PhosphorIconsRegular.building,
            children: [
              _Field('RUC', c?.ruc ?? '-'),
              _Field('Nombre del negocio', c?.nombreNegocio ?? '-'),
              _Field('Rubro', c?.rubroNegocio ?? '-'),
              _Field('Ingresos declarados',
                  c?.ingresosDeclarados != null
                      ? Formatters.currency(c!.ingresosDeclarados!)
                      : '-'),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'Historial crediticio',
            icon: PhosphorIconsRegular.clockCounterClockwise,
            children: [
              _Field('Score', score > 0 ? '$score pts' : 'Sin evaluar'),
              _Field('Nivel', nivel.nombre),
              _Field('Estado',
                  c?.historialCrediticio ?? 'Sin historial registrado'),
              if (c?.historialCrediticio != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: (c!.historialCrediticio!
                            .toLowerCase()
                            .contains('negativo')
                        ? AppColors.error
                        : AppColors.success).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      PhosphorIcon(
                        c.historialCrediticio!.toLowerCase().contains('negativo')
                            ? PhosphorIconsRegular.warning
                            : PhosphorIconsRegular.checkCircle,
                        color: c.historialCrediticio!
                                .toLowerCase()
                                .contains('negativo')
                            ? AppColors.error
                            : AppColors.success,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c.historialCrediticio!.toLowerCase().contains('negativo')
                              ? 'Historial con antecedentes negativos'
                              : 'Historial sin antecedentes',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: c.historialCrediticio!
                                    .toLowerCase()
                                    .contains('negativo')
                                ? AppColors.error
                                : AppColors.success,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'Configuración',
            icon: PhosphorIconsRegular.gear,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: PhosphorIcon(PhosphorIconsRegular.translate, color: AppColors.primary, size: 18),
                ),
                title: Text('Idioma', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                subtitle: Text('Español', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                trailing: PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textTertiary, size: 18),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: PhosphorIcon(PhosphorIconsRegular.bell, color: AppColors.primary, size: 18),
                ),
                title: Text('Notificaciones', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                subtitle: Text('Activar alertas', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                trailing: PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textTertiary, size: 18),
                onTap: () {},
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: PhosphorIcon(PhosphorIconsRegular.lock, color: AppColors.primary, size: 18),
                ),
                title: Text('Seguridad', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500)),
                subtitle: Text('Cambiar contraseña', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary)),
                trailing: PhosphorIcon(PhosphorIconsRegular.caretRight, color: AppColors.textTertiary, size: 18),
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 14),

          _SectionCard(
            title: 'Información',
            icon: PhosphorIconsRegular.info,
            children: [
              _Field('Versión', '1.0.0'),
              _Field('Compartamos Clientes', 'Banca Móvil'),
            ],
          ),
          const SizedBox(height: 28),

          GradientButton(
            label: 'Cerrar sesión',
            icon: PhosphorIconsRegular.signOut,
            gradient: [AppColors.error.withValues(alpha: 0.8), AppColors.error],
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }

  _Nivel _calcularNivel(int score) {
    if (score >= 700) {
      return _Nivel('Excelente', AppColors.success, PhosphorIconsRegular.star,
          'Buen historial: accede a mejores tasas');
    } else if (score >= 500) {
      return _Nivel('Bueno', AppColors.primary, PhosphorIconsRegular.thumbsUp,
          'Historial positivo: condiciones estándar');
    } else if (score >= 300) {
      return _Nivel('Regular', AppColors.warning, PhosphorIconsRegular.trendUp,
          'En proceso: mejora tu historial');
    } else if (score > 0) {
      return _Nivel('Bajo', AppColors.error, PhosphorIconsRegular.warning,
          'Riesgo alto: condiciones limitadas');
    }
    return _Nivel('Sin evaluar', AppColors.textSecondary, PhosphorIconsRegular.question,
        'Aún no hay suficiente información');
  }
}

class _Nivel {
  final String nombre;
  final Color color;
  final PhosphorIconData icon;
  final String descripcion;
  _Nivel(this.nombre, this.color, this.icon, this.descripcion);
}

class _SectionCard extends StatelessWidget {
  final String title;
  final PhosphorIconData icon;
  final List<Widget> children;
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: PhosphorIcon(icon, color: AppColors.primary, size: 18),
              ),
              const SizedBox(width: 10),
              Text(title, style: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
            ],
          ),
          const SizedBox(height: 4),
          const Divider(height: 16),
          const SizedBox(height: 4),
          ...children,
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final String value;
  const _Field(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(label,
                style: GoogleFonts.poppins(
                    color: AppColors.textSecondary, fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500, fontSize: 13,
                    color: AppColors.textPrimary)),
          ),
        ],
      ),
    );
  }
}
