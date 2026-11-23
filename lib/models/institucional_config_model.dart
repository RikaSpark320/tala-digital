import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import 'model_utils.dart';

/// Tipos de logotipo administrables desde el Panel de Superusuario.
enum LogoType {
  escudo('escudoUrl', 'Escudo del Municipio de Tala', AppConstants.assetEscudo),
  logoAdmin('logoAdminUrl', 'Logotipo de la Administración', AppConstants.assetLogoAdmin),
  bannerPresidencia('bannerPresidenciaUrl', 'Banner de Presidencia Municipal', AppConstants.assetBanner);

  const LogoType(this.field, this.label, this.asset);
  final String field;
  final String label;
  final String asset;
}

class InstitucionalConfigModel {
  final String escudoUrl;
  final String logoAdminUrl;
  final String bannerPresidenciaUrl;
  final DateTime? updatedAt;
  final String updatedBy;

  const InstitucionalConfigModel({
    this.escudoUrl = '',
    this.logoAdminUrl = '',
    this.bannerPresidenciaUrl = '',
    this.updatedAt,
    this.updatedBy = '',
  });

  static const empty = InstitucionalConfigModel();

  String urlFor(LogoType type) {
    switch (type) {
      case LogoType.escudo:
        return escudoUrl;
      case LogoType.logoAdmin:
        return logoAdminUrl;
      case LogoType.bannerPresidencia:
        return bannerPresidenciaUrl;
    }
  }

  factory InstitucionalConfigModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? <String, dynamic>{};
    return InstitucionalConfigModel(
      escudoUrl: toStr(d['escudoUrl']),
      logoAdminUrl: toStr(d['logoAdminUrl']),
      bannerPresidenciaUrl: toStr(d['bannerPresidenciaUrl']),
      updatedAt: toDate(d['updatedAt']),
      updatedBy: toStr(d['updatedBy']),
    );
  }
}
