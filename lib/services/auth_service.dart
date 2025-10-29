import '../core/network/api_client.dart';
import '../core/utils/storage_helper.dart';
import '../models/user.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<User> login(String email, String password) async {
    try {
      // ✅ CORRECTION: Utilisez le bon endpoint
      final response = await _apiClient.post('/auth/login', body: {
        'email': email,
        'password': password,
      });

      final token = response['token'];
      final userData = response['user'];

      await StorageHelper.saveToken(token);
      await StorageHelper.saveUser(userData);
      await StorageHelper.saveRole(userData['role']);

      return User.fromJson(userData);
    } catch (e) {
      throw Exception('Échec de connexion: $e');
    }
  }

  Future<User> register(String name, String email, String password) async {
    try {
      final response = await _apiClient.post('/auth/register', body: {
        'name': name,
        'email': email,
        'password': password,
      });

      final token = response['token'];
      final userData = response['user'];

      await StorageHelper.saveToken(token);
      await StorageHelper.saveUser(userData);
      await StorageHelper.saveRole(userData['role']);

      return User.fromJson(userData);
    } catch (e) {
      throw Exception('Échec d\'inscription: $e');
    }
  }

  Future<void> logout() async {
    try {
      await _apiClient.post('/auth/logout');
    } catch (e) {
      // Continuer même si l'appel échoue
    } finally {
      await StorageHelper.clearAll();
    }
  }

  Future<User?> getCurrentUser() async {
    final userData = await StorageHelper.getUser();
    if (userData != null) {
      return User.fromJson(userData);
    }
    return null;
  }

  Future<bool> isLoggedIn() async {
    return await StorageHelper.isLoggedIn();
  }
}