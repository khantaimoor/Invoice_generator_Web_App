// Web-specific file picker implementation
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

Future<Map<String, dynamic>?> pickImageWebImpl() async {
  try {
    final html.FileUploadInputElement uploadInput =
        html.FileUploadInputElement();
    uploadInput.accept = 'image/*';
    uploadInput.click();

    await uploadInput.onChange.first;

    final files = uploadInput.files;
    if (files != null && files.isNotEmpty) {
      final file = files[0];
      final reader = html.FileReader();
      reader.readAsArrayBuffer(file);

      await reader.onLoad.first;

      final bytes = reader.result as Uint8List;

      // Create a blob URL for the image
      final blob = html.Blob([bytes]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      return {
        'path': url, // Blob URL for web
        'bytes': bytes, // Raw bytes for PDF generation
        'fileName': file.name,
      };
    }
  } catch (e) {
    // Error picking image on web
  }
  return null;
}
