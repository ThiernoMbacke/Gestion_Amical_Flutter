import 'package:flutter/foundation.dart';
import '../services/travailleur_service.dart';
import '../models/travailleur.dart';

class TravailleurProvider with ChangeNotifier {
  final TravailleurService _service = TravailleurService();

  // Pour l'interface ADMIN
  List<Travailleur> _travailleurs = [];
  Travailleur? _selectedTravailleur;
  Map<String, dynamic> _stats = {};
  
  // Pour l'interface TRAVAILLEUR (dashboard personnel)
  Travailleur? _travailleur;
  Map<String, dynamic>? _dashboardData;
  
  bool _isLoading = false;
  String? _errorMessage;

  // Getters ADMIN
  List<Travailleur> get travailleurs => _travailleurs;
  Travailleur? get selectedTravailleur => _selectedTravailleur;
  Map<String, dynamic> get stats => _stats;
  
  // Getters TRAVAILLEUR
  Travailleur? get travailleur => _travailleur;
  Map<String, dynamic>? get dashboardData => _dashboardData;
  
  // Getters communs
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ========== INTERFACE TRAVAILLEUR ==========
  
  /// Charge le dashboard du travailleur connecté
  Future<void> loadDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboardData = await _service.getDashboardData();
      if (_dashboardData?['travailleur'] != null) {
        _travailleur = Travailleur.fromJson(_dashboardData!['travailleur']);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charge le profil du travailleur connecté
  Future<void> loadProfile() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _travailleur = await _service.getProfile();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Met à jour le profil du travailleur connecté
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.updateProfile(data);
      await loadProfile(); // Recharge le profil
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ========== INTERFACE ADMIN ==========
  
  /// Charge la liste des travailleurs avec filtres
  Future<void> loadTravailleurs({
    String? statut,
    String? departement,
    String? search,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _travailleurs = await _service.getAll(
        statut: statut,
        departement: departement,
        search: search,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charge les détails d'un travailleur spécifique
  Future<void> loadTravailleur(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedTravailleur = await _service.getById(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crée un nouveau travailleur
  Future<bool> createTravailleur(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final travailleur = await _service.create(data);
      _travailleurs.insert(0, travailleur);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Modifie un travailleur existant
  Future<bool> updateTravailleur(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final travailleur = await _service.update(id, data);
      final index = _travailleurs.indexWhere((t) => t.id == id);
      if (index != -1) {
        _travailleurs[index] = travailleur;
      }
      _selectedTravailleur = travailleur;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Supprime un travailleur
  Future<bool> deleteTravailleur(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.delete(id);
      _travailleurs.removeWhere((t) => t.id == id);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Charge les statistiques
  Future<void> loadStats() async {
    try {
      _stats = await _service.getStats();
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  /// Efface les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}