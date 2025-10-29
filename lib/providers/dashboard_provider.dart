import 'package:flutter/foundation.dart';
import '../services/dashboard_service.dart';
import '../models/dashboard_stats.dart';

class DashboardProvider with ChangeNotifier {
  final DashboardService _service = DashboardService();
  
  Map<String, dynamic> _dashboardData = {};
  bool _isLoading = false;
  String? _errorMessage;

  Map<String, dynamic> get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAdminDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboardData = await _service.getAdminDashboard();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadTravailleurDashboard() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _dashboardData = await _service.getTravailleurDashboard();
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