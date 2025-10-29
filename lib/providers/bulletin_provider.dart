import 'package:flutter/foundation.dart';
import '../models/bulletin.dart';
import '../services/bulletin_service.dart';

class BulletinProvider with ChangeNotifier {
  final BulletinService _service = BulletinService();
  
  List<Bulletin> _bulletins = [];
  List<String> _annees = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Bulletin> get bulletins => _bulletins;
  List<String> get annees => _annees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadBulletins({String? annee}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _bulletins = await _service.getMesBulletins(annee: annee);
      _annees = await _service.getAnnees();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> downloadBulletin(int bulletinId) async {
    try {
      return await _service.downloadBulletin(bulletinId);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}