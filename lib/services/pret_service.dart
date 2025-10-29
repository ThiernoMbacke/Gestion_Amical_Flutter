import '../core/network/api_client.dart';
import '../models/pret.dart';

class PretService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Pret>> getMesPrets() async {
    try {
      final response = await _apiClient.get('/travailleur/mes-prets');
      final List<dynamic> pretsJson = response['prets'] ?? [];
      return pretsJson.map((json) => Pret.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des prêts: $e');
    }
  }

  Future<Map<String, dynamic>> getStatsPrets() async {
    try {
      final response = await _apiClient.get('/travailleur/mes-prets');
      return response['stats'] ?? {};
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<void> demanderPret(Map<String, dynamic> data) async {
    try {
      await _apiClient.post('/travailleur/mes-prets', body: data);
    } catch (e) {
      throw Exception('Erreur lors de la demande: $e');
    }
  }
}