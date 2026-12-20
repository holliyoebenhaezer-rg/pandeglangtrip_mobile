import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService api;

  UserModel? _user;
  Map<String, int> _stats = const {'pending': 0, 'paid': 0, 'cancelled': 0};
  bool _initialized = false;
  bool _loading = false;
  String? _error;

  AuthProvider(this.api);

  UserModel? get user => _user;
  Map<String, int> get stats => _stats;
  bool get initialized => _initialized;
  bool get loading => _loading;
  bool get isAuthenticated => _user != null;
  String? get error => _error;
  String get currentBaseUrl => api.currentBaseUrl;

  Future<void> bootstrap() async {
    await api.init();
    final token = await api.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        await refreshProfile();
      } catch (_) {
        await api.clearToken();
        _user = null;
      }
    }
    _initialized = true;
    notifyListeners();
  }

  Future<void> updateServerUrl(String url) async {
    await api.setBaseUrl(url);
    notifyListeners();
  }

  Future<bool> login({required String email, required String password}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.postJson(
        '/auth/login',
        data: {'email': email.trim(), 'password': password},
      );

      final token = (res['token'] ?? '').toString();
      final userJson = Map<String, dynamic>.from(res['user'] as Map);
      final parsedUser = UserModel.fromJson(userJson);

      if (!parsedUser.isWisatawan && !parsedUser.isPengelola) {
        _error = 'Akun tidak memiliki hak akses ke aplikasi.';
        _loading = false;
        notifyListeners();
        return false;
      }

      if (token.isEmpty) {
        _error = 'Token autentikasi tidak tersedia.';
        _loading = false;
        notifyListeners();
        return false;
      }

      await api.saveToken(token);
      _user = parsedUser;
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
    required String phone,
    required String address,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await api.postJson(
        '/auth/register',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'password': password,
          'password_confirmation': passwordConfirmation,
          'phone': phone.trim(),
          'address': address.trim(),
        },
      );

      final token = (res['token'] ?? '').toString();
      final userJson = Map<String, dynamic>.from(res['user'] as Map);
      await api.saveToken(token);
      _user = UserModel.fromJson(userJson);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> refreshProfile() async {
    final res = await api.getJson('/auth/me');
    if (res['user'] is Map) {
      _user = UserModel.fromJson(Map<String, dynamic>.from(res['user'] as Map));
    }
    if (res['stats'] is Map) {
      final rawStats = res['stats'] as Map;
      _stats = {
        'pending': (rawStats['pending'] as num?)?.toInt() ?? 0,
        'paid': (rawStats['paid'] as num?)?.toInt() ?? 0,
        'cancelled': (rawStats['cancelled'] as num?)?.toInt() ?? 0,
      };
    }
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await api.postJson('/auth/logout');
    } catch (_) {
      // Tetap hapus token lokal agar sesi bersih di HP
    }
    await api.clearToken();
    _user = null;
    _stats = const {'pending': 0, 'paid': 0, 'cancelled': 0};
    notifyListeners();
  }
}
