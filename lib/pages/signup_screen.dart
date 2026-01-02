// lib/pages/signup_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/firebase_auth_service.dart';
import '../widgets/form_container_widget.dart';
import '../global/toast.dart';
import 'login_screen.dart';
//import 'main_screen.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with TickerProviderStateMixin {
  final FirebaseAuthService _auth = FirebaseAuthService();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSigningUp = false;

  late final AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0D0519) : const Color(0xFFF8F0FF);
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);
    final accentColor = const Color(0xFF9D4EDD);

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Same floating sparkles as Login & Splash
          AnimatedBuilder(
            animation: _sparkleController,
            builder: (context, _) {
              return Stack(
                children: List.generate(12, (i) {
                  final t = (_sparkleController.value + i * 0.08) % 1;
                  final size = 15 + (i % 4) * 10;
                  final opacity = 0.3 + t * 0.5;
                  final x = (i % 3) * Get.width / 3 + t * 100 - 50;
                  final y = t * Get.height;

                  return Positioned(
                    left: x,
                    top: y,
                    child: Opacity(
                      opacity: opacity,
                      child: Transform.rotate(
                        angle: t * 6.28,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accentColor.withOpacity(0.8),
                          size: size.toDouble(),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color:
                          isDark
                              ? Colors.black.withOpacity(0.35)
                              : Colors.white.withOpacity(0.97),
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: accentColor.withOpacity(0.5),
                        width: 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.6),
                          blurRadius: 100,
                          spreadRadius: 20,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Magical Title
                        ShaderMask(
                          shaderCallback:
                              (bounds) => LinearGradient(
                                colors: [
                                  accentColor,
                                  Colors.white,
                                  accentColor,
                                ],
                                stops: const [0.0, 0.5, 1.0],
                              ).createShader(bounds),
                          child: Text(
                            "Join the Magic",
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 46,
                              fontWeight: FontWeight.bold,
                              color: const Color.fromARGB(
                                255,
                                204,
                                150,
                                204,
                              ), // gradienttttttt
                              height: 1.1,
                              letterSpacing: 1.5,
                              shadows: [
                                Shadow(
                                  color: accentColor.withOpacity(0.9),
                                  blurRadius: 40,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Create your Cook Genie account",
                          style: TextStyle(
                            fontSize: 17,
                            color: textColor.withOpacity(0.75),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 20),

                        // First Name
                        FormContainerWidget(
                          controller: _firstNameController,
                          hintText: "First Name",
                          isPasswordField: false,
                        ),
                        const SizedBox(height: 16),

                        // Last Name
                        FormContainerWidget(
                          controller: _lastNameController,
                          hintText: "Last Name",
                          isPasswordField: false,
                        ),
                        const SizedBox(height: 16),

                        // Email
                        FormContainerWidget(
                          controller: _emailController,
                          hintText: "Email",
                          isPasswordField: false,
                          inputType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),

                        // Password
                        FormContainerWidget(
                          controller: _passwordController,
                          hintText: "Password",
                          isPasswordField: true,
                        ),
                        const SizedBox(height: 16),

                        // Confirm Password
                        FormContainerWidget(
                          controller: _confirmPasswordController,
                          hintText: "Confirm Password",
                          isPasswordField: true,
                          onFieldSubmitted: (_) => _signUp(),
                        ),
                        const SizedBox(height: 20),

                        // Pulsing Sign Up Button
                        TweenAnimationBuilder<double>(
                          tween: Tween(
                            begin: 1.0,
                            end: _isSigningUp ? 1.0 : 1.06,
                          ),
                          duration: const Duration(milliseconds: 1600),
                          curve: Curves.easeInOut,
                          builder:
                              (_, scale, __) => Transform.scale(
                                scale: scale,
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 45,
                                  child: ElevatedButton(
                                    onPressed: _isSigningUp ? null : _signUp,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: accentColor,
                                      foregroundColor: Colors.white,
                                      elevation: 20,
                                      shadowColor: accentColor.withOpacity(0.9),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    child:
                                        _isSigningUp
                                            ? const SizedBox(
                                              width: 25,
                                              height: 25,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 3,
                                              ),
                                            )
                                            : const Text(
                                              "Create Account",
                                              style: TextStyle(
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                                letterSpacing: 1,
                                              ),
                                            ),
                                  ),
                                ),
                              ),
                        ),
                        const SizedBox(height: 20),

                        // Already have account?
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already have an account? ",
                              style: TextStyle(
                                color: textColor.withOpacity(0.7),
                              ),
                            ),
                            GestureDetector(
                              onTap:
                                  () => Get.offAll(() => const LoginScreen()),
                              child: Text(
                                "Log in",
                                style: TextStyle(
                                  color: accentColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _signUp() async {
    setState(() => _isSigningUp = true);

    String firstName = _firstNameController.text.trim();
    String lastName = _lastNameController.text.trim();
    String email = _emailController.text.trim();
    String password = _passwordController.text.trim();
    String confirmPassword = _confirmPasswordController.text.trim();

    if (firstName.isEmpty ||
        lastName.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showToast(message: "All fields are required");
      setState(() => _isSigningUp = false);
      return;
    }

    if (password != confirmPassword) {
      showToast(message: "Passwords do not match");
      setState(() => _isSigningUp = false);
      return;
    }

    try {
      User? user = await _auth.signUpWithEmailAndPassword(email, password);
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        await currentUser.sendEmailVerification();
        showToast(message: "Account created! Check your email to verify.");
        Get.offAll(() => const LoginScreen());
      } else {
        showToast(message: "Signup failed. Try again.");
      }
    } on FirebaseAuthException catch (e) {
      showToast(message: e.message ?? "Signup failed.");
    } catch (e) {
      showToast(message: "An unexpected error occurred.");
    } finally {
      if (mounted) setState(() => _isSigningUp = false);
    }
  }
}
