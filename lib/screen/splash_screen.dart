import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'onboarding_one.dart';
import 'homescreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _animation = Tween<double>(begin: -500, end: 0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.bounceOut),
    );

    _controller.forward();
    
    // Check connectivity after animation
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    // Wait for animation to complete
    await Future.delayed(const Duration(milliseconds: 2500));
    
    // Check connectivity fresh
    final List<ConnectivityResult> result = await Connectivity().checkConnectivity();
    final bool isOnline = result.contains(ConnectivityResult.mobile) || 
                          result.contains(ConnectivityResult.wifi);
    
    print('SplashScreen - isOnline: $isOnline'); // For debugging
    
    if (mounted) {
      if (isOnline) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingOne()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen(isOffline: true)),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _animation.value),
            child: child,
          );
        },
        child: Center(
          child: Image.asset(
            'assets/images/logofindr.png',
            width: 220,
          ),
        ),
      ),
    );
  }
}