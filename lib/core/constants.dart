class AppConstants {
  AppConstants._();

  static const appName = 'Tala Digital';
  static const institucion = 'Gobierno Municipal de Tala, Jalisco';

  // Roles
  static const roleAdmin = 'admin';
  static const roleCiudadano = 'ciudadano';
  static const roleSupervisor = 'supervisor';

  // Datos de demostración
  static const demoPassword = 'TalaDemo2026';
  static const demoDominio = 'demo.tala.mx';

  // Colecciones de Firestore
  static const colUsers = 'users';
  static const colPredios = 'predios';
  static const colDependencias = 'dependencias';
  static const colConfig = 'configuracion';
  static const docInstitucional = 'institucional';
  static const colReportes = 'reportes';
  static const colAlertas = 'alertas';
  static const docAlertaActual = 'actual';
  static const colNoticias = 'noticias';
  static const colTramites = 'tramites';
  static const colAgua = 'agua_contratos';
  static const colAudit = 'audit_logs';

  // Assets locales de respaldo
  static const assetEscudo = 'assets/images/escudo_tala.png';
  static const assetLogoAdmin = 'assets/images/logo_administracion.png';
  static const assetBanner = 'assets/images/banner_presidencia.png';
  static const assetPlaceholderNoticia = 'assets/images/placeholder_noticia.png';

  // Catálogos
  static const categoriasReporte = <String>[
    'Bache',
    'Luminaria fundida',
    'Falla de agua',
    'Recolección de basura',
    'Otro',
  ];

  static const nivelesAlerta = <String>['Preventiva', 'Alta', 'Emergencia'];

  static const tiposTramite = <String>[
    'Constancia de residencia',
    'Licencia de construcción',
    'Acta de nacimiento',
    'Licencia de giro comercial',
    'Avalúo catastral',
    'Contrato de agua potable',
  ];

  static const dependenciasBase = <String>[
    'Catastro',
    'Obras Públicas',
    'Agua Potable',
    'Registro Civil',
    'Seguridad Pública',
  ];

  // Notificaciones
  static const topicAlertas = 'alertas';
  static const channelId = 'tala_alertas';
  static const channelName = 'Alertas de Tala';

  // Stripe: monto mínimo aceptado en MXN
  static const montoMinimoMxn = 10.0;
}
