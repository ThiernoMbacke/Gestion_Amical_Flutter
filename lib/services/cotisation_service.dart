import '../core/network/api_client.dart';
import '../models/cotisation.dart';

class CotisationService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Cotisation>> getMesCotisations() async {
    try {
      final response = await _apiClient.get('/travailleur/mes-cotisations');
      final List<dynamic> cotisationsJson = response['cotisations'] ?? [];
      return cotisationsJson.map((json) => Cotisation.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des cotisations: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsCotisations() async {
    try {
      final response = await _apiClient.get('/travailleur/mes-cotisations');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}