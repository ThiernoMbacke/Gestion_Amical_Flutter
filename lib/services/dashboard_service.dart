import '../core/network/api_client.dart';
import '../models/dashboard_stats.dart';
import '../models/mouvement_caisse.dart';
import '../models/user.dart';

class DashboardService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> getAdminDashboard() async {
    try {
      final response = await _apiClient.get('/api/admin/dashboard');
      return response;
    } catch (e) {
      throw Exception('Erreur lors du chargement du dashboard: $e');
    }
  }

  Future<Map<String, dynamic>> getTravailleurDashboard() async {
    try {
      final response = await _apiClient.get('/api/travailleur/dashboard');
      return response;
    } catch (e) {
      throw Exception('Erreur lors du chargement du dashboard: $e');
    }
  }
}