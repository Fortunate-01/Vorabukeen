import 'dart:async';

import 'package:flutter/material.dart';
import 'package:vorabukeen/splash2.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 15), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Splash2()),
        );
      }
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                // Makes the content fill the screen so it centers vertically
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // LOGO
                      Image.asset(
                        'assets/images/logov.png',
                        width: 219,
                        height: 218,
                      ),

                      const SizedBox(height: 2),

                      // APP NAME
                      const Text(
                        'VORABUKEEN',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF10266B),
                          fontSize: 27,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // TAGLINE
                      const Text(
                        'Find . Book . Get it Done',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF667085),
                          fontSize: 16,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 16),

                      // BOTTOM MESSAGE PILL
                      FractionallySizedBox(
                        widthFactor: 0.67,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF8F1),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: const Text(
                            'Local talent. Everyday possibilities.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Color(0xFF276C3A),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFamily: 'Inter',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
