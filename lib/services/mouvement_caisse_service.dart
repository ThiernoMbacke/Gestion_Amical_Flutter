import '../core/network/api_client.dart';
import '../models/mouvement_caisse.dart';

class MouvementCaisseService {
  final ApiClient _apiClient = ApiClient();

  Future<List<MouvementCaisse>> getMouvements({
    int? caisseId,
    String? type,
    DateTime? dateDebut,
    DateTime? dateFin,
  }) async {
    try {
      String endpoint = '/api/mouvement-caisses';
      List<String> params = [];
      
      if (caisseId != null) params.add('caisse_id=$caisseId');
      if (type != null) params.add('type=$type');
      if (dateDebut != null) params.add('date_debut=${dateDebut.toIso8601String().split('T')[0]}');
      if (dateFin != null) params.add('date_fin=${dateFin.toIso8601String().split('T')[0]}');
      
      if (params.isNotEmpty) {
        endpoint += '?${params.join('&')}';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> mouvementsJson = response['mouvements'] ?? response['data'] ?? [];
      return mouvementsJson.map((json) => MouvementCaisse.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des mouvements: $e');
    }
  }

  Future<MouvementCaisse> getMouvement(int id) async {
    try {
      final response = await _apiClient.get('/api/mouvement-caisses/$id');
      return MouvementCaisse.fromJson(response['mouvement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors du chargement du mouvement: $e');
    }
  }

  Future<MouvementCaisse> createMouvement(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/mouvement-caisses', body: data);
      return MouvementCaisse.fromJson(response['mouvement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  Future<MouvementCaisse> updateMouvement(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/api/mouvement-caisses/$id', body: data);
      return MouvementCaisse.fromJson(response['mouvement'] ?? response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  Future<void> deleteMouvement(int id) async {
    try {
      await _apiClient.delete('/api/mouvement-caisses/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsMouvements({int? caisseId}) async {
    try {
      String endpoint = '/api/mouvement-caisses/stats';
      if (caisseId != null) {
        endpoint += '?caisse_id=$caisseId';
      }
      final response = await _apiClient.get(endpoint);
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors du chargement des statistiques: $e');
    }
  }
}