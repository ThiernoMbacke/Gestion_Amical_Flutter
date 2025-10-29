import '../core/network/api_client.dart';
import '../models/caisse.dart';

class CaisseService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Caisse>> getCaisses({String? statut}) async {
    try {
      String endpoint = '/api/caisses';
      if (statut != null) {
        endpoint += '?statut=$statut';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> caissesJson = response['caisses'] ?? response['data'] ?? [];
      return caissesJson.map((json) => Caisse.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des caisses: $e');
    }
  }

  Future<Caisse> getCaisse(int id) async {
    try {
      final response = await _apiClient.get('/api/caisses/$id');
      return Caisse.fromJson(response['caisse'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors du chargement de la caisse: $e');
    }
  }

  Future<Caisse> createCaisse(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/caisses', body: data);
      return Caisse.fromJson(response['caisse'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  Future<Caisse> updateCaisse(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/caisses/$id', body: data);
      return Caisse.fromJson(response['caisse'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> deleteCaisse(int id) async {
    try {
      await _apiClient.delete('/api/caisses/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsCaisses() async {
    try {
      final response = await _apiClient.get('/api/caisses/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }
}