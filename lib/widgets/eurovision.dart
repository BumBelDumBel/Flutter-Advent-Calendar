import 'dart:ui';

import 'package:flutter/material.dart';

class Eurovision extends StatelessWidget {
  const Eurovision({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF751975),
            Color(0xFF0C0C33),
          ],
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: LayoutBuilder(builder: (context, constraints) {
            return Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: (constraints.maxWidth / 10).clamp(32, 512)),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      Image.asset(
                        'assets/esc.png',
                        color: Colors.black,
                      ),
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                        child: Image.asset(
                          'assets/esc.png',
                          color: Colors.white.withOpacity(0.3),
                        ),
                      ),
                      BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Image.asset(
                          'assets/esc.png',
                          isAntiAlias: true,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      //
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    '17 MAY',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      fontSize: (constraints.maxWidth / 17).clamp(32, 512),
                      shadows: const [
                        Shadow(blurRadius: 4, color: Colors.white),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}
