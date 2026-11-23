import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_theme.dart';
import '../../core/utils.dart';
import '../../models/institucional_config_model.dart';
import '../../viewmodels/branding_viewmodel.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/image_picker_helper.dart';
import '../../widgets/institutional_logo_widget.dart';

/// Identidad Institucional: subir/reemplazar logotipos PNG en Firebase Storage (branding/).
class BrandingAdminView extends StatelessWidget {
  const BrandingAdminView({super.key});

  static const _recomendaciones = {
    LogoType.escudo: 'PNG transparente · 1024 × 1024 px (cuadrado)',
    LogoType.logoAdmin: 'PNG transparente · 1200 × 600 px (2:1)',
    LogoType.bannerPresidencia: 'PNG · 1920 × 640 px (3:1)',
  };

  Future<void> _subir(BuildContext context, LogoType type) async {
    final file = await ImagePickerHelper.pick(context, pngOnly: true);
    if (file == null || !context.mounted) return;
    final err = await context.read<BrandingViewModel>().uploadLogo(type, file);
    if (!context.mounted) return;
    AppUtils.snack(context, err ?? '${type.label} actualizado en toda la app', error: err != null, exito: err == null);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<BrandingViewModel>();
    final cfg = vm.config;
    return Scaffold(
      appBar: AppBar(title: const Text('Identidad Institucional')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Los logotipos subidos aquí reemplazan de inmediato a los archivos locales en todas las pantallas. '
            'Si no hay logotipo en la nube se usa el respaldo de assets/images/.',
          ),
          if (cfg.updatedAt != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Última actualización: ${AppUtils.fecha(cfg.updatedAt, conHora: true)} por ${cfg.updatedBy}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 8),
          for (final type in LogoType.values)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(type.label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                        StatusChip(
                          label: cfg.urlFor(type).isNotEmpty ? 'NUBE' : 'LOCAL',
                          color: cfg.urlFor(type).isNotEmpty ? AppColors.exito : AppColors.grisMedio,
                          icon: cfg.urlFor(type).isNotEmpty ? Icons.cloud_done_outlined : Icons.phone_android,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(_recomendaciones[type] ?? '', style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 12),
                    Container(
                      height: type == LogoType.bannerPresidencia ? 120 : 140,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: InstitutionalLogoWidget(
                          type: type,
                          height: type == LogoType.bannerPresidencia ? 104 : 124,
                          width: type == LogoType.bannerPresidencia ? 312 : null,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: vm.uploading != null ? null : () => _subir(context, type),
                      icon: vm.uploading == type
                          ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.upload_file),
                      label: Text(vm.uploading == type ? 'Subiendo...' : 'Seleccionar PNG y subir'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
