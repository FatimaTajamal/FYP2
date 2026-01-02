// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../global/toast.dart';

// class ForgotPasswordScreen extends StatefulWidget {
//   const ForgotPasswordScreen({super.key});

//   @override
//   State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
// }

// class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
//   final _emailController = TextEditingController();
//   final _formKey = GlobalKey<FormState>();
//   bool _isLoading = false;

//   Future<void> _resetPassword() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);
//     try {
//       await FirebaseAuth.instance.sendPasswordResetEmail(
//         email: _emailController.text.trim(),
//       );
//       if (!mounted) return;
//       showToast(
//         message:
//             "Password reset email sent to ${_emailController.text.trim()}",
//       );
//       Navigator.pop(context); // go back to login after success
//     } on FirebaseAuthException catch (e) {
//       print('Password Reset Error: ${e.code} - ${e.message}');
//       showToast(message: _getFriendlyErrorMessage(e));
//     } catch (e) {
//       print('Unexpected Error: $e');
//       showToast(message: "An unexpected error occurred. Please try again.");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   String _getFriendlyErrorMessage(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'user-not-found':
//         return 'No account found with this email.';
//       case 'invalid-email':
//         return 'Please enter a valid email address.';
//       case 'user-disabled':
//         return 'This account has been disabled.';
//       case 'too-many-requests':
//         return 'Too many attempts. Please try again later.';
//       default:
//         return e.message ?? 'An error occurred. Please try again.';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: Center(
//         child: Container(
//           width: 400,
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [
//                 const Color(0xFFFF8C42).withOpacity(0.9),
//                 const Color(0xFF4CAF50).withOpacity(0.9),
//               ],
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//             ),
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.grey.withOpacity(0.5),
//                 spreadRadius: 5,
//                 blurRadius: 7,
//                 offset: const Offset(0, 3),
//               ),
//             ],
//           ),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Text(
//                   "Forgot Password",
//                   style: GoogleFonts.lobster(
//                     color: Colors.white,
//                     fontSize: 36,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const SizedBox(height: 30),
//                 TextFormField(
//                   controller: _emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   style: const TextStyle(color: Colors.white),
//                   decoration: InputDecoration(
//                     hintText: "Enter your email",
//                     hintStyle: const TextStyle(color: Colors.white70),
//                     prefixIcon: const Icon(Icons.email, color: Colors.white),
//                     filled: true,
//                     fillColor: Colors.black26,
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.trim().isEmpty) {
//                       return 'Please enter your email';
//                     }
//                     if (!RegExp(
//                       r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
//                     ).hasMatch(value)) {
//                       return 'Please enter a valid email address';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 30),
//                 _isLoading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : SizedBox(
//                         width: double.infinity,
//                         height: 45,
//                         child: ElevatedButton(
//                           onPressed: _resetPassword,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.blue,
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                           child: const Text(
//                             "Send Reset Link",
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                 const SizedBox(height: 20),
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text(
//                     "Back to Login",
//                     style: TextStyle(color: Colors.white),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     super.dispose();
//   }
// }

// lib/pages/forgot_password.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../global/toast.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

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
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _resetPassword() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );
      if (!mounted) return;

      showToast(
        message:
            "Check your inbox! A reset link has been sent to ${_emailController.text.trim()} ✨",
      );
      Get.back(); // smooth return to login
    } on FirebaseAuthException catch (e) {
      showToast(message: _getFriendlyErrorMessage(e));
    } catch (e) {
      showToast(message: "Something went wrong. Please try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getFriendlyErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'too-many-requests':
        return 'Too many attempts. Try again in a few minutes.';
      default:
        return 'Could not send reset link. Try again.';
    }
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
          // Same floating sparkles as Login & Sign Up
          AnimatedBuilder(
            animation: _sparkleController,
            builder: (context, _) {
              return Stack(
                children: List.generate(10, (i) {
                  final t = (_sparkleController.value + i * 0.1) % 1;
                  final size = 18 + (i % 3) * 12;
                  final x = (i % 4) * Get.width / 4 + t * 80 - 40;
                  final y = t * Get.height * 1.2 - 100;

                  return Positioned(
                    left: x,
                    top: y,
                    child: Opacity(
                      opacity: 0.4 + t * 0.4,
                      child: Transform.rotate(
                        angle: t * 6.28,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accentColor.withOpacity(0.7),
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
                  horizontal: 24,
                  vertical: 40,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.all(36),
                    decoration: BoxDecoration(
                      color:
                          isDark
                              ? Colors.black.withOpacity(0.38)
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
                          spreadRadius: 25,
                        ),
                      ],
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Magical comforting title
                          ShaderMask(
                            shaderCallback:
                                (bounds) => LinearGradient(
                                  colors: [
                                    accentColor,
                                    Colors.white.withOpacity(0.9),
                                    accentColor,
                                  ],
                                  stops: const [0.0, 0.5, 1.0],
                                ).createShader(bounds),
                            child: Text(
                              "Don't Worry",
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 204, 150, 204),
                                height: 1.1,
                                letterSpacing: 1,
                                shadows: [
                                  Shadow(
                                    color: accentColor.withOpacity(0.9),
                                    blurRadius: 40,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            "We’ll help you get back into your kitchen",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 17,
                              color: textColor.withOpacity(0.8),
                              height: 1.4,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 40),

                          // Email field (using your FormContainerWidget style)
                          TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: TextStyle(color: textColor),
                            decoration: InputDecoration(
                              hintText: "Your email address",
                              hintStyle: TextStyle(
                                color: textColor.withOpacity(0.5),
                              ),
                              filled: true,
                              fillColor:
                                  isDark
                                      ? Colors.white.withOpacity(0.08)
                                      : Colors.white,
                              prefixIcon: Icon(
                                Icons.email_outlined,
                                color: textColor.withOpacity(0.7),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(20),
                                borderSide: BorderSide(
                                  color: accentColor,
                                  width: 2.5,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 22,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty)
                                return "Please enter your email";
                              if (!v.contains('@'))
                                return "Enter a valid email";
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Send Reset Button with pulse
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 1.0,
                              end: _isLoading ? 1.0 : 1.05,
                            ),
                            duration: const Duration(milliseconds: 1400),
                            builder:
                                (_, scale, __) => Transform.scale(
                                  scale: scale,
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 50,
                                    child: ElevatedButton(
                                      onPressed:
                                          _isLoading ? null : _resetPassword,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: accentColor,
                                        foregroundColor: Colors.white,
                                        elevation: 20,
                                        shadowColor: accentColor.withOpacity(
                                          0.9,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                      ),
                                      child:
                                          _isLoading
                                              ? const SizedBox(
                                                width: 28,
                                                height: 28,
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 3,
                                                    ),
                                              )
                                              : const Text(
                                                "Send Reset Link",
                                                style: TextStyle(
                                                  fontSize: 19,
                                                  fontWeight: FontWeight.bold,
                                                  letterSpacing: 0.8,
                                                ),
                                              ),
                                    ),
                                  ),
                                ),
                          ),
                          const SizedBox(height: 30),

                          // Back to Login
                          TextButton(
                            onPressed: () => Get.back(),
                            child: Text(
                              "← Back to Login",
                              style: TextStyle(
                                color: textColor.withOpacity(0.8),
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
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
}
