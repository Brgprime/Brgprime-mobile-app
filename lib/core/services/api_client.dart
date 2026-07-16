import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Thrown for any non-2xx API response (or a network failure with status 0).
class ApiException implements Exception {
  final String message;
  final int status;
  final dynamic details;
  ApiException(this.message, this.status, [this.details]);

  /// Backend error code for structured cases (e.g. LISTING_LIMIT_REACHED).
  String? get code => details is Map ? details['code'] as String? : null;

  @override
  String toString() => message;
}

/// Unwrapped `{ success, data, meta, message }` envelope.
class ApiResponse {
  final dynamic data;
  final Map<String, dynamic>? meta;
  final String? message;
  ApiResponse(this.data, this.meta, this.message);
}

/// Central HTTP client for the BRG Prime backend.
/// Singleton; holds the JWT in memory and mirrors it to SharedPreferences
/// under `user_token` (shared with UserProvider + the router guard).
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  String? _token;
  String? get token => _token;

  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('user_token');
  }

  Future<void> setToken(String? value) async {
    _token = value;
    final prefs = await SharedPreferences.getInstance();
    if (value != null && value.isNotEmpty) {
      await prefs.setString('user_token', value);
    } else {
      await prefs.remove('user_token');
    }
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final qp = <String, String>{};
    query?.forEach((k, v) {
      if (v != null && '$v'.isNotEmpty) qp[k] = '$v';
    });
    return Uri.parse('${AppConstants.apiUrl}$path')
        .replace(queryParameters: qp.isEmpty ? null : qp);
  }

  Map<String, String> _headers({bool json = true}) => {
        if (json) 'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<ApiResponse> get(String path, {Map<String, dynamic>? query}) =>
      _send(() => http.get(_uri(path, query), headers: _headers()));

  Future<ApiResponse> post(String path, {Object? body}) => _send(() =>
      http.post(_uri(path), headers: _headers(), body: jsonEncode(body ?? {})));

  Future<ApiResponse> patch(String path, {Object? body}) => _send(() =>
      http.patch(_uri(path), headers: _headers(), body: jsonEncode(body ?? {})));

  Future<ApiResponse> delete(String path) =>
      _send(() => http.delete(_uri(path), headers: _headers()));

  Future<ApiResponse> _send(Future<http.Response> Function() run) async {
    http.Response res;
    try {
      res = await run().timeout(AppConstants.apiTimeout);
    } catch (_) {
      throw ApiException('Cannot reach the server. Check your connection.', 0);
    }
    return _parse(res);
  }

  Future<ApiResponse> _parse(http.Response res) async {
    final Map<String, dynamic> body =
        res.body.isNotEmpty ? jsonDecode(res.body) as Map<String, dynamic> : {};

    if (res.statusCode >= 400 || body['success'] == false) {
      if (res.statusCode == 401) await setToken(null);
      final err = body['error'] as Map<String, dynamic>?;
      throw ApiException(
        err?['message'] as String? ?? 'Request failed (${res.statusCode}).',
        res.statusCode,
        err?['details'],
      );
    }

    return ApiResponse(
      body['data'],
      body['meta'] as Map<String, dynamic>?,
      body['message'] as String?,
    );
  }

  /// Multipart upload of a single file. Returns the parsed response.
  Future<ApiResponse> uploadFile(String path,
      {required String field, required String filePath}) async {
    final req = http.MultipartRequest('POST', _uri(path));
    if (_token != null) req.headers['Authorization'] = 'Bearer $_token';
    req.files.add(await http.MultipartFile.fromPath(field, filePath));
    http.Response res;
    try {
      final streamed = await req.send().timeout(AppConstants.apiTimeout);
      res = await http.Response.fromStream(streamed);
    } catch (_) {
      throw ApiException('Cannot reach the server. Check your connection.', 0);
    }
    return _parse(res);
  }
}
