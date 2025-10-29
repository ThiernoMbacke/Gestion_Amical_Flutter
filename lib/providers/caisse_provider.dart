import 'package:flutter/foundation.dart';
import '../models/caisse.dart';
import '../services/caisse_service.dart';

class CaisseProvider with ChangeNotifier {
  final CaisseService _service = CaisseService();
  
  List<Caisse> _caisses = [];
  Caisse? _selectedCaisse;
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Caisse> get caisses => _caisses;
  Caisse? get selectedCaisse => _selectedCaisse;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadCaisses({String? statut}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _caisses = await _service.getCaisses(statut: statut);
      _stats = await _service.getStatsCaisses();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCaisse(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedCaisse = await _service.getCaisse(id);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createCaisse(Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final caisse = await _service.createCaisse(data);
      _caisses.add(caisse);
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

  Future<bool> updateCaisse(int id, Map<String, dynamic> data) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final caisse = await _service.updateCaisse(id, data);
      final index = _caisses.indexWhere((c) => c.id == id);
      if (index != -1) {
        _caisses[index] = caisse;
      }
      if (_selectedCaisse?.id == id) {
        _selectedCaisse = caisse;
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

  Future<bool> deleteCaisse(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.deleteCaisse(id);
      _caisses.removeWhere((c) => c.id == id);
      if (_selectedCaisse?.id == id) {
        _selectedCaisse = null;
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

  void clearSelectedCaisse() {
    _selectedCaisse = null;
    notifyListeners();
  }
}