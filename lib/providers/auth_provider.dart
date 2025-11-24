import 'package:flutter/foundation.dart';
import '../services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService auth;

  bool _loading = false;
  bool _logged = false;
  String? _error;

  String? _displayName;
  String? _avatarUrl;

  AuthProvider(this.auth);

  bool get loading => _loading;
  bool get logged => _logged;
  String? get error => _error;
  String? get displayName => _displayName;
  String? get avatarUrl => _avatarUrl;

  Future<void> _loadProfile() async {
    try {
      final me = await auth.me();
      _displayName = me['displayName'] as String?;
      _avatarUrl   = me['avatarUrl'] as String?;
    } catch (_) {
      _displayName = null;
      _avatarUrl   = null;
    }
    notifyListeners();
  }

  Future<void> bootstrap() async {
    _loading = true; _error = null; notifyListeners();
    try {
      _logged = await auth.validate();   // si ya hay token, valida
      if (_logged) await _loadProfile();
    } catch (_) {
      _logged = false; _error = 'Erro ao validar sessão';
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> login(String u, String p) async {
    _loading = true; _error = null; notifyListeners();
    try {
      await auth.login(u, p);            // guarda el token
      _logged = true;                    // ✅ marca logueado inmediatamente
      await _loadProfile();              // trae nombre + avatar
    } catch (_) {
      _logged = false; _error = 'Login falhou. Verifique credenciais ou configuração JWT.';
    } finally {
      _loading = false; notifyListeners();
    }
  }

  Future<void> register(String username, String email, String password, String first_name, String last_name) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      await auth.register(username, email, password, first_name, last_name);
      _logged = await auth.validate();
    } catch (e) {
      _error = e.toString();
      _logged = false;
    }

    _loading = false;
    notifyListeners();
  }


  Future<void> logout() async {
    await auth.logout();
    _logged = false;
    _displayName = null;
    _avatarUrl = null;
    notifyListeners();
  }
}
