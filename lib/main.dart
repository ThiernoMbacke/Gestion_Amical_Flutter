import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/travailleur_provider.dart';
import 'providers/bulletin_provider.dart';
import 'providers/pret_provider.dart';
import 'providers/aide_sociale_provider.dart';
//import 'providers/personne_provider.dart'; // 👈 Assurez-vous que cet import existe
import 'screens/auth/login_screen.dart';
import 'screens/auth/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TravailleurProvider()),
        ChangeNotifierProvider(create: (_) => BulletinProvider()),
       // ChangeNotifierProvider(create: (_) => PersonneProvider()), // 👈 Maintenant corrigé
        ChangeNotifierProvider(create: (_) => PretProvider()),
        ChangeNotifierProvider(create: (_) => AideSocialeProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
        routes: {
          '/login': (context) => const LoginScreen(),
        },
      ),
    );
  }
}