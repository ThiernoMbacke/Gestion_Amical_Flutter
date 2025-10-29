import '../core/network/api_client.dart';
import '../models/cooperative_habitat.dart';

class CooperativeHabitatService {
  final ApiClient _apiClient = ApiClient();

  Future<List<CooperativeHabitat>> getAdhesions({String? statut}) async {
    try {
      String endpoint = '/api/cooperative-habitats';
      if (statut != null) {
        endpoint += '?statut=$statut';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> adhesionsJson = response['adhesions'] ?? response['data'] ?? [];
      return adhesionsJson.map((json) => CooperativeHabitat.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des adhésions: $e');
    }
  }

  Future<CooperativeHabitat> getAdhesion(int id) async {
    try {
      final response = await _apiClient.get('/api/cooperative-habitats/$id');
      return CooperativeHabitat.fromJson(response['adhesion'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors du chargement de l\'adhésion: $e');
    }
  }

  Future<CooperativeHabitat> createAdhesion(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/cooperative-habitats', body: data);
      return CooperativeHabitat.fromJson(response['adhesion'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  Future<CooperativeHabitat> updateAdhesion(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/cooperative-habitats/$id', body: data);
      return CooperativeHabitat.fromJson(response['adhesion'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> deleteAdhesion(int id) async {
    try {
      await _apiClient.delete('/api/cooperative-habitats/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsAdhesions() async {
    try {
      final response = await _apiClient.get('/api/cooperative-habitats/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }
}