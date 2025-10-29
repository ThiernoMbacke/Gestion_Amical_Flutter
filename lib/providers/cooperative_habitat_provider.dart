import 'package:flutter/foundation.dart';
import '../models/cooperative_habitat.dart';
import '../services/cooperative_habitat_service.dart';

class CooperativeHabitatProvider with ChangeNotifier {
  final CooperativeHabitatService _service = CooperativeHabitatService();
  
  List<CooperativeHabitat> _adhesions = [];
  CooperativeHabitat? _selectedAdhesion;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<CooperativeHabitat> get adhesions => _adhesions;
  CooperativeHabitat? get selectedAdhesion => _selectedAdhesion;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAdhesions({String? statut}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _adhesions = await _service.getAdhesions(statut: statut);
      _stats = await _service.getStatsAdhesions();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAdhesion(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedAdhesion = await _service.getAdhesion(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createAdhesion(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final adhesion = await _service.createAdhesion(data);
      _adhesions.insert(0, adhesion);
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

  Future<bool> updateAdhesion(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final adhesion = await _service.updateAdhesion(id, data);
      final index = _adhesions.indexWhere((a) => a.id == id);
      if (index != -1) {
        _adhesions[index] = adhesion;
      }
      if (_selectedAdhesion?.id == id) {
        _selectedAdhesion = adhesion;
      }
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

  Future<bool> deleteAdhesion(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteAdhesion(id);
      _adhesions.removeWhere((a) => a.id == id);
      if (_selectedAdhesion?.id == id) {
        _selectedAdhesion = null;
      }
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

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void clearSelectedAdhesion() {
    _selectedAdhesion = null;
    notifyListeners();
  }
}