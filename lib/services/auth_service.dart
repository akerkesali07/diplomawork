import '../models/user_model.dart';
import 'api_client.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  final ApiClient _api = ApiClient();
  UserModel? _currentUser;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _api.hasToken && _currentUser != null;

  Future<UserModel> login(String email, String password) async {
    final res = await _api.post('/auth/login', {
      'email': email,
      'password': password,
    });
    await _api.setToken(res['token'] as String);
    _currentUser = UserModel.fromJson(Map<String, dynamic>.from(res['user']));
    return _currentUser!;
  }

  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
    String role = 'student',
  }) async {
    final res = await _api.post('/auth/register', {
      'name': name,
      'email': email,
      'password': password,
      'role': role,
    });
    await _api.setToken(res['token'] as String);
    _currentUser = UserModel.fromJson(Map<String, dynamic>.from(res['user']));
    return _currentUser!;
  }

  Future<UserModel?> tryRestoreSession() async {
    await _api.loadToken();
    if (!_api.hasToken) return null;
    try {
      final res = await _api.get('/auth/me');
      _currentUser = UserModel.fromJson(Map<String, dynamic>.from(res['user']));
      return _currentUser;
    } on ApiException {
      await _api.setToken(null);
      _currentUser = null;
      return null;
    }
  }

  Future<void> logout() async {
    await _api.setToken(null);
    _currentUser = null;
  }

  /// Replace the cached current user from server JSON (after enroll/bookmark/etc).
  void applyUser(Map<String, dynamic> json) {
    _currentUser = UserModel.fromJson(json);
  }

  Future<UserModel> updateProfile({String? name, String? avatarUrl}) async {
    final res = await _api.patch('/users/me', {
      if (name != null) 'name': name,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
    });
    _currentUser = UserModel.fromJson(Map<String, dynamic>.from(res));
    return _currentUser!;
  }
}
