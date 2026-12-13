import 'package:flutter/material.dart';

import '../main.dart';
import '../services/authentication_service.dart';
import 'dashboard_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key, this.authenticationRepository});

  final AuthenticationRepository? authenticationRepository;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF8F7), Color(0xFFF4DDE2), Color(0xFFEAC8D0)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 54,
                right: 28,
                child: Icon(
                  Icons.auto_awesome,
                  color: rose.withValues(alpha: .4),
                  size: 28,
                ),
              ),
              Positioned(
                bottom: 116,
                left: 32,
                child: Icon(
                  Icons.auto_awesome,
                  color: rose.withValues(alpha: .3),
                  size: 20,
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 116,
                        height: 116,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: .8),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: rose.withValues(alpha: .16),
                              blurRadius: 30,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.spa_rounded,
                          color: rose,
                          size: 54,
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'GlowBeauty',
                        style: TextStyle(
                          color: ink,
                          fontSize: 38,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.8,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'A little luxury, just for you.',
                        style: TextStyle(
                          color: ink.withValues(alpha: .68),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 48),
                      SizedBox(
                        width: 220,
                        child: FilledButton(
                          onPressed: () {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute<void>(
                                builder: (_) => DashboardScreen(
                                  authenticationRepository:
                                      authenticationRepository,
                                ),
                              ),
                            );
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: rose,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 17),
                          ),
                          child: const Text('Explore GlowBeauty'),
                        ),
                      ),
                      const SizedBox(height: 28),
                      const Text(
                        'BEAUTY • CARE • CONFIDENCE',
                        style: TextStyle(
                          color: mutedInk,
                          fontSize: 10,
                          letterSpacing: 2.2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
