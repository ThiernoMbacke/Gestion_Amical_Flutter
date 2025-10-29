import '../core/network/api_client.dart';
import '../models/aide_sociale.dart';

class AideSocialeService {
  final ApiClient _apiClient = ApiClient();

  Future<List<AideSociale>> getMesAides() async {
    try {
      final response = await _apiClient.get('/api/aides-sociales/mes-aides');
      final List<dynamic> aidesJson = response['aides'] ?? [];
      return aidesJson.map((json) => AideSociale.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des aides: $e');
    }
  }

  Future<void> demanderAide(Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/api/aides-sociales', body: data);
    } catch (e) {
      throw Exception('Erreur lors de la demande: $e');
    }
  }
}