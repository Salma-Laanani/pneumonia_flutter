import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';

class ImageService {
  static Future<ImageData> pickImage() async {
    if (kIsWeb) {
      // ========== VERSION WEB ==========
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          return ImageData(
            bytes: file.bytes!,
            name: file.name,
            isWeb: true,
          );
        }
      }
    } else {
      // ========== VERSION MOBILE ==========
      final XFile? image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (image != null) {
        final file = File(image.path);
        final bytes = await file.readAsBytes();
        return ImageData(
          bytes: bytes,
          name: image.name,
          isWeb: false,
          file: file,
        );
      }
    }
    throw Exception('No image selected');
  }
}

class ImageData {
  final Uint8List bytes;
  final String name;
  final bool isWeb;
  final File? file;

  ImageData({
    required this.bytes,
    required this.name,
    required this.isWeb,
    this.file,
  });

  // Pour afficher l'image
  Widget get widget {
    return Image.memory(
      bytes,
      width: 300,
      height: 300,
      fit: BoxFit.cover,
    );
  }

  // CORRECTION ICI : Pour TFLite, passez TOUJOURS les bytes
  dynamic get input {
    // Sur Web ET Mobile, passez les bytes
    return bytes;  // <-- TOUJOURS bytes, pas File !
  }
}