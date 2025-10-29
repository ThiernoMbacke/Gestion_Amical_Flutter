import 'package:flutter/foundation.dart';
import '../models/mouvement_caisse.dart';
import '../services/mouvement_caisse_service.dart';

class MouvementCaisseProvider with ChangeNotifier {
  final MouvementCaisseService _service = MouvementCaisseService();
  
  List<MouvementCaisse> _mouvements = [];
  MouvementCaisse? _selectedMouvement;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<MouvementCaisse> get mouvements => _mouvements;
  MouvementCaisse? get selectedMouvement => _selectedMouvement;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMouvements({
    int? caisseId,
    String? type,
    DateTime? dateDebut,
    DateTime? dateFin,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _mouvements = await _service.getMouvements(
        caisseId: caisseId,
        type: type,
        dateDebut: dateDebut,
        dateFin: dateFin,
      );
      _stats = await _service.getStatsMouvements(caisseId: caisseId);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMouvement(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedMouvement = await _service.getMouvement(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createMouvement(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final mouvement = await _service.createMouvement(data);
      _mouvements.insert(0, mouvement);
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

  Future<bool> updateMouvement(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final mouvement = await _service.updateMouvement(id, data);
      final index = _mouvements.indexWhere((m) => m.id == id);
      if (index != -1) {
        _mouvements[index] = mouvement;
      }
      if (_selectedMouvement?.id == id) {
        _selectedMouvement = mouvement;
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

  Future<bool> deleteMouvement(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteMouvement(id);
      _mouvements.removeWhere((m) => m.id == id);
      if (_selectedMouvement?.id == id) {
        _selectedMouvement = null;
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

  void clearSelectedMouvement() {
    _selectedMouvement = null;
    notifyListeners();
  }
}