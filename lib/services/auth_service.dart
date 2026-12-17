
import 'mola_service.dart';
import 'token_storage.dart';

class AuthService {
  // Registrasi akun baru
  static Future<dynamic> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await MolaService.post(
      '/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    return response;
  }

  // Login pengguna atau admin
  static Future<dynamic> login({
    required String email,
    required String password,
  }) async {
    final response = await MolaService.post(
      '/login',
      body: {
        'email': email,
        'password': password,
      },
    );

    final user = response['data']?['user'];
    final token = response['data']?['token'] ??
        response['token'];

    if (token != null) {
      await TokenStorage.saveToken(token.toString());
    }

    final role = user?['role']?.toString().toLowerCase();

    if (role != null && role.isNotEmpty) {
      await TokenStorage.saveRole(role);
    }

    return response;
  }

  // Logout
  static Future<dynamic> logout() async {
    try {
      return await MolaService.post(
        '/logout',
        requiresAuth: true,
      );
    } finally {
      await TokenStorage.removeToken();
    }
  }
}
