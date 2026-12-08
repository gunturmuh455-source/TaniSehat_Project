import 'dart:typed_data';
import 'api_service.dart';

class DetectionService {
  static const double minConfidence = 0.70;

  static Future<Map<String, dynamic>> detect({
    required String plant,
    required Uint8List bytes,
  }) async {
    if (bytes.isEmpty) throw Exception('Gambar belum dipilih.');
    return ApiService.predict(plantName: plant, imageBytes: bytes);
  }
}
