import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_endpoints.dart';

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode, this.errors});
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final instance = ApiClient._();
  static const _tokenKey = 'vibe_tram_api_token';

  String? _token;
  String? get token => _token;
  bool get isAuthenticated => _token?.isNotEmpty == true;

  Future<void> restoreToken() async {
    _token = (await SharedPreferences.getInstance()).getString(_tokenKey);
  }

  Future<void> saveToken(String? value) async {
    _token = value;
    final preferences = await SharedPreferences.getInstance();
    if (value == null) {
      await preferences.remove(_tokenKey);
    } else {
      await preferences.setString(_tokenKey, value);
    }
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return await _send('GET', path, query: query);
    } on ApiException catch (error) {
      final transient = error.statusCode == null || error.statusCode! >= 500;
      if (!transient) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 700));
      return _send('GET', path, query: query);
    }
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) =>
      _send('POST', path, body: body);
  Future<dynamic> put(String path, {Map<String, dynamic>? body}) =>
      _send('PUT', path, body: body);
  Future<dynamic> patch(String path, {Map<String, dynamic>? body}) =>
      _send('PATCH', path, body: body);
  Future<dynamic> delete(String path, {Map<String, dynamic>? body}) =>
      _send('DELETE', path, body: body);

  Future<dynamic> upload(String path, String field, String filePath) async {
    final request = http.MultipartRequest(
        'POST', Uri.parse('${ApiEndpoints.baseUrl}$path'));
    request.headers.addAll({
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });
    request.files.add(await http.MultipartFile.fromPath(field, filePath));
    late http.Response response;
    try {
      response = await request
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
    } catch (_) {
      throw const ApiException('Không thể upload ảnh lên máy chủ.');
    }
    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
    final map = decoded is Map<String, dynamic> ? decoded : null;
    throw ApiException(map?['message'] as String? ?? 'Upload ảnh thất bại.',
        statusCode: response.statusCode,
        errors: map?['errors'] as Map<String, dynamic>?);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiEndpoints.baseUrl}$path').replace(
      queryParameters: query?.map((key, value) => MapEntry(key, '$value')),
    );
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
    late http.Response response;
    try {
      final request = http.Request(method, uri);
      request.headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      response = await request
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 20));
    } catch (_) {
      throw const ApiException(
          'Không thể kết nối máy chủ. Hãy kiểm tra Laravel đang chạy.');
    }

    final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) return decoded;
    if (response.statusCode == 401) await saveToken(null);
    final map = decoded is Map<String, dynamic> ? decoded : null;
    throw ApiException(
      map?['message'] as String? ?? 'Yêu cầu không thành công.',
      statusCode: response.statusCode,
      errors: map?['errors'] as Map<String, dynamic>?,
    );
  }
}
