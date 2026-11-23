import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

import '../models/institucional_config_model.dart';

class StorageService {
  StorageService({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  String _ts() => DateTime.now().millisecondsSinceEpoch.toString();

  static String contentTypeFor(String path) {
    final p = path.toLowerCase();
    if (p.endsWith('.png')) return 'image/png';
    if (p.endsWith('.webp')) return 'image/webp';
    if (p.endsWith('.heic')) return 'image/heic';
    return 'image/jpeg';
  }

  static String _ext(String path) {
    final p = path.toLowerCase();
    final dot = p.lastIndexOf('.');
    if (dot == -1 || dot == p.length - 1) return 'jpg';
    return p.substring(dot + 1);
  }

  Future<String> _upload(File file, String path, String contentType) async {
    final ref = _storage.ref(path);
    final task = await ref.putFile(file, SettableMetadata(contentType: contentType));
    return task.ref.getDownloadURL();
  }

  /// Logotipos PNG en branding/. El nombre incluye un timestamp para evitar caché de imágenes antiguas.
  Future<String> uploadBranding(File file, LogoType type) =>
      _upload(file, 'branding/${type.name}_${_ts()}.png', 'image/png');

  Future<String> uploadEncargado(File file, String dependenciaId) =>
      _upload(file, 'encargados/${dependenciaId}_${_ts()}.${_ext(file.path)}', contentTypeFor(file.path));

  Future<String> uploadReporte(File file, String uid) =>
      _upload(file, 'reportes/$uid/${_ts()}.${_ext(file.path)}', contentTypeFor(file.path));

  Future<String> uploadNoticia(File file) =>
      _upload(file, 'noticias/${_ts()}.${_ext(file.path)}', contentTypeFor(file.path));
}
