import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/institucional_config_model.dart';
import '../viewmodels/branding_viewmodel.dart';

/// Muestra un asset local y, si el archivo no existe aún, un ícono institucional sin crashear.
class SafeAssetImage extends StatelessWidget {
  const SafeAssetImage(
    this.assetPath, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallbackIcon = Icons.account_balance,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (context, error, stack) => InstitutionalFallback(
        width: width,
        height: height,
        icon: fallbackIcon,
      ),
    );
  }
}

/// Ícono institucional elegante de último recurso.
class InstitutionalFallback extends StatelessWidget {
  const InstitutionalFallback({super.key, this.width, this.height, this.icon = Icons.account_balance});

  final double? width;
  final double? height;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final h = height;
    final w = width;
    final double size = (h != null && h.isFinite) ? h : ((w != null && w.isFinite) ? w : 64);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.18),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.5)),
      ),
      child: Icon(icon, size: size * 0.55, color: scheme.primary),
    );
  }
}

/// Prioridad: 1) PNG subido por el admin (Firestore/Storage) -> 2) asset local -> 3) ícono.
class InstitutionalLogoWidget extends StatelessWidget {
  const InstitutionalLogoWidget({
    super.key,
    required this.type,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final LogoType type;
  final double? width;
  final double? height;
  final BoxFit fit;

  IconData get _icon {
    switch (type) {
      case LogoType.escudo:
        return Icons.shield_outlined;
      case LogoType.logoAdmin:
        return Icons.account_balance;
      case LogoType.bannerPresidencia:
        return Icons.campaign_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = context.select<BrandingViewModel, String>((vm) => vm.urlFor(type));
    final local = SafeAssetImage(type.asset, width: width, height: height, fit: fit, fallbackIcon: _icon);
    if (url.isEmpty) return local;
    return Image.network(
      url,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return SizedBox(
          width: width,
          height: height,
          child: const Center(child: SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))),
        );
      },
      errorBuilder: (context, error, stack) => local,
    );
  }
}
