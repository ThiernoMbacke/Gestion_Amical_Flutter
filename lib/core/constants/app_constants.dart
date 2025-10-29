class AppConstants {
  // App Info
  static const String appName = 'Amicale FSP';
  static const String appVersion = '1.0.0';
  
  // API Configuration
  // ⚠️ Décommentez selon votre plateforme de test :
  
  // ✅ Option 1 : Windows Desktop / Chrome / Web
  static const String baseUrl = 'http://127.0.0.1:8000/api/flutter';
  
  // ✅ Option 2 : Émulateur Android
  // static const String baseUrl = 'http://10.0.2.2:8000/api/flutter';
  
  // ✅ Option 3 : iOS Simulator
  // static const String baseUrl = 'http://localhost:8000/api/flutter';
  
  // ✅ Option 4 : Appareil physique (même WiFi que le PC Laravel)
  // static const String baseUrl = 'http://192.168.1.7:8000/api/flutter';
  
  // ✅ Option 5 : Production
  // static const String baseUrl = 'https://votre-domaine.com/api/flutter';
  
  // Endpoints Auth
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  
  // Endpoints Dashboard
  static const String dashboardStatsEndpoint = '/dashboard/stats';
  
  // Endpoints Travailleurs
  static const String travailleursEndpoint = '/travailleurs';
  static const String travailleurDetailsEndpoint = '/travailleurs'; // + /{id}
  
  // Endpoints Bulletins
  static const String bulletinsEndpoint = '/bulletins';
  
  // Endpoints Cotisations
  static const String cotisationsEndpoint = '/cotisations';
  
  // Endpoints Prêts
  static const String pretsEndpoint = '/prets';
  static const String validerPretEndpoint = '/prets'; // + /{id}/valider
  
  // Endpoints Remboursements
  static const String remboursementsEndpoint = '/remboursements';
  
  // Endpoints Caisse
  static const String caisseEndpoint = '/caisse';
  static const String caisseStatsEndpoint = '/caisse/stats';
  static const String caisseSoldeEndpoint = '/caisse/solde';
  
  // Endpoints Mouvements Caisse
  static const String mouvementsCaisseEndpoint = '/mouvements-caisse';
  
  // Endpoints Aides Sociales
  static const String aidesSocialesEndpoint = '/aides-sociales';
  
  // Endpoints Coopérative Habitat
  static const String cooperativeHabitatEndpoint = '/cooperative-habitat';
  
  // Endpoints Personnes
  static const String personnesEndpoint = '/personnes';
  
  // Endpoints Membres
  static const String membresEndpoint = '/membres';
  
  // Endpoints Profile
  static const String profileEndpoint = '/profile';
  static const String updatePasswordEndpoint = '/profile/password';
  
  // Storage Keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Messages
  static const String noInternetMessage = 'Pas de connexion internet';
  static const String serverErrorMessage = 'Erreur serveur. Veuillez réessayer.';
  static const String sessionExpiredMessage = 'Session expirée. Veuillez vous reconnecter.';
}