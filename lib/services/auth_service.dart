import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  final String baseUrl;
  final _storage = const FlutterSecureStorage();

  AuthService(this.baseUrl);


  String get _api => '$baseUrl/wp-json/simple-jwt-login/v1';

  /// 🔐 LOGIN
  Future<void> login(String username, String password) async {
    final uri = Uri.parse('$_api/auth');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    print('LOGIN REQUEST: $username / $password');
    print('RESPONSE STATUS: ${resp.statusCode}');
    print('RESPONSE BODY: ${resp.body}');

    if (resp.statusCode != 200) {
      throw Exception('Login failed: ${resp.body}');
    }

    final data = jsonDecode(resp.body);
    final token = data['jwt_token'] ?? data['data']?['jwt'] ?? '';

    if (token.isEmpty) throw Exception('Invalid token');
    await _storage.write(key: 'jwt', value: token);
  }

  /// 🧾 VALIDATE TOKEN
  Future<bool> validate() async {
    final token = await _storage.read(key: 'jwt');
    if (token == null) return false;

    final uri = Uri.parse('$_api/token/validate');
    final resp = await http.post(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    print('VALIDATE STATUS: ${resp.statusCode}');
    print('VALIDATE BODY: ${resp.body}');

    return resp.statusCode == 200;
  }

  /// 🧑‍💻 REGISTER
  Future<void> register(String username, String email, String password, String first_name, String last_name) async {
    final uri = Uri.parse('$_api/users');
    final resp = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'user_login' : username,
        'first_name' : first_name,
        'last_name' : last_name,
        'email': email,
        'password': password,
      }),
    );

    print("""REQUEST: {
        'username': $username,
        'first_name' : $first_name,
        'last_name' : $last_name,
        'email': $email,
        'password': $password,
        'AUTH_KEY': "OluV9JtZDo",
      }""");

    print('REGISTER STATUS: ${resp.statusCode}');
    print('REGISTER BODY: ${resp.body}');

    if (resp.statusCode != 200 && resp.statusCode != 201) {
      throw Exception('Registration failed: ${resp.body}');
    }

    // If plugin returns token right after registration
    final data = jsonDecode(resp.body);
    final token = data['jwt_token'] ?? data['data']?['jwt'] ?? '';
    if (token.isNotEmpty) {
      await _storage.write(key: 'jwt', value: token);
    }
  }

  /// 🚪 LOGOUT
  Future<void> logout() async => _storage.delete(key: 'jwt');

  /// 🔑 TOKEN ACCESS
  Future<String?> get token async => _storage.read(key: 'jwt');

  /// 👤 CURRENT USER INFO
  Future<Map<String, dynamic>> me() async {
    final t = await token;
    if (t == null) throw Exception('No token');

    final uri = Uri.parse('$baseUrl/wp-json/wp/v2/users/me');
    final resp = await http.get(
      uri,
      headers: {'Authorization': 'Bearer $t', 'Accept': 'application/json'},
    );

    print('ME STATUS: ${resp.statusCode}');
    print('ME BODY: ${resp.body}');

    if (resp.statusCode != 200) {
      throw Exception('Failed to fetch user: ${resp.body}');
    }

    final m = jsonDecode(resp.body);
    final avatar = (m['avatar_urls']?['96'] ??
            m['avatar_urls']?['48'] ??
            m['avatar_urls']?['24']) as String?;

    return {
      'displayName': m['name'] ?? m['username'] ?? '',
      'avatarUrl': avatar ?? '',
      'email': m['email'] ?? '',
      'id': m['id'],
    };
  }
}
