import 'package:flutter/foundation.dart';
import '../services/personne_service.dart';
import '../models/personne.dart';

class PersonneProvider with ChangeNotifier {
  final PersonneService _service = PersonneService();

  List<Personne> _personnes = [];
  Personne? _selectedPersonne;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Personne> get personnes => _personnes;
  Personne? get selectedPersonne => _selectedPersonne;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Charge la liste des personnes avec filtres
  Future<void> loadPersonnes({
    String? type,
    String? statut,
    String? search,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _personnes = await _service.getPersonnes(
        type: type,
        statut: statut,
        search: search,
      );
      await loadStats(); // Charge aussi les stats
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charge une personne spécifique
  Future<void> loadPersonne(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedPersonne = await _service.getPersonne(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crée une nouvelle personne
  Future<bool> createPersonne(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final personne = await _service.createPersonne(data);
      _personnes.insert(0, personne);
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

  /// Met à jour une personne
  Future<bool> updatePersonne(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final personne = await _service.updatePersonne(id, data);
      final index = _personnes.indexWhere((p) => p.id == id);
      if (index != -1) {
        _personnes[index] = personne;
      }
      _selectedPersonne = personne;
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

  /// Supprime une personne
  Future<bool> deletePersonne(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deletePersonne(id);
      _personnes.removeWhere((p) => p.id == id);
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
      _stats = await _service.getStatsPersonnes();
      notifyListeners();
    } catch (e) {
      // Ne pas bloquer si les stats échouent
      debugPrint('Erreur stats: $e');
    }
  }

  /// Efface les erreurs
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}