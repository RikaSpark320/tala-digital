import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/constants.dart';
import 'auth_service.dart';

class SeedResult {
  final int usuarios;
  final int predios;
  final int contratos;
  final int tramites;
  final int reportes;
  final int noticias;
  const SeedResult({
    this.usuarios = 0,
    this.predios = 0,
    this.contratos = 0,
    this.tramites = 0,
    this.reportes = 0,
    this.noticias = 0,
  });

  int get total => usuarios + predios + contratos + tramites + reportes + noticias;
}

class _DemoUser {
  final String key;
  final String nombre;
  final String telefono;
  final String role;
  const _DemoUser(this.key, this.nombre, this.telefono, this.role);

  String get email => '$key@${AppConstants.demoDominio}';
}

/// Carga y elimina datos ficticios para la demostración.
/// Todos los documentos llevan `demo: true` para poder borrarlos después sin tocar datos reales.
class SeedService {
  SeedService(this._auth, {FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final AuthService _auth;
  final FirebaseFirestore _db;

  static const _usuarios = <_DemoUser>[
    _DemoUser('ciudadano1', 'María Guadalupe Hernández López', '384 100 0001', AppConstants.roleCiudadano),
    _DemoUser('ciudadano2', 'José Luis Ramírez Torres', '384 100 0002', AppConstants.roleCiudadano),
    _DemoUser('ciudadano3', 'Ana Sofía Martínez Pérez', '384 100 0003', AppConstants.roleCiudadano),
    _DemoUser('ciudadano4', 'Juan Carlos Gómez Ruiz', '384 100 0004', AppConstants.roleCiudadano),
    _DemoUser('supervisor', 'Supervisión de Presidencia (demo)', '384 100 0099', AppConstants.roleSupervisor),
  ];

  /// Correos de las cuentas demo (para mostrarlos al administrador).
  static List<String> get correosDemo => _usuarios.map((u) => '${u.email} (${u.role})').toList();

  Timestamp _hace(int dias, {int horas = 0}) =>
      Timestamp.fromDate(DateTime.now().subtract(Duration(days: dias, hours: horas)));

  Future<SeedResult> cargar() async {
    // 1. Cuentas (Auth + perfil). Se reutilizan si ya existen.
    final uids = <String, String>{};
    final emails = <String, String>{};
    final batchUsers = _db.batch();
    for (var i = 0; i < _usuarios.length; i++) {
      final u = _usuarios[i];
      final uid = await _auth.getOrCreateUserWithSecondaryApp(email: u.email, password: AppConstants.demoPassword);
      uids[u.key] = uid;
      emails[u.key] = u.email;
      batchUsers.set(_db.collection(AppConstants.colUsers).doc(uid), {
        'uid': uid,
        'email': u.email,
        'nombre': u.nombre,
        'telefono': u.telefono,
        'role': u.role,
        'mustChangePassword': false,
        'activo': true,
        'demo': true,
        'createdAt': _hace(60 - i * 12),
      });
    }
    await batchUsers.commit();

    final batch = _db.batch();

    // 2. Predios catastrales
    final predios = <Map<String, dynamic>>[
      _predio('ciudadano1', '083-001-0123', 'Av. Hidalgo 45', 'Centro', 180, 1850, 120, '2025-2026', pagadoHace: 3),
      _predio('ciudadano1', '083-004-0456', 'Calle Morelos 210', 'El Refugio', 250, 2340, 0, '2026', pagadoHace: null),
      _predio('ciudadano2', '083-012-0789', 'Camino a Cuisillos km 2', 'Cuisillos', 600, 4120, 380, '2024-2026', pagadoHace: null),
      _predio('ciudadano2', '083-015-0102', 'Calle Juárez 18', 'Centro', 120, 1260, 0, '2026', pagadoHace: 12),
      _predio('ciudadano3', '083-020-0331', 'Privada Las Flores 7', 'San Isidro Mazatepec', 300, 2780, 145, '2025-2026', pagadoHace: 0),
      _predio('ciudadano4', '083-031-0890', 'Calle Allende 99', 'Ahuisculco', 220, 1990, 260, '2024-2026', pagadoHace: null),
    ];
    for (var i = 0; i < predios.length; i++) {
      final p = predios[i];
      p['ownerUid'] = uids[p['ownerKey']];
      p['ownerEmail'] = emails[p['ownerKey']];
      p.remove('ownerKey');
      batch.set(_db.collection(AppConstants.colPredios).doc('demo_predio_${i + 1}'), p);
    }

    // 3. Contratos de agua potable (ID = número de contrato)
    final contratos = <List<dynamic>>[
      ['AP-00101', 'ciudadano1', 'María Guadalupe Hernández López', 'Av. Hidalgo 45, Centro', 486.0, 'Sep-Oct 2026', 5],
      ['AP-00102', 'ciudadano2', 'José Luis Ramírez Torres', 'Calle Juárez 18, Centro', 312.5, 'Sep-Oct 2026', null],
      ['AP-00103', 'ciudadano3', 'Ana Sofía Martínez Pérez', 'Privada Las Flores 7, San Isidro', 925.0, 'May-Oct 2026', null],
      ['AP-00104', 'ciudadano4', 'Juan Carlos Gómez Ruiz', 'Calle Allende 99, Ahuisculco', 274.0, 'Sep-Oct 2026', 1],
      ['AP-00105', 'ciudadano4', 'Juan Carlos Gómez Ruiz', 'Camino Real s/n, Ahuisculco', 1340.0, 'Ene-Oct 2026', null],
    ];
    for (final c in contratos) {
      final pagadoHace = c[6] as int?;
      batch.set(_db.collection(AppConstants.colAgua).doc(c[0] as String), {
        'titular': c[2],
        'ownerEmail': emails[c[1]],
        'direccion': c[3],
        'adeudo': c[4],
        'periodos': c[5],
        'pagado': pagadoHace != null,
        'fechaPago': pagadoHace != null ? _hace(pagadoHace, horas: 2) : null,
        'referenciaPago': pagadoHace != null ? 'pi_demo_agua_${c[0]}' : '',
        'demo': true,
        'createdAt': _hace(90),
      });
    }

    // 4. Trámites
    final tramites = <List<dynamic>>[
      ['ciudadano1', 'Constancia de residencia', 'Registro Civil', 'listo', 'Puede recoger su constancia en ventanilla 2.', 40],
      ['ciudadano1', 'Licencia de construcción', 'Obras Públicas', 'en_revision', 'En revisión de planos.', 9],
      ['ciudadano2', 'Avalúo catastral', 'Catastro', 'recibido', '', 2],
      ['ciudadano2', 'Contrato de agua potable', 'Agua Potable', 'listo', 'Instalación programada.', 25],
      ['ciudadano3', 'Acta de nacimiento', 'Registro Civil', 'listo', 'Entregada.', 55],
      ['ciudadano3', 'Licencia de giro comercial', 'Obras Públicas', 'rechazado', 'Falta dictamen de Protección Civil.', 18],
      ['ciudadano3', 'Constancia de residencia', 'Registro Civil', 'en_revision', '', 4],
      ['ciudadano4', 'Licencia de construcción', 'Obras Públicas', 'recibido', '', 1],
      ['ciudadano4', 'Avalúo catastral', 'Catastro', 'en_revision', 'Visita de verificación agendada.', 6],
      ['ciudadano4', 'Acta de nacimiento', 'Registro Civil', 'recibido', '', 0],
    ];
    for (var i = 0; i < tramites.length; i++) {
      final t = tramites[i];
      final dias = t[5] as int;
      final fecha = DateTime.now().subtract(Duration(days: dias));
      batch.set(_db.collection(AppConstants.colTramites).doc('demo_tramite_${i + 1}'), {
        'ownerUid': uids[t[0]],
        'ownerEmail': emails[t[0]],
        'folio': 'TRA-${fecha.year}${fecha.month.toString().padLeft(2, '0')}-${1001 + i}',
        'tipo': t[1],
        'dependencia': t[2],
        'estatus': t[3],
        'observaciones': t[4],
        'fechaSolicitud': _hace(dias, horas: 3),
        'updatedAt': _hace(dias > 0 ? dias - 1 : 0),
        'demo': true,
      });
    }

    // 5. Reportes ciudadanos
    final reportes = <List<dynamic>>[
      ['ciudadano1', 'Bache', 'Bache profundo frente a la escuela', 'Calle Morelos esq. Hidalgo, Centro', 'resuelto', 'Bacheo realizado el día de ayer.', 30],
      ['ciudadano1', 'Luminaria fundida', 'Poste sin luz desde hace una semana', 'Av. Hidalgo 60, Centro', 'en_proceso', 'Cuadrilla asignada.', 6],
      ['ciudadano2', 'Falla de agua', 'Fuga en la banqueta', 'Calle Juárez 20, Centro', 'pendiente', '', 1],
      ['ciudadano2', 'Recolección de basura', 'No pasó el camión el martes', 'Cuisillos, calle principal', 'resuelto', 'Ruta restablecida.', 15],
      ['ciudadano3', 'Bache', 'Varios baches en el camino', 'Camino a San Isidro km 1', 'en_proceso', 'Programado para esta semana.', 8],
      ['ciudadano3', 'Luminaria fundida', 'Luminaria parpadeando', 'Privada Las Flores, San Isidro', 'pendiente', '', 0],
      ['ciudadano3', 'Otro', 'Árbol caído obstruye la calle', 'Calle Pino, El Refugio', 'resuelto', 'Retirado por Protección Civil.', 22],
      ['ciudadano4', 'Falla de agua', 'Sin agua desde la mañana', 'Ahuisculco, Calle Allende', 'en_proceso', 'Reparación en bomba.', 2],
      ['ciudadano4', 'Recolección de basura', 'Contenedor desbordado', 'Plaza de Ahuisculco', 'pendiente', '', 3],
      ['ciudadano4', 'Bache', 'Hundimiento en el pavimento', 'Calle Allende 120, Ahuisculco', 'cancelado', '', 35],
      ['ciudadano2', 'Luminaria fundida', 'Calle completamente oscura', 'Calle Zaragoza, Cuisillos', 'resuelto', 'Se cambiaron 3 lámparas.', 45],
      ['ciudadano1', 'Otro', 'Perros sueltos en el parque', 'Parque Municipal, Centro', 'pendiente', '', 5],
    ];
    for (var i = 0; i < reportes.length; i++) {
      final r = reportes[i];
      final dias = r[6] as int;
      batch.set(_db.collection(AppConstants.colReportes).doc('demo_reporte_${i + 1}'), {
        'ownerUid': uids[r[0]],
        'ownerEmail': emails[r[0]],
        'categoria': r[1],
        'titulo': r[2],
        'descripcion': '${r[2]}. Reporte de demostración.',
        'ubicacion': r[3],
        'fotoUrl': '',
        'estatus': r[4],
        'comentarioAdmin': r[5],
        'createdAt': _hace(dias, horas: 5),
        'updatedAt': _hace(dias > 0 ? dias - 1 : 0),
        'demo': true,
      });
    }

    // 6. Comunicados
    final noticias = <List<dynamic>>[
      ['presidencia', 'Mensaje del Presidente Municipal', 'Agradecemos a la ciudadanía su participación en la jornada de limpieza. Juntos hacemos de Tala un mejor lugar para vivir.', 2],
      ['noticia', 'Descuento del 15% en predial', 'Durante diciembre aplica un descuento del 15% en el pago anual del impuesto predial. Paga en línea desde Tala Digital.', 6],
      ['noticia', 'Campaña de vacunación', 'Del 1 al 15 del mes se aplicarán vacunas en el Centro de Salud. Lleva tu cartilla.', 12],
    ];
    for (var i = 0; i < noticias.length; i++) {
      final n = noticias[i];
      batch.set(_db.collection(AppConstants.colNoticias).doc('demo_noticia_${i + 1}'), {
        'tipo': n[0],
        'titulo': n[1],
        'contenido': n[2],
        'imagenUrl': '',
        'autor': n[0] == 'presidencia' ? 'Presidencia Municipal de Tala' : 'Comunicación Social',
        'fecha': _hace(n[3] as int),
        'demo': true,
      });
    }

    await batch.commit();
    return SeedResult(
      usuarios: _usuarios.length,
      predios: predios.length,
      contratos: contratos.length,
      tramites: tramites.length,
      reportes: reportes.length,
      noticias: noticias.length,
    );
  }

  Map<String, dynamic> _predio(
    String ownerKey,
    String clave,
    String direccion,
    String colonia,
    double superficie,
    double adeudo,
    double recargos,
    String periodos, {
    required int? pagadoHace,
  }) =>
      {
        'ownerKey': ownerKey,
        'claveCatastral': clave,
        'direccion': direccion,
        'coloniaLocalidad': colonia,
        'superficie': superficie,
        'adeudoBase': adeudo,
        'recargos': recargos,
        'periodos': periodos,
        'pagado': pagadoHace != null,
        'fechaPago': pagadoHace != null ? _hace(pagadoHace, horas: 1) : null,
        'referenciaPago': pagadoHace != null ? 'pi_demo_$clave' : '',
        'demo': true,
        'createdAt': _hace(90),
      };

  /// Borra todos los documentos con `demo: true`.
  /// Las cuentas de Authentication se conservan (se reutilizan en la próxima carga).
  Future<int> eliminar() async {
    const colecciones = [
      AppConstants.colPredios,
      AppConstants.colAgua,
      AppConstants.colTramites,
      AppConstants.colReportes,
      AppConstants.colNoticias,
      AppConstants.colUsers,
    ];
    var total = 0;
    for (final c in colecciones) {
      final snap = await _db.collection(c).where('demo', isEqualTo: true).get();
      if (snap.docs.isEmpty) continue;
      final batch = _db.batch();
      for (final d in snap.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
      total += snap.docs.length;
    }
    return total;
  }
}
