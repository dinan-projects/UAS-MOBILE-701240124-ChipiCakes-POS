import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/chipi_components.dart';

class SplashScreen extends StatefulWidget {
  final Widget nextAuthenticatedScreen;
  final Widget nextLoginScreen;

  const SplashScreen({
    super.key,
    required this.nextAuthenticatedScreen,
    required this.nextLoginScreen,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _splashTimer;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isDisposed) return;
      _initRoute();
    });
  }

  Future<void> _initRoute() async {
    final auth = context.read<AuthProvider>();
    await auth.checkSession();

    if (!mounted || _isDisposed) return;

    _splashTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || _isDisposed) return;

      final destination = auth.isLoggedIn
          ? widget.nextAuthenticatedScreen
          : widget.nextLoginScreen;

      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              ChipiColors.cream,
              ChipiColors.pinkSoft,
              ChipiColors.butterYellow,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: const SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ChipiLogoBadge(size: 88),
              SizedBox(height: 18),
              Text(
                'ChipiCakes-POS',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: ChipiColors.chocoText,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Kasir Digital Manis untuk Toko Kue UMKM',
                style: TextStyle(
                  fontSize: 13.5,
                  color: ChipiColors.mutedText,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 28),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  color: ChipiColors.pinkPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
