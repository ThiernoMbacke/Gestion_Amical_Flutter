import '../core/network/api_client.dart';
import '../models/remboursement.dart';

class RemboursementService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Remboursement>> getRemboursements({
    String? statut,
    DateTime? dateDebut,
    DateTime? dateFin,
  }) async {
    try {
      String endpoint = '/api/remboursements';
      List<String> params = [];
      
      if (statut != null) params.add('statut=$statut');
      if (dateDebut != null) params.add('date_debut=${dateDebut.toIso8601String().split('T')[0]}');
      if (dateFin != null) params.add('date_fin=${dateFin.toIso8601String().split('T')[0]}');
      
      if (params.isNotEmpty) {
        endpoint += '?${params.join('&')}';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> remboursementsJson = response['remboursements'] ?? response['data'] ?? [];
      return remboursementsJson.map((json) => Remboursement.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des remboursements: $e');
    }
  }

  Future<Remboursement> getRemboursement(int id) async {
    try {
      final response = await _apiClient.get('/api/remboursements/$id');
      return Remboursement.fromJson(response['remboursement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors du chargement du remboursement: $e');
    }
  }

  Future<Remboursement> createRemboursement(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/remboursements', body: data);
      return Remboursement.fromJson(response['remboursement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  Future<Remboursement> updateRemboursement(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/remboursements/$id', body: data);
      return Remboursement.fromJson(response['remboursement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> deleteRemboursement(int id) async {
    try {
      await _apiClient.delete('/api/remboursements/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<Remboursement> validerRemboursement(int id) async {
    try {
      final response = await _apiClient.post('/api/remboursements/$id/valider');
      return Remboursement.fromJson(response['remboursement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la validation: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsRemboursements() async {
    try {
      final response = await _apiClient.get('/api/remboursements/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }
}