import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/api_config.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => message;
}

class ApiService {
  static const String _tokenKey = 'pandeglangtrip_sanctum_token';
  static const String _baseUrlKey = 'pandeglangtrip_api_base_url';

  final FlutterSecureStorage? _storage;
  late final Dio _dio;
  String _currentBaseUrl = _resolveInitialBaseUrl();
  String? _memoryToken;

  static bool get _isHostedUnderLaravelMobile =>
      kIsWeb &&
      Uri.base.scheme.startsWith('http') &&
      Uri.base.path.startsWith('/mobile');

  static String _resolveInitialBaseUrl() {
    if (_isHostedUnderLaravelMobile) {
      return '${Uri.base.origin}/api';
    }
    return ApiConfig.defaultBaseUrl;
  }

  ApiService({FlutterSecureStorage? storage, bool enableSecureStorage = true})
    : _storage = enableSecureStorage
          ? (storage ?? const FlutterSecureStorage())
          : null {
    _dio = Dio(
      BaseOptions(
        baseUrl: _currentBaseUrl,
        connectTimeout: ApiConfig.connectTimeout,
        receiveTimeout: ApiConfig.receiveTimeout,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          options.headers['ngrok-skip-browser-warning'] = 'true';
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          if (e.response?.statusCode == 401) {
            await clearToken();
          }
          return handler.next(e);
        },
      ),
    );
  }

  String get currentBaseUrl => _currentBaseUrl;

  Future<void> init() async {
    if (_isHostedUnderLaravelMobile) {
      _setBaseUrlInternal('${Uri.base.origin}/api');
      return;
    }
    if (_storage == null) return;
    try {
      final savedUrl = await _storage.read(key: _baseUrlKey);
      if (savedUrl != null && savedUrl.trim().isNotEmpty) {
        _setBaseUrlInternal(savedUrl);
      }
    } catch (_) {}
  }

  Future<String> setBaseUrl(String rawUrl) async {
    final normalized = _normalizeApiBaseUrl(rawUrl);
    _setBaseUrlInternal(normalized);
    if (_storage != null) {
      try {
        await _storage.write(key: _baseUrlKey, value: normalized);
      } catch (_) {}
    }
    return normalized;
  }

  void _setBaseUrlInternal(String normalizedUrl) {
    _currentBaseUrl = normalizedUrl;
    _dio.options.baseUrl = normalizedUrl;
  }

  static String _normalizeApiBaseUrl(String rawUrl) {
    var trimmed = rawUrl.trim();
    if (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    if (!trimmed.endsWith('/api')) {
      trimmed = '$trimmed/api';
    }
    return trimmed;
  }

  Future<void> saveToken(String token) async {
    _memoryToken = token;
    if (_storage == null) return;
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (_) {}
  }

  Future<String?> getToken() async {
    if (_memoryToken != null) return _memoryToken;
    if (_storage == null) return null;
    try {
      return await _storage.read(key: _tokenKey);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearToken() async {
    _memoryToken = null;
    if (_storage == null) return;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get<dynamic>(
        path,
        queryParameters: queryParameters,
      );
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<Map<String, dynamic>> putJson(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.put<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(path, data: data);
      return _asMap(response.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<Uint8List> downloadPdfBytes(String path) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {
            'Accept': 'application/pdf',
            'ngrok-skip-browser-warning': 'true',
          },
        ),
      );
      return Uint8List.fromList(response.data ?? <int>[]);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  // Mengambil media gambar melalui API terautentikasi.
  Future<Uint8List> getImageBytes(String path) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'image/*'},
        ),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw const ApiException('Data gambar tidak tersedia.');
      }

      return Uint8List.fromList(bytes);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  // Mengirim formulir beserta file melalui REST API.
  Future<Map<String, dynamic>> postMultipart(
    String path, {
    required FormData data,
  }) async {
    try {
      final response = await _dio.post<dynamic>(
        path,
        data: data,
        options: Options(contentType: 'multipart/form-data'),
      );

      return _asMap(response.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<Map<String, dynamic>> deleteJson(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _dio.delete<dynamic>(path, data: data);

      return _asMap(response.data);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Future<({Uint8List bytes, String mimeType})> getVideoBytes(
    String path,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        path,
        options: Options(
          responseType: ResponseType.bytes,
          headers: {'Accept': 'application/json, video/mp4, video/webm'},
        ),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw const ApiException('Data video tidak tersedia.');
      }

      if (bytes.length > 20 * 1024 * 1024) {
        throw const ApiException('Ukuran video melebihi 20 MB.');
      }

      final mimeType = response.headers
          .value('content-type')
          ?.split(';')
          .first
          .trim()
          .toLowerCase();

      if (mimeType != 'video/mp4' && mimeType != 'video/webm') {
        throw const ApiException('Format video dari server tidak didukung.');
      }

      return (bytes: Uint8List.fromList(bytes), mimeType: mimeType!);
    } on DioException catch (e) {
      throw _toApiException(e);
    }
  }

  Map<String, dynamic> _asMap(dynamic data) {
    if (data is Map<String, dynamic>) {
      return data;
    }
    if (data is Map) {
      return Map<String, dynamic>.from(data);
    }
    return <String, dynamic>{};
  }

  ApiException _toApiException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      final errors = map['errors'] is Map
          ? Map<String, dynamic>.from(map['errors'] as Map)
          : null;
      if (errors != null && errors.isNotEmpty) {
        final firstValue = errors.values.first;
        if (firstValue is List && firstValue.isNotEmpty) {
          return ApiException(
            firstValue.first.toString(),
            statusCode: status,
            errors: errors,
          );
        }
      }
      final msg = map['message']?.toString();
      if (msg != null && msg.isNotEmpty) {
        return ApiException(msg, statusCode: status, errors: errors);
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return ApiException(
        'Tidak dapat terhubung ke server ($currentBaseUrl). Pastikan Laravel & Ngrok aktif.',
        statusCode: status,
      );
    }

    return ApiException(
      e.message ?? 'Terjadi kesalahan komunikasi dengan server.',
      statusCode: status,
    );
  }
}
