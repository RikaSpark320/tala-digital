import 'dart:io';

import 'package:flutter/foundation.dart';

import '../models/audit_log_model.dart';
import '../models/dependencia_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class DependenciasViewModel extends ChangeNotifier {
  DependenciasViewModel(this._fs, this._storage, this._auth);

  final FirestoreService _fs;
  final StorageService _storage;
  final AuthService _auth;

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<DependenciaModel>> get dependencias => _fs.dependencias();

  Future<void> _audit(String accion, String detalle) => _fs.addAuditLog(AuditLog(
        accion: accion,
        detalle: detalle,
        adminUid: _auth.currentUid,
        adminEmail: _auth.currentEmail,
      ));

  Future<String?> guardar(DependenciaModel d, {File? fotoEncargado}) async {
    _saving = true;
    notifyListeners();
    try {
      final esNueva = d.id.isEmpty;
      var dep = esNueva ? d.copyWith(id: _fs.newDependenciaId()) : d;
      if (fotoEncargado != null) {
        final url = await _storage.uploadEncargado(fotoEncargado, dep.id);
        dep = dep.copyWith(encargadoFotoUrl: url);
      }
      await _fs.saveDependencia(dep);
      await _audit(esNueva ? 'CREAR_DEPENDENCIA' : 'EDITAR_DEPENDENCIA', dep.nombre);
      return null;
    } catch (e) {
      return 'No se pudo guardar la dependencia: $e';
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<String?> eliminar(DependenciaModel d) async {
    try {
      await _fs.deleteDependencia(d.id);
      await _audit('ELIMINAR_DEPENDENCIA', d.nombre);
      return null;
    } catch (e) {
      return 'No se pudo eliminar: $e';
    }
  }

  /// Carga las 5 dependencias base para la demostración.
  Future<String?> cargarDependenciasBase() async {
    _saving = true;
    notifyListeners();
    try {
      const base = <DependenciaModel>[
        DependenciaModel(
          nombre: 'Catastro',
          descripcion: 'Registro, valuación y actualización de predios del municipio.',
          horario: 'Lunes a viernes de 9:00 a 15:00 h',
          servicios: ['Pago de predial', 'Avalúos', 'Certificados catastrales', 'Transmisiones patrimoniales'],
          telefono: '384 733 0000 ext. 101',
          ubicacion: 'Presidencia Municipal, planta baja',
          encargadoNombre: 'Por designar',
          encargadoCargo: 'Director(a) de Catastro',
        ),
        DependenciaModel(
          nombre: 'Obras Públicas',
          descripcion: 'Planeación y ejecución de obra pública, licencias y permisos de construcción.',
          horario: 'Lunes a viernes de 9:00 a 15:00 h',
          servicios: ['Licencias de construcción', 'Alineamiento y número oficial', 'Reportes de vialidades'],
          telefono: '384 733 0000 ext. 120',
          ubicacion: 'Presidencia Municipal, primer piso',
          encargadoNombre: 'Por designar',
          encargadoCargo: 'Director(a) de Obras Públicas',
        ),
        DependenciaModel(
          nombre: 'Agua Potable',
          descripcion: 'Suministro de agua potable, alcantarillado y saneamiento.',
          horario: 'Lunes a viernes de 8:00 a 15:00 h, sábado de 9:00 a 13:00 h',
          servicios: ['Pago de servicio', 'Contratos nuevos', 'Reporte de fugas', 'Cambio de titular'],
          telefono: '384 733 0000 ext. 130',
          ubicacion: 'Oficinas de Agua Potable de Tala',
          encargadoNombre: 'Por designar',
          encargadoCargo: 'Director(a) de Agua Potable',
        ),
        DependenciaModel(
          nombre: 'Registro Civil',
          descripcion: 'Actos y documentos del estado civil de las personas.',
          horario: 'Lunes a viernes de 9:00 a 15:00 h',
          servicios: ['Actas de nacimiento', 'Matrimonios', 'Defunciones', 'Copias certificadas'],
          telefono: '384 733 0000 ext. 140',
          ubicacion: 'Presidencia Municipal, planta baja',
          encargadoNombre: 'Por designar',
          encargadoCargo: 'Oficial del Registro Civil',
        ),
        DependenciaModel(
          nombre: 'Seguridad Pública',
          descripcion: 'Prevención del delito, vigilancia y atención de emergencias.',
          horario: 'Servicio 24 horas, los 365 días',
          servicios: ['Emergencias 911', 'Vigilancia', 'Prevención del delito', 'Protección Civil'],
          telefono: '911',
          ubicacion: 'Comandancia Municipal de Tala',
          encargadoNombre: 'Por designar',
          encargadoCargo: 'Comisario(a) de Seguridad Pública',
        ),
      ];
      for (final d in base) {
        await _fs.saveDependencia(d.copyWith(id: _fs.newDependenciaId()));
      }
      await _audit('CARGA_DEPENDENCIAS_BASE', '${base.length} dependencias');
      return null;
    } catch (e) {
      return 'No se pudieron cargar las dependencias: $e';
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
