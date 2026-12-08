import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

/// Klien REST untuk backend FastAPI Tani Sehat.
/// Token disimpan di memori; untuk produksi, persistensikan dengan
/// flutter_secure_storage/shared_preferences dan jangan hardcode secret.
class ApiService {
  static const String androidEmulatorUrl = 'http://10.0.2.2:8000';
  static const String webUrl = 'http://127.0.0.1:8000';
  // Untuk HP fisik jalankan dengan --dart-define=API_BASE_URL=http://IP-KOMPUTER:8000
  static const String _definedBaseUrl = String.fromEnvironment('API_BASE_URL');
  static String? _customBaseUrl;
  static String? _token;

  static String get baseUrl => _customBaseUrl ??
      (_definedBaseUrl.isNotEmpty ? _definedBaseUrl.replaceFirst(RegExp(r'/$'), '') :
      (kIsWeb ? webUrl :
       defaultTargetPlatform == TargetPlatform.android
           ? androidEmulatorUrl
           : webUrl));

  /// Panggil untuk HP fisik, contoh: http://192.168.1.20:8000
  static void configureBaseUrl(String url) {
    _customBaseUrl = url.trim().replaceFirst(RegExp(r'/$'), '');
  }

  static void setToken(String? token) => _token = token;
  static String? get token => _token;

  static Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
  };

  static Map<String, dynamic> _decode(http.Response response) {
    final dynamic decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respons backend tidak valid.');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(decoded['detail']?.toString() ?? 'Permintaan gagal (${response.statusCode}).');
    }
    return decoded;
  }

  static Future<Map<String, dynamic>> _get(String path) async {
    final response = await http.get(Uri.parse('$baseUrl$path'), headers: _headers)
        .timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  static Future<Map<String, dynamic>> _post(String path, Map<String, dynamic> body,
      {bool authenticated = true}) async {
    final headers = <String, String>{..._headers, 'Content-Type': 'application/json'};
    if (!authenticated) headers.remove('Authorization');
    final response = await http.post(Uri.parse('$baseUrl$path'),
      headers: headers, body: jsonEncode(body)).timeout(const Duration(seconds: 30));
    return _decode(response);
  }

  static Future<List<dynamic>> getPlants() async {
    final data = await _get('/plants');
    return List<dynamic>.from(data['plants'] ?? const []);
  }

  static Future<Map<String, dynamic>> predict({
    required String plantName,
    required Uint8List imageBytes,
  }) async {
    final request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict'));
    request.headers.addAll(_headers);
    request.fields['plant'] = plantName.toLowerCase().trim();
request.files.add(
  http.MultipartFile.fromBytes(
    'image',
    imageBytes,
    filename: 'leaf.jpg',
    contentType: MediaType('image', 'jpeg'),
  ),
);
    final streamed = await request.send().timeout(const Duration(seconds: 120));
    return _decode(await http.Response.fromStream(streamed));
  }

  static Future<Map<String, dynamic>> getHistory() => _get('/history');
  static Future<Map<String, dynamic>> getDiseases({String? plant}) =>
      _get('/diseases${plant == null ? '' : '?plant=${Uri.encodeQueryComponent(plant)}'}');
  static Future<Map<String, dynamic>> getDiseaseDetail(int id) => _get('/diseases/$id');
  static Future<Map<String, dynamic>> getProducts({String? category}) =>
      _get('/products${category == null ? '' : '?category=${Uri.encodeQueryComponent(category)}'}');
  static Future<Map<String, dynamic>> getProduct(String code) => _get('/products/${Uri.encodeComponent(code)}');

  static Future<Map<String, dynamic>> register({required String name, required String email, required String password}) async {
    final data = await _post('/auth/register', {'nama': name, 'email': email, 'password': password}, authenticated: false);
    setToken(data['token']?.toString());
    return data;
  }

  static Future<Map<String, dynamic>> login({required String email, required String password}) async {
    final data = await _post('/auth/login', {'email': email, 'password': password}, authenticated: false);
    setToken(data['token']?.toString());
    return data;
  }

  static Future<void> logout() async => setToken(null);
  static Future<Map<String, dynamic>> getProfile() => _get('/auth/me');
  static Future<Map<String, dynamic>> health() => _get('/');
  static Future<Map<String, dynamic>> getAddresses() => _get('/addresses');
  static Future<Map<String, dynamic>> addAddress({required String recipient, required String phone, required String fullAddress, bool primary = false}) =>
      _post('/addresses', {'nama_penerima': recipient, 'telepon': phone, 'alamat_lengkap': fullAddress, 'utama': primary});
  static Future<Map<String, dynamic>> updateAddress(int id, {required String recipient, required String phone, required String fullAddress, bool primary = false}) async {
    final response = await http.put(Uri.parse('$baseUrl/addresses/$id'), headers: {..._headers, 'Content-Type': 'application/json'},
      body: jsonEncode({'nama_penerima': recipient, 'telepon': phone, 'alamat_lengkap': fullAddress, 'utama': primary})).timeout(const Duration(seconds: 30));
    return _decode(response);
  }
  static Future<Map<String, dynamic>> deleteAddress(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/addresses/$id'), headers: _headers).timeout(const Duration(seconds: 30));
    return _decode(response);
  }
  static Future<Map<String, dynamic>> getCart() => _get('/cart');
  static Future<Map<String, dynamic>> addCartItem({required String productCode, int quantity = 1}) =>
      _post('/cart/items', {'produk_kode': productCode, 'jumlah': quantity});
  static Future<Map<String, dynamic>> updateCartItem({required String productCode, required int quantity}) async {
    final response = await http.put(Uri.parse('$baseUrl/cart/items/${Uri.encodeComponent(productCode)}'),
      headers: {..._headers, 'Content-Type': 'application/json'}, body: jsonEncode({'jumlah': quantity}))
      .timeout(const Duration(seconds: 30));
    return _decode(response);
  }
  static Future<Map<String, dynamic>> removeCartItem(String productCode) async {
    final response = await http.delete(Uri.parse('$baseUrl/cart/items/${Uri.encodeComponent(productCode)}'), headers: _headers);
    return _decode(response);
  }
  static Future<Map<String, dynamic>> checkout({required int addressId, required String paymentMethod}) =>
      _post('/orders', {'alamat_id': addressId, 'metode_pembayaran': paymentMethod == 'Transfer Manual' ? 'Transfer' : paymentMethod});
  static Future<Map<String, dynamic>> getOrders() => _get('/orders');
}
