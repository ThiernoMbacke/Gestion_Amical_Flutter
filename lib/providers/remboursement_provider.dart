import 'package:flutter/foundation.dart';
import '../models/remboursement.dart';
import '../services/remboursement_service.dart';

class RemboursementProvider with ChangeNotifier {
  final RemboursementService _service = RemboursementService();
  
  List<Remboursement> _remboursements = [];
  Remboursement? _selectedRemboursement;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Remboursement> get remboursements => _remboursements;
  Remboursement? get selectedRemboursement => _selectedRemboursement;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadRemboursements({
    String? statut,
    DateTime? dateDebut,
    DateTime? dateFin,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _remboursements = await _service.getRemboursements(
        statut: statut,
        dateDebut: dateDebut,
        dateFin: dateFin,
      );
      _stats = await _service.getStatsRemboursements();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadRemboursement(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedRemboursement = await _service.getRemboursement(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createRemboursement(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remboursement = await _service.createRemboursement(data);
      _remboursements.insert(0, remboursement);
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

  Future<bool> updateRemboursement(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remboursement = await _service.updateRemboursement(id, data);
      final index = _remboursements.indexWhere((r) => r.id == id);
      if (index != -1) {
        _remboursements[index] = remboursement;
      }
      if (_selectedRemboursement?.id == id) {
        _selectedRemboursement = remboursement;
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

  Future<bool> validerRemboursement(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final remboursement = await _service.validerRemboursement(id);
      final index = _remboursements.indexWhere((r) => r.id == id);
      if (index != -1) {
        _remboursements[index] = remboursement;
      }
      if (_selectedRemboursement?.id == id) {
        _selectedRemboursement = remboursement;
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

  Future<bool> deleteRemboursement(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteRemboursement(id);
      _remboursements.removeWhere((r) => r.id == id);
      if (_selectedRemboursement?.id == id) {
        _selectedRemboursement = null;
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

  void clearSelectedRemboursement() {
    _selectedRemboursement = null;
    notifyListeners();
  }
}