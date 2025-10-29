import 'package:flutter/foundation.dart';
import '../models/aide_sociale.dart';
import '../services/aide_sociale_service.dart';

class AideSocialeProvider with ChangeNotifier {
  final AideSocialeService _service = AideSocialeService();
  
  List<AideSociale> _aides = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AideSociale> get aides => _aides;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAides() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _aides = await _service.getMesAides();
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