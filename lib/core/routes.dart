import 'package:flutter/material.dart';

import '../models/dependencia_model.dart';
import '../models/reporte_ciudadano.dart';
import '../views/admin/agua_tramites_admin_view.dart';
import '../views/admin/alta_ciudadano_view.dart';
import '../views/admin/audit_log_view.dart';
import '../views/admin/branding_admin_view.dart';
import '../views/admin/dashboard_view.dart';
import '../views/admin/dependencia_form_view.dart';
import '../views/admin/dependencias_admin_view.dart';
import '../views/admin/noticias_alertas_admin_view.dart';
import '../views/admin/predios_admin_view.dart';
import '../views/admin/reportes_admin_view.dart';
import '../views/ciudadano/dependencia_detalle_view.dart';
import '../views/ciudadano/noticias_view.dart';
import '../views/ciudadano/reporte_form_view.dart';

class AppRoutes {
  AppRoutes._();

  // Administrador
  static const adminBranding = '/admin/branding';
  static const adminAlta = '/admin/alta';
  static const adminPredios = '/admin/predios';
  static const adminDependencias = '/admin/dependencias';
  static const adminDependenciaForm = '/admin/dependencias/form';
  static const adminReportes = '/admin/reportes';
  static const adminNoticiasAlertas = '/admin/noticias-alertas';
  static const adminAguaTramites = '/admin/agua-tramites';
  static const adminAudit = '/admin/bitacora';
  static const adminDashboard = '/admin/dashboard';

  // Ciudadano
  static const dependenciaDetalle = '/dependencia';
  static const reporteForm = '/reporte/form';
  static const noticias = '/noticias';

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;
    Widget page;
    switch (settings.name) {
      case adminBranding:
        page = const BrandingAdminView();
        break;
      case adminAlta:
        page = const AltaCiudadanoView();
        break;
      case adminPredios:
        page = const PrediosAdminView();
        break;
      case adminDependencias:
        page = const DependenciasAdminView();
        break;
      case adminDependenciaForm:
        page = DependenciaFormView(dependencia: args is DependenciaModel ? args : null);
        break;
      case adminReportes:
        page = const ReportesAdminView();
        break;
      case adminNoticiasAlertas:
        page = const NoticiasAlertasAdminView();
        break;
      case adminAguaTramites:
        page = const AguaTramitesAdminView();
        break;
      case adminAudit:
        page = const AuditLogView();
        break;
      case adminDashboard:
        page = const DashboardView();
        break;
      case dependenciaDetalle:
        if (args is! DependenciaModel) return null;
        page = DependenciaDetalleView(dependencia: args);
        break;
      case reporteForm:
        page = ReporteFormView(reporte: args is ReporteCiudadano ? args : null);
        break;
      case noticias:
        page = const NoticiasView();
        break;
      default:
        return null;
    }
    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
