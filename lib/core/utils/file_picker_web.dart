import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
// Conditional import for web
import 'file_picker_web_impl.dart'
    if (dart.library.io) 'file_picker_mobile_impl.dart' as picker_impl;

/// Cross-platform file picker for images
class CrossPlatformFilePicker {
  static final ImagePicker _picker = ImagePicker();

  /// Pick an image from gallery
  /// Returns: Map with 'path' (String?) and 'bytes' (Uint8List?) for web
  static Future<Map<String, dynamic>?> pickImage() async {
    if (kIsWeb) {
      return await _pickImageWeb();
    } else {
      return await _pickImageMobile();
    }
  }

  /// Pick image on mobile platforms
  static Future<Map<String, dynamic>?> _pickImageMobile() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        return {
          'path': image.path,
          'bytes': null,
        };
      }
    } catch (e) {
      // Error picking image on mobile
    }
    return null;
  }

  /// Pick image on web platform
  static Future<Map<String, dynamic>?> _pickImageWeb() async {
    return picker_impl.pickImageWebImpl();
  }

  /// Convert XFile to bytes (for both platforms)
  static Future<Uint8List?> xFileToBytes(XFile file) async {
    try {
      return await file.readAsBytes();
    } catch (e) {
      // Error converting XFile to bytes
      return null;
    }
  }
}
