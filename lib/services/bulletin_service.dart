import '../core/network/api_client.dart';
import '../models/bulletin.dart';

class BulletinService {
  final ApiClient _apiClient = ApiClient();

  Future<List<Bulletin>> getMesBulletins({String? annee}) async {
    try {
      String endpoint = '/travailleur/mes-bulletins';
      if (annee != null) {
        endpoint += '?annee=$annee';
      }
      
      final response = await _apiClient.get(endpoint);
      final List<dynamic> bulletinsJson = response['bulletins'];
      return bulletinsJson.map((json) => Bulletin.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Erreur lors du chargement des bulletins: $e');
    }
  }

  Future<List<String>> getAnnees() async {
    try {
      final response = await _apiClient.get('/travailleur/mes-bulletins');
      final List<dynamic> annees = response['annees'] ?? [];
      return annees.map((a) => a.toString()).toList();
    } catch (e) {
      throw Exception('Erreur: $e');
    }
  }

  Future<String> downloadBulletin(int bulletinId) async {
    try {
      final response = await _apiClient.get('/travailleur/bulletin/$bulletinId/telecharger');
      return response['download_url'];
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }
}