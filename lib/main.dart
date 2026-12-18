import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/pos_provider.dart';
import 'providers/product_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChipiCakesApp());
}

class ChipiCakesApp extends StatelessWidget {
  const ChipiCakesApp({super.key});

  @override
  Widget build(BuildContext context) {
    const dashboard = DashboardScreen();
    const login = LoginScreen(homeScreen: dashboard);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(),
        ),
        ChangeNotifierProvider<PosProvider>(create: (_) => PosProvider()),
      ],
      child: MaterialApp(
        title: 'ChipiCakes-POS',
        debugShowCheckedModeBanner: false,
        theme: buildChipiTheme(),
        home: const SplashScreen(
          nextAuthenticatedScreen: dashboard,
          nextLoginScreen: login,
        ),
      ),
    );
  }
}
