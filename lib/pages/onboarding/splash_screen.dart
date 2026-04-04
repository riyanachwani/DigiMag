import 'dart:async';

import 'package:flutter/material.dart';

import 'package:digimag/utils/routes/routes.dart';
import 'package:digimag/utils/services/auth_service.dart';
import 'package:digimag/widgets/masthead.dart';
import 'package:digimag/widgets/themes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    // Show the masthead briefly while checking the saved session in parallel.
    final results = await Future.wait([
      AuthService.hasSession(),
      Future.delayed(const Duration(milliseconds: 1200)),
    ]);
    final isLoggedIn = results.first as bool;

    if (mounted) {
      Navigator.pushReplacementNamed(
        context,
        isLoggedIn ? MyRoutes.dashboardRoute : MyRoutes.landingRoute,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = NewsPalette.of(context);
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, value, child) => Opacity(
            opacity: value,
            child: Transform.translate(
                offset: Offset(0, 12 * (1 - value)), child: child),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Masthead(size: 56),
              const SizedBox(height: 12),
              Container(width: 64, height: 3, color: palette.accent),
              const SizedBox(height: 12),
              Text(
                'Stories worth your time',
                style: TextStyle(
                  fontFamily: AppFonts.serif,
                  fontStyle: FontStyle.italic,
                  fontSize: 16,
                  color: palette.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
