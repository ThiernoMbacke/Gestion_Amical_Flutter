import '../core/network/api_client.dart';
import '../models/travailleur.dart';

class TravailleurService {
  final ApiClient _apiClient = ApiClient();

  // ========== INTERFACE TRAVAILLEUR ==========
  
  /// Dashboard du travailleur connecté
  Future<Map<String, dynamic>> getDashboardData() async {
    try {
      final response = await _apiClient.get('/travailleur/dashboard');
      return response;
    } catch (e) {
      throw Exception('Erreur lors du chargement du dashboard: $e');
    }
  }

  /// Profil du travailleur connecté
  Future<Travailleur> getProfile() async {
    try {
      final response = await _apiClient.get('/travailleur/mon-compte');
      return Travailleur.fromJson(response['travailleur']);
    } catch (e) {
      throw Exception('Erreur lors du chargement du profil: $e');
    }
  }

  /// Mise à jour du profil du travailleur connecté
  Future<void> updateProfile(Map<String, dynamic> data) async {
    try {
      await _apiClient.put('/travailleur/mon-compte', body: data);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour: $e');
    }
  }

  // ========== INTERFACE ADMIN ==========
  
  /// Récupère tous les travailleurs avec filtres
  Future<List<Travailleur>> getAll({
    String? statut,
    String? departement,
    String? search,
  }) async {
    try {
      String endpoint = '/administrateur/travailleurs';
      List<String> params = [];
      
      if (statut != null && statut.isNotEmpty) {
        params.add('statut=$statut');
      }
      if (departement != null && departement.isNotEmpty) {
        params.add('departement=$departement');
      }
      if (search != null && search.isNotEmpty) {
        params.add('search=$search');
      }
      
      if (params.isNotEmpty) {
        endpoint += '?${params.join('&')}';
      }

      final response = await _apiClient.get(endpoint);
      final List<dynamic> travailleursJson = response['travailleurs'] ?? [];
      return travailleursJson.map((json) => Travailleur.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement: $e');
    }
  }

  /// Récupère un travailleur par son ID
  Future<Travailleur> getById(int id) async {
    try {
      final response = await _apiClient.get('/administrateur/travailleurs/$id');
      return Travailleur.fromJson(response['travailleur']);
    } catch (e) {
      throw Exception('Erreur lors du chargement: $e');
    }
  }

  /// Crée un nouveau travailleur
  Future<Travailleur> create(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post(
        '/administrateur/travailleurs',
        body: data,
      );
      return Travailleur.fromJson(response['travailleur']);
    } catch (e) {
      throw Exception('Erreur lors de la création: $e');
    }
  }

  /// Met à jour un travailleur
  Future<Travailleur> update(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put(
        '/administrateur/travailleurs/$id',
        body: data,
      );
      return Travailleur.fromJson(response['travailleur']);
    } catch (e) {
      throw Exception('Erreur lors de la modification: $e');
    }
  }

  /// Supprime un travailleur
  Future<void> delete(int id) async {
    try {
      await _apiClient.delete('/administrateur/travailleurs/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression: $e');
    }
  }

  /// Récupère les statistiques
  Future<Map<String, dynamic>> getStats() async {
    try {
      final response = await _apiClient.get('/administrateur/travailleurs/stats');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }
}