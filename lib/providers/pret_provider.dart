import 'package:flutter/foundation.dart';
import '../models/pret.dart';
import '../services/pret_service.dart';

class PretProvider with ChangeNotifier {
  final PretService _service = PretService();
  
  List<Pret> _prets = [];
  Map<String, dynamic> _stats = {};
  bool _isLoading = false;
  String? _errorMessage;

  List<Pret> get prets => _prets;
  Map<String, dynamic> get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadPrets() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _prets = await _service.getMesPrets();
      _stats = await _service.getStatsPrets();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}