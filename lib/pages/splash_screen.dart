// lib/pages/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:math' as math;

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();

    // Main entrance animation (3 seconds)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.6)),
    );

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.elasticOut));

    // Sparkle pulse animation
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat();

    _controller.forward();

    // Start app init after animation
    _initApp();
  }

  Future<void> _initApp() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    // Request microphone permission
    var micStatus = await Permission.microphone.request();

    if (!mounted) return;

    if (micStatus.isDenied || micStatus.isPermanentlyDenied) {
      Get.snackbar(
        "Microphone Access",
        "Allow microphone for voice commands in Settings → Permissions",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.black87,
        colorText: Colors.white,
        duration: const Duration(seconds: 4),
      );
    }

    // Navigate based on auth state
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Get.offAllNamed('/main');
    } else {
      Get.offAllNamed('/login');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _sparkleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          isDark ? const Color(0xFF0D0519) : const Color(0xFFF8F0FF),
      body: Stack(
        children: [
          // Floating sparkles background
          ...List.generate(8, (index) {
            final random = math.Random(index);
            final delay = random.nextDouble() * 2;
            return AnimatedBuilder(
              animation: _sparkleController,
              builder: (context, child) {
                final time = _sparkleController.value + delay;
                final opacity = (math.sin(time * math.pi * 2) + 1) / 2;
                final x = (index % 3) * 0.4 + 0.2 + math.sin(time * 3) * 0.1;
                final y = (index ~/ 3) * 0.5 + 0.2 + math.cos(time * 2) * 0.1;

                return Positioned(
                  left: MediaQuery.of(context).size.width * x,
                  top: MediaQuery.of(context).size.height * y,
                  child: Opacity(
                    opacity: opacity * 0.6,
                    child: const Icon(
                      Icons.auto_awesome,
                      color: Color(0xFF9D4EDD),
                      size: 30,
                    ),
                  ),
                );
              },
            );
          }),

          // Main content
          Center(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Opacity(
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Genie Lamp with pulsing glow
                        Container(
                          padding: const EdgeInsets.all(40),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF9D4EDD).withOpacity(
                                  0.7 + (_sparkleController.value * 0.3),
                                ),
                                blurRadius: 100,
                                spreadRadius: 30,
                              ),
                            ],
                          ),
                          child: SvgPicture.string(
                            '''
                            <svg width="160" height="160" viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
                              <path d="M12 2C10.5 2 9.5 3.5 9.5 5C9.5 6.5 10.5 8 12 8C13.5 8 14.5 6.5 14.5 5C14.5 3.5 13.5 2 12 2Z" fill="${isDark ? '#E0C3FC' : '#6B4EFF'}"/>
                              <path d="M15 8C15 8 16 10 16 12C16 15 13.5 17 12 18C10.5 17 8 15 8 12C8 10 9 8 9 8" stroke="${isDark ? '#E0C3FC' : '#6B4EFF'}" stroke-width="2.5" fill="none"/>
                              <path d="M9 18C9 18 7 20 7 22H17C17 20 15 18 15 18" fill="${isDark ? '#E0C3FC' : '#6B4EFF'}"/>
                              <circle cx="12" cy="14" r="2.5" fill="${isDark ? '#FFFFFF' : '#4A2E8A'}"/>
                              <path d="M10 13.5C10 13.5 11 15.5 12 15.5C13 15.5 14 13.5 14 13.5" stroke="${isDark ? '#FFFFFF' : '#4A2E8A'}" stroke-width="1.5"/>
                            </svg>
                            ''',
                            width: 160,
                            height: 160,
                          ),
                        ),

                        const SizedBox(height: 50),

                        Text(
                          "Cooking Genie",
                          style: TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color:
                                isDark ? Colors.white : const Color(0xFF2D1B4E),
                            letterSpacing: 2,
                            shadows: [
                              Shadow(
                                color: const Color(0xFF9D4EDD).withOpacity(0.8),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text(
                          "Your ingredients. Infinite magic.",
                          style: TextStyle(
                            fontSize: 18,
                            color:
                                isDark
                                    ? Colors.white70
                                    : Colors.purple.shade300,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Subtle loading at bottom
          const Positioned(
            bottom: 80,
            left: 0,
            right: 0,
            child: Center(
              child: CircularProgressIndicator(
                color: Color(0xFF9D4EDD),
                strokeWidth: 3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:permission_handler/permission_handler.dart';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   State<SplashScreen> createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();

//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 1.0,
//       end: 0.0,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

//     _scaleAnimation = Tween<double>(
//       begin: 1.0,
//       end: 0.8,
//     ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

//     _controller.forward();

//     _initApp();
//   }

//   Future<void> _initApp() async {
//     // Wait for animation
//     await Future.delayed(const Duration(seconds: 3));

//     // Request microphone permission
//     var micStatus = await Permission.microphone.request();

//     if (!mounted) return;

//     if (micStatus.isDenied || micStatus.isPermanentlyDenied) {
//       Get.snackbar(
//         "Permission Required",
//         "Microphone access is needed for voice commands.",
//         snackPosition: SnackPosition.BOTTOM,
//       );
//     }

//     // Now check login
//     final user = FirebaseAuth.instance.currentUser;
//     if (user != null) {
//       Get.offNamed('/main');
//     } else {
//       Get.offNamed('/login');
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           FadeTransition(
//             opacity: _fadeAnimation,
//             child: ScaleTransition(
//               scale: _scaleAnimation,
//               child: Image.asset('lib/images/genie.png', fit: BoxFit.cover),
//             ),
//           ),
//           const Center(child: CircularProgressIndicator(color: Colors.white)),
//         ],
//       ),
//     );
//   }
// }
