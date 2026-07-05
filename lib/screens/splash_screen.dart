import 'dart:async';
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class SplashScreen extends StatefulWidget {
  final VoidCallback onFinished;

  const SplashScreen({super.key, required this.onFinished});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  static const _splashDuration = Duration(seconds: 4);

  // Drives the one-shot entrance (fade/scale-in) and the loading bar fill,
  // both timed to the splash's total on-screen duration.
  late final AnimationController _entranceController;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;
  late final Animation<double> _progress;

  // Drives the continuous, subtle ambient glow pulse behind the logo.
  late final AnimationController _glowController;
  late final Animation<double> _glowPulse;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      duration: _splashDuration,
      vsync: this,
    )..forward();
    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.5, curve: Curves.easeIn),
    );
    _scaleIn = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack),
      ),
    );
    _progress = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeInOut,
    );

    _glowController = AnimationController(
      duration: const Duration(milliseconds: 2200),
      vsync: this,
    )..repeat(reverse: true);
    _glowPulse = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    Timer(_splashDuration, () {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: AnimatedBuilder(
        animation: Listenable.merge([_entranceController, _glowController]),
        builder: (context, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              _buildAmbientGlow(),
              SafeArea(
                child: Column(
                  children: [
                    const Spacer(flex: 3),
                    FadeTransition(
                      opacity: _fadeIn,
                      child: ScaleTransition(
                        scale: _scaleIn,
                        child: _buildBrandCluster(),
                      ),
                    ),
                    const Spacer(flex: 4),
                    FadeTransition(opacity: _fadeIn, child: _buildFooter()),
                    const SizedBox(height: 48),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAmbientGlow() {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          radius: 1.1,
          colors: [
            AppColors.primary.withOpacity(0.5 * _glowPulse.value),
            Colors.black,
          ],
        ),
      ),
    );
  }

  Widget _buildBrandCluster() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 160,
          height: 160,
          padding: const EdgeInsets.all(34),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withOpacity(0.6 * _glowPulse.value),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.5 * _glowPulse.value),
                blurRadius: 40,
                spreadRadius: 6,
              ),
            ],
          ),
          child: Image.asset(
            "assets/images/logos/png/app-logo-1.png",
            errorBuilder:
                (context, error, stackTrace) => const Icon(
                  Icons.auto_awesome,
                  color: AppColors.secondary,
                  size: 70,
                ),
          ),
        ),
        const SizedBox(height: 28),
        const Text(
          "GHAR360",
          style: TextStyle(
            color: Colors.white,
            fontSize: 32,
            fontWeight: FontWeight.bold,
            letterSpacing: 8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "Exquisite Living, Defined.",
          style: TextStyle(
            color: Colors.white.withOpacity(0.75),
            fontSize: 14,
            fontStyle: FontStyle.italic,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          "ENTERING THE COLLECTION",
          style: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 4,
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: 200,
          child: Stack(
            children: [
              Container(height: 1, color: Colors.white10),
              FractionallySizedBox(
                widthFactor: _progress.value,
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.8),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
