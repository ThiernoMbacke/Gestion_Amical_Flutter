import '../core/network/api_client.dart';
import '../models/personne.dart';

class PersonneService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Personne>> getPersonnes({
    String? type,
    String? statut,
    String? search,
  }) async {
    try {
      String endpoint = '/api/personnes';
      List<String> params = [];
      
      if (type != null) params.add('type=$type');
      if (statut != null) params.add('statut=$statut');
      if (search != null) params.add('search=$search');
      
      if (params.isNotEmpty) {
        endpoint += '?${params.join('&')}';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> personnesJson = response['personnes'] ?? response['data'] ?? [];
      return personnesJson.map((json) => Personne.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des personnes: $e');
    }
  }

  Future<Personne> getPersonne(int id) async {
    try {
      final response = await _apiClient.get('/api/personnes/$id');
      return Personne.fromJson(response['personne'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors du chargement de la personne: $e');
    }
  }

  Future<Personne> createPersonne(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/personnes', body: data);
      return Personne.fromJson(response['personne'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  Future<Personne> updatePersonne(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/personnes/$id', body: data);
      return Personne.fromJson(response['personne'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> deletePersonne(int id) async {
    try {
      await _apiClient.delete('/api/personnes/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsPersonnes() async {
    try {
      final response = await _apiClient.get('/api/personnes/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }
}