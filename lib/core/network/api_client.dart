import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/app_exception.dart';
import '../storage/token_storage.dart';

class ApiClient {
  ApiClient({required TokenStorage tokenStorage, http.Client? httpClient})
    : _tokenStorage = tokenStorage,
      _httpClient = httpClient ?? http.Client();

  final TokenStorage _tokenStorage;
  final http.Client _httpClient;

  Future<dynamic> get(String endpoint) {
    return _sendRequest('GET', endpoint);
  }

  Future<dynamic> post(String endpoint, {Map<String, dynamic>? body}) {
    return _sendRequest('POST', endpoint, body: body);
  }

  Future<dynamic> put(String endpoint, {Map<String, dynamic>? body}) {
    return _sendRequest('PUT', endpoint, body: body);
  }

  Future<dynamic> delete(String endpoint) {
    return _sendRequest('DELETE', endpoint);
  }

  Future<dynamic> _sendRequest(
    String method,
    String endpoint, {
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');

    try {
      final requestHeaders = await _headers();
      final encodedBody = body == null ? null : jsonEncode(body);
      final response = switch (method) {
        'GET' => await _httpClient.get(uri, headers: requestHeaders),
        'POST' => await _httpClient.post(
          uri,
          headers: requestHeaders,
          body: encodedBody,
        ),
        'PUT' => await _httpClient.put(
          uri,
          headers: requestHeaders,
          body: encodedBody,
        ),
        'DELETE' => await _httpClient.delete(uri, headers: requestHeaders),
        _ => throw AppException('Metode request tidak didukung.'),
      };

      return _handleResponse(response);
    } on AppException {
      rethrow;
    } on SocketException {
      throw NetworkException('Tidak dapat terhubung ke server.');
    } on TimeoutException {
      throw NetworkException('Koneksi ke server terlalu lama.');
    } on FormatException {
      throw AppException('Format data dari server tidak valid.');
    } catch (_) {
      throw AppException('Terjadi kesalahan. Silakan coba lagi.');
    }
  }

  Future<Map<String, String>> _headers() async {
    final token = await _tokenStorage.getToken();
    return {
      HttpHeaders.contentTypeHeader: 'application/json',
      HttpHeaders.acceptHeader: 'application/json',
      if (token != null && token.isNotEmpty)
        HttpHeaders.authorizationHeader: 'Bearer $token',
    };
  }

  Future<dynamic> _handleResponse(http.Response response) async {
    final decodedBody = _decodeBody(response.body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decodedBody is Map<String, dynamic> &&
          decodedBody['success'] == false) {
        throw ValidationException(_extractMessage(decodedBody));
      }
      return decodedBody;
    }

    switch (response.statusCode) {
      case 400:
        throw ValidationException(_extractMessage(decodedBody));
      case 401:
        await _tokenStorage.clearSession();
        throw UnauthorizedException('Sesi berakhir. Silakan login kembali.');
      case 404:
        throw AppException('Data tidak ditemukan.');
      case >= 500:
        throw ServerException('Server sedang bermasalah. Coba lagi nanti.');
      default:
        throw AppException(_extractMessage(decodedBody));
    }
  }

  dynamic _decodeBody(String body) {
    if (body.trim().isEmpty) return null;
    final decoded = jsonDecode(body);
    if (decoded is Map<String, dynamic> || decoded is List<dynamic>) {
      return decoded;
    }
    return {'message': decoded.toString()};
  }

  String _extractMessage(dynamic decodedBody) {
    if (decodedBody is Map<String, dynamic>) {
      final message = decodedBody['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    return 'Request gagal. Periksa data dan coba lagi.';
  }
}
