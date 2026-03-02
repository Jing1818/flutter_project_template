import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:cross_file/cross_file.dart';
import 'package:http/http.dart' as http;
import 'api_exception.dart';
import 'package:api_sdk/rest/api_helpers/result_code.dart';

typedef TokenProvider = Future<String?> Function();
typedef UnauthorizedCallback = void Function();
typedef LogCallback = void Function(String message);

class ApiClient {
  final String? baseUrl;
  final Duration timeout;
  final TokenProvider? tokenProvider;
  final UnauthorizedCallback? onUnauthorized;
  final bool enableLogging;
  final LogCallback? logCallback;

  ApiClient({
    this.baseUrl,
    this.timeout = const Duration(seconds: 30),
    this.tokenProvider,
    this.onUnauthorized,
    this.enableLogging = true,
    this.logCallback,
  });

  void _log(String message) {
    if (enableLogging) {
      if (logCallback != null) {
        // Simple sanitization for potential sensitive data
        // This is a basic example; production apps need more robust filtering
        String cleanMessage = message;
        if (cleanMessage.contains('Authorization')) {
          cleanMessage = cleanMessage.replaceAll(
              RegExp(r'Bearer\s+[a-zA-Z0-9._-]+'), 'Bearer ***');
        }

        // Truncate overly long messages (e.g. large JSON bodies)
        if (cleanMessage.length > 2000) {
          cleanMessage = '${cleanMessage.substring(0, 2000)}... [Truncated]';
        }

        logCallback!(cleanMessage);
      } else {
        // Fallback or no-op
        // print('[ApiClient] $message');
      }
    }
  }

  Uri _buildUri(String url) {
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Uri.parse(url);
    }
    if (baseUrl != null) {
      String cleanBase = baseUrl!.endsWith('/')
          ? baseUrl!.substring(0, baseUrl!.length - 1)
          : baseUrl!;
      String cleanUrl = url.startsWith('/') ? url : '/$url';
      return Uri.parse('$cleanBase$cleanUrl');
    }
    return Uri.parse(url);
  }

  Future<Map<String, String>> _getHeaders() async {
    final Map<String, String> headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (tokenProvider != null) {
      final String? token = await tokenProvider!();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  dynamic _returnResponse(http.Response response) {
    _log('Status Code: ${response.statusCode}');
    _log('Response Body: ${response.body}');

    dynamic responseJson;
    try {
      responseJson = json.decode(utf8.decode(response.bodyBytes));
    } catch (e) {
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return response.body;
      }
    }

    switch (response.statusCode) {
      case ResultCode.SUCCESS:
        if (responseJson is Map<String, dynamic> &&
            responseJson.containsKey('code')) {
          final code = responseJson['code'];
          if (code == ResultCode.UNAUTHORIZED) {
            throw UnauthorisedException('未授权: ${responseJson['message']}');
          }
        }
        return responseJson;
      case ResultCode.UNAUTHORIZED:
        throw UnauthorisedException(
            '未授权: ${responseJson is Map ? responseJson['message'] : "Unauthorized"}');
      case ResultCode.FORBIDDEN:
        throw UnauthorisedException(
            '拒绝访问: ${responseJson is Map ? responseJson['message'] : "Forbidden"}');
      case ResultCode.NOT_FOUND:
        throw FetchDataException(
            'Not Found: ${responseJson is Map ? responseJson['message'] : "404 Not Found"}');
      case ResultCode.METHOD_NOT_ALLOWED:
        throw FetchDataException(
            'Method Not Allowed: ${responseJson is Map ? responseJson['message'] : "405 Method Not Allowed"}');
      case ResultCode.UNPROCESSABLE_ENTITY:
        throw FetchDataException(
            'Unprocessable Entity: ${responseJson is Map ? responseJson['message'] : "422 Unprocessable Entity"}');
      case ResultCode.FAIL:
      default:
        throw FetchDataException(
            '后端服务异常: ${responseJson is Map ? responseJson['message'] : "Status Code: ${response.statusCode}"}');
    }
  }

  Future<dynamic> _performRequest(Future<http.Response> Function() requestFn,
      String method, String url) async {
    _log('Request: $method $url');

    try {
      final response = await requestFn().timeout(timeout);
      return _returnResponse(response);
    } on UnauthorisedException {
      _log('Error: Unauthorized');
      onUnauthorized?.call();
      rethrow;
    } on SocketException {
      _log('Error: No Internet connection');
      throw FetchDataException('No Internet connection');
    } on TimeoutException {
      _log('Error: Request timeout');
      throw FetchDataException('Request timeout');
    } catch (e) {
      _log('Error: $e');
      rethrow;
    }
  }

  Future<dynamic> delete(String url) async {
    return _performRequest(() async {
      final headers = await _getHeaders();
      _log('Headers: $headers');
      return http.delete(_buildUri(url), headers: headers);
    }, 'DELETE', url);
  }

  Future<dynamic> get(String url) async {
    return _performRequest(() async {
      final headers = await _getHeaders();
      _log('Headers: $headers');
      return http.get(_buildUri(url), headers: headers);
    }, 'GET', url);
  }

  Future<dynamic> post(String url, dynamic body) async {
    return _performRequest(() async {
      final headers = await _getHeaders();
      final bodyToSend = (body is String) ? body : json.encode(body);
      _log('Headers: $headers');
      _log('Body: $bodyToSend');
      return http.post(_buildUri(url), body: bodyToSend, headers: headers);
    }, 'POST', url);
  }

  Future<dynamic> put(String url, dynamic body) async {
    return _performRequest(() async {
      final headers = await _getHeaders();
      final bodyToSend = (body is String) ? body : json.encode(body);
      _log('Headers: $headers');
      _log('Body: $bodyToSend');
      return http.put(_buildUri(url), body: bodyToSend, headers: headers);
    }, 'PUT', url);
  }

  Future<dynamic> upload(String url, XFile file) async {
    return _performRequest(() async {
      final uri = _buildUri(url);
      final request = http.MultipartRequest('POST', uri);

      final headers = await _getHeaders();
      request.headers.addAll(headers);

      final bytes = await file.readAsBytes();
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: file.name,
      ));

      _log('Headers: $headers');
      _log('File: ${file.name}, Size: ${bytes.length}');

      final streamedResponse = await request.send();
      return http.Response.fromStream(streamedResponse);
    }, 'UPLOAD', url);
  }
}
