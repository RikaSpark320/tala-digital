import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/utils.dart';

class ImagePickerHelper {
  ImagePickerHelper._();

  static final ImagePicker _picker = ImagePicker();

  /// Muestra una hoja inferior para elegir Cámara o Galería.
  /// [pngOnly] = true: solo galería, sin compresión (para conservar el PNG original del logotipo).
  static Future<File?> pick(BuildContext context, {bool pngOnly = false, bool allowCamera = true}) async {
    ImageSource? source = ImageSource.gallery;
    if (!pngOnly && allowCamera) {
      source = await showModalBottomSheet<ImageSource>(
        context: context,
        showDragHandle: true,
        builder: (ctx) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Tomar fotografía'),
                onTap: () => Navigator.pop(ctx, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Elegir de la galería'),
                onTap: () => Navigator.pop(ctx, ImageSource.gallery),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      );
    }
    if (source == null) return null;

    try {
      final XFile? x = pngOnly
          ? await _picker.pickImage(source: ImageSource.gallery)
          : await _picker.pickImage(source: source, maxWidth: 1600, imageQuality: 80);
      if (x == null) return null;
      if (pngOnly && !x.path.toLowerCase().endsWith('.png')) {
        if (context.mounted) AppUtils.snack(context, 'Selecciona un archivo en formato PNG.', error: true);
        return null;
      }
      return File(x.path);
    } catch (e) {
      if (context.mounted) {
        AppUtils.snack(context, 'No se pudo acceder a la cámara/galería: $e', error: true);
      }
      return null;
    }
  }
}
