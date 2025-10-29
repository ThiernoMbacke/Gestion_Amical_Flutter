import '../core/network/api_client.dart';

class ApiService {
  final ApiClient _apiClient = ApiClient();

  // ========== TRAVAILLEURS ==========
  
  Future<List<dynamic>> getTravailleurs() async {
    try {
      final response = await _apiClient.get('/travailleurs');
      // Gérer le cas où la réponse est dans un objet 'data'
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getTravailleurs: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getTravailleur(int id) async {
    try {
      final response = await _apiClient.get('/travailleurs/$id');
      // Gérer le cas où la réponse est dans un objet 'data'
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getTravailleur: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createTravailleur(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/travailleurs', body: data);
      // Gérer le cas où la réponse est dans un objet 'data'
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createTravailleur: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateTravailleur(int id, Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/travailleurs/$id', body: data);
      // Gérer le cas où la réponse est dans un objet 'data'
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur updateTravailleur: $e');
      rethrow;
    }
  }

  Future<bool> deleteTravailleur(int id) async {
    try {
      final response = await _apiClient.delete('/travailleurs/$id');
      // Vérifier le succès de la suppression
      if (response is Map && response.containsKey('success')) {
        return response['success'] == true;
      }
      return true; // Si pas d'erreur lancée, considérer comme succès
    } catch (e) {
      print('Erreur deleteTravailleur: $e');
      return false;
    }
  }

  // ========== DASHBOARD ==========
  
  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final response = await _apiClient.get('/dashboard/stats');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getDashboardStats: $e');
      rethrow;
    }
  }

  // ========== BULLETINS ==========
  
  Future<List<dynamic>> getBulletins({int? travailleurId}) async {
    try {
      final endpoint = travailleurId != null 
          ? '/travailleurs/$travailleurId/bulletins' 
          : '/bulletins';
      
      final response = await _apiClient.get(endpoint);
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getBulletins: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getBulletin(int id) async {
    try {
      final response = await _apiClient.get('/bulletins/$id');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getBulletin: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createBulletin(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/bulletins', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createBulletin: $e');
      rethrow;
    }
  }

  // ========== COTISATIONS ==========
  
  Future<List<dynamic>> getCotisations({int? travailleurId}) async {
    try {
      final endpoint = travailleurId != null 
          ? '/travailleurs/$travailleurId/cotisations' 
          : '/cotisations';
      
      final response = await _apiClient.get(endpoint);
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getCotisations: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createCotisation(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/cotisations', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createCotisation: $e');
      rethrow;
    }
  }

  // ========== PRÊTS ==========
  
  Future<List<dynamic>> getPrets({int? travailleurId}) async {
    try {
      final endpoint = travailleurId != null 
          ? '/travailleurs/$travailleurId/prets' 
          : '/prets';
      
      final response = await _apiClient.get(endpoint);
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getPrets: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPret(int id) async {
    try {
      final response = await _apiClient.get('/prets/$id');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getPret: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createPret(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/prets', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createPret: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> validerPret(int id) async {
    try {
      final response = await _apiClient.post('/prets/$id/valider');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur validerPret: $e');
      rethrow;
    }
  }

  // ========== REMBOURSEMENTS ==========
  
  Future<List<dynamic>> getRemboursements() async {
    try {
      final response = await _apiClient.get('/remboursements');
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getRemboursements: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createRemboursement(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/remboursements', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createRemboursement: $e');
      rethrow;
    }
  }

  // ========== CAISSE ==========
  
  Future<Map<String, dynamic>> getCaisse() async {
    try {
      final response = await _apiClient.get('/caisse');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getCaisse: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCaisseSolde() async {
    try {
      final response = await _apiClient.get('/caisse/solde');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getCaisseSolde: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getCaisseStats() async {
    try {
      final response = await _apiClient.get('/caisse/stats');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getCaisseStats: $e');
      rethrow;
    }
  }

  // ========== MOUVEMENTS CAISSE ==========
  
  Future<List<dynamic>> getMouvementsCaisse() async {
    try {
      final response = await _apiClient.get('/mouvements-caisse');
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getMouvementsCaisse: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createMouvementCaisse(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/mouvements-caisse', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createMouvementCaisse: $e');
      rethrow;
    }
  }

  // ========== AIDES SOCIALES ==========
  
  Future<List<dynamic>> getAidesSociales() async {
    try {
      final response = await _apiClient.get('/aides-sociales');
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getAidesSociales: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> createAideSociale(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/aides-sociales', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur createAideSociale: $e');
      rethrow;
    }
  }

  // ========== MEMBRES ==========
  
  Future<List<dynamic>> getMembres() async {
    try {
      final response = await _apiClient.get('/membres');
      if (response is Map && response.containsKey('data')) {
        final data = response['data'];
        return data is List ? data : [];
      }
      return response is List ? response : [];
    } catch (e) {
      print('Erreur getMembres: $e');
      rethrow;
    }
  }

  // ========== PROFILE ==========
  
  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiClient.get('/profile');
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur getProfile: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/profile', body: data);
      if (response is Map && response.containsKey('data')) {
        return response['data'] as Map<String, dynamic>;
      }
      return response as Map<String, dynamic>;
    } catch (e) {
      print('Erreur updateProfile: $e');
      rethrow;
    }
  }

  Future<bool> updatePassword(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.put('/profile/password', body: data);
      if (response is Map && response.containsKey('success')) {
        return response['success'] == true;
      }
      return true;
    } catch (e) {
      print('Erreur updatePassword: $e');
      rethrow;
    }
  }
}