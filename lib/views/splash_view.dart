import 'dart:async';
import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/food_theme.dart';
import '../main.dart'; // To navigate to RinzFoodsHome

class RinzFoodsSplash extends StatefulWidget {
  final AppState state;
  const RinzFoodsSplash({super.key, required this.state});

  @override
  State<RinzFoodsSplash> createState() => _RinzFoodsSplashState();
}

class _RinzFoodsSplashState extends State<RinzFoodsSplash>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.75, curve: Curves.easeOutBack),
      ),
    );

    _animationController.forward();

    // Navigate to Home after splash duration (e.g., 2.8 seconds)
    Timer(const Duration(milliseconds: 2800), _navigateToHome);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            RinzFoodsHome(state: widget.state),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: FoodTheme.darkBackground,
      body: Stack(
        children: [
          // Background ambient gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.2,
                  colors: [
                    FoodTheme.primaryColor.withValues(alpha: 0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                );
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo container with styling
                  Container(
                    width: 140,
                    height: 140,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: FoodTheme.primaryColor.withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 2,
                          offset: const Offset(0, 8),
                        ),
                      ],
                      border: Border.all(
                        color: FoodTheme.secondaryColor.withValues(alpha: 0.8),
                        width: 3.0,
                      ),
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/logo.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback icon if logo image fails to load
                          return Container(
                            color: FoodTheme.surfaceColor,
                            child: const Icon(
                              Icons.restaurant,
                              color: FoodTheme.primaryColor,
                              size: 60,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // App Title
                  const Text(
                    'RINZ FOODS',
                    style: TextStyle(
                      fontFamily: 'Outfit', // Or falls back to default
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                      color: FoodTheme.textPrimary,
                      shadows: [
                        Shadow(
                          color: Colors.black45,
                          offset: Offset(0, 2),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Tagline
                  Text(
                    'Sizzling Goodness Awaits',
                    style: TextStyle(
                      fontSize: 14,
                      letterSpacing: 1.0,
                      color: FoodTheme.textSecondary.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom loading indicator & copyright
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Column(
              children: [
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      FoodTheme.secondaryColor.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Developed by Mohomed Ziard | Voltrex Digital',
                  style: TextStyle(
                    fontSize: 10,
                    letterSpacing: 0.5,
                    color: FoodTheme.textSecondary.withValues(alpha: 0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '© ${DateTime.now().year} Rinz Foods. All rights reserved.',
                  style: TextStyle(
                    fontSize: 9,
                    letterSpacing: 0.5,
                    color: FoodTheme.textSecondary.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
