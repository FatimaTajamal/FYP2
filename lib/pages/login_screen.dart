// // lib/pages/login_screen.dart
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:get/get.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:google_fonts/google_fonts.dart';

// import 'main_screen.dart';
// import 'signup_screen.dart';
// import '../services/firebase_auth_service.dart';
// import '../widgets/form_container_widget.dart';
// import '../global/toast.dart';
// import 'forgot_password.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final FirebaseAuthService _auth = FirebaseAuthService();
//   final _googleSignIn = GoogleSignIn(scopes: ['email']);
//   bool _isLoading = false;

//   Future<void> _signIn() async {
//     if (!_formKey.currentState!.validate()) return;
//     setState(() => _isLoading = true);
//     try {
//       User? user = await _auth.signInWithEmailAndPassword(
//         _emailController.text.trim(),
//         _passwordController.text.trim(),
//       );
//       if (!mounted || user == null) {
//         showToast(message: "Login failed. Please try again.");
//         return;
//       }
//       showToast(message: "Welcome back, Chef!");
//       Get.offAll(() => const MainScreen());
//     } catch (e) {
//       showToast(message: "Login failed. Please try again.");
//       print('Sign-In Error: $e');
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _signInWithGoogle() async {
//     setState(() => _isLoading = true);
//     try {
//       final googleUser = await _googleSignIn.signIn();
//       if (googleUser == null) {
//         setState(() => _isLoading = false);
//         return;
//       }
//       final googleAuth = await googleUser.authentication;
//       final credential = GoogleAuthProvider.credential(
//         accessToken: googleAuth.accessToken,
//         idToken: googleAuth.idToken,
//       );
//       final userCredential = await FirebaseAuth.instance.signInWithCredential(
//         credential,
//       );
//       if (!mounted || userCredential.user == null) {
//         showToast(message: "Google Sign-In failed.");
//         return;
//       }
//       showToast(message: "Welcome via Google!");
//       Get.offAll(() => const MainScreen());
//     } on FirebaseAuthException catch (e) {
//       showToast(message: _getFriendlyErrorMessage(e));
//     } catch (e) {
//       showToast(message: "Something went wrong. Try again.");
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   String _getFriendlyErrorMessage(FirebaseAuthException e) {
//     switch (e.code) {
//       case 'user-not-found':
//       case 'wrong-password':
//       case 'invalid-credential':
//         return 'Incorrect email or password.';
//       case 'invalid-email':
//         return 'Please enter a valid email.';
//       case 'too-many-requests':
//         return 'Too many attempts. Try again later.';
//       default:
//         return 'Login failed. Please try again.';
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final bgColor = isDark ? const Color(0xFF0D0519) : const Color(0xFFF8F0FF);
//     final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);
//     final accentColor = const Color(0xFF9D4EDD);

//     return Scaffold(
//       backgroundColor: bgColor,
//       body: SafeArea(
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 480),
//               child: Container(
//                 padding: const EdgeInsets.all(32),
//                 decoration: BoxDecoration(
//                   color:
//                       isDark
//                           ? Colors.black.withOpacity(0.3)
//                           : Colors.white.withOpacity(0.95),
//                   borderRadius: BorderRadius.circular(32),
//                   border: Border.all(
//                     color: accentColor.withOpacity(0.3),
//                     width: 2,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: accentColor.withOpacity(0.4),
//                       blurRadius: 60,
//                       spreadRadius: 10,
//                     ),
//                   ],
//                 ),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       // Title
//                       Text(
//                         "Cook Genie",
//                         style: GoogleFonts.playfairDisplay(
//                           fontSize: 48,
//                           fontWeight: FontWeight.bold,
//                           color: textColor,
//                           height: 1.1,
//                           letterSpacing: 1,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         "Your ingredients. Infinite magic.",
//                         style: TextStyle(
//                           fontSize: 17,
//                           color: textColor.withOpacity(0.7),
//                           fontStyle: FontStyle.italic,
//                         ),
//                       ),
//                       const SizedBox(height: 50),

//                       // Email Field
//                       FormContainerWidget(
//                         controller: _emailController,
//                         hintText: "Email",
//                         isPasswordField: false,
//                         inputType: TextInputType.emailAddress,
//                         onFieldSubmitted:
//                             (_) => FocusScope.of(context).nextFocus(),
//                         validator: (value) {
//                           if (value == null || value.trim().isEmpty)
//                             return 'Enter your email';
//                           if (!RegExp(
//                             r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
//                           ).hasMatch(value)) {
//                             return 'Enter a valid email';
//                           }
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 20),

//                       // Password Field
//                       FormContainerWidget(
//                         controller: _passwordController,
//                         hintText: "Password",
//                         isPasswordField: true,
//                         inputType: TextInputType.visiblePassword,
//                         onFieldSubmitted: (_) => _signIn(),
//                         validator: (value) {
//                           if (value == null || value.isEmpty)
//                             return 'Enter your password';
//                           if (value.length < 6) return 'Password too short';
//                           return null;
//                         },
//                       ),
//                       const SizedBox(height: 16),

//                       // Forgot Password
//                       Align(
//                         alignment: Alignment.centerRight,
//                         child: TextButton(
//                           onPressed:
//                               _isLoading
//                                   ? null
//                                   : () => Get.to(
//                                     () => const ForgotPasswordScreen(),
//                                   ),
//                           child: Text(
//                             "Forgot password?",
//                             style: TextStyle(
//                               color: accentColor,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),

//                       // Login Button
//                       SizedBox(
//                         width: double.infinity,
//                         height: 60,
//                         child: ElevatedButton(
//                           onPressed: _isLoading ? null : _signIn,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: accentColor,
//                             foregroundColor: Colors.white,
//                             elevation: 12,
//                             shadowColor: accentColor.withOpacity(0.6),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                           ),
//                           child:
//                               _isLoading
//                                   ? const SizedBox(
//                                     width: 28,
//                                     height: 28,
//                                     child: CircularProgressIndicator(
//                                       color: Colors.white,
//                                       strokeWidth: 3,
//                                     ),
//                                   )
//                                   : const Text(
//                                     "Enter the Kitchen",
//                                     style: TextStyle(
//                                       fontSize: 19,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                         ),
//                       ),
//                       const SizedBox(height: 20),

//                       // Google Sign-In
//                       OutlinedButton.icon(
//                         onPressed: _isLoading ? null : _signInWithGoogle,
//                         icon: const Icon(Icons.g_mobiledata, size: 28),
//                         label: const Text(
//                           "Continue with Google",
//                           style: TextStyle(
//                             fontSize: 17,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: textColor,
//                           side: BorderSide(
//                             color: accentColor.withOpacity(0.5),
//                             width: 2,
//                           ),
//                           minimumSize: const Size(double.infinity, 60),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(20),
//                           ),
//                           backgroundColor:
//                               isDark
//                                   ? Colors.white.withOpacity(0.05)
//                                   : Colors.transparent,
//                         ),
//                       ),
//                       const SizedBox(height: 20),

//                       // Sign Up Link
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Text(
//                             "Don't have an account? ",
//                             style: TextStyle(color: textColor.withOpacity(0.7)),
//                           ),
//                           GestureDetector(
//                             onTap: () => Get.to(() => const SignUpPage()),
//                             child: Text(
//                               "Sign up",
//                               style: TextStyle(
//                                 color: accentColor,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
// }

// lib/pages/login_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_fonts/google_fonts.dart';

import 'main_screen.dart';
import 'signup_screen.dart';
import '../services/firebase_auth_service.dart';
import '../widgets/form_container_widget.dart';
import '../global/toast.dart';
import 'forgot_password.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final FirebaseAuthService _auth = FirebaseAuthService();
  final _googleSignIn = GoogleSignIn(scopes: ['email']);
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
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      User? user = await _auth.signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      if (!mounted || user == null) {
        showToast(message: "Login failed. Please try again.");
        return;
      }
      showToast(message: "Welcome back, Chef!");
      Get.offAll(() => const MainScreen());
    } catch (e) {
      showToast(message: "Invalid email or password.");
      print('Sign-In Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _isLoading = true);
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        setState(() => _isLoading = false);
        return;
      }
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      if (!mounted || userCredential.user == null) {
        showToast(message: "Google Sign-In failed.");
        return;
      }
      showToast(message: "Welcome via Google!");
      Get.offAll(() => const MainScreen());
    } on FirebaseAuthException catch (e) {
      showToast(message: _getFriendlyErrorMessage(e));
    } catch (e) {
      showToast(message: "Something went wrong. Try again.");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _getFriendlyErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'invalid-email':
        return 'Please enter a valid email.';
      case 'too-many-requests':
        return 'Too many attempts. Try again later.';
      default:
        return 'Login failed. Please try again.';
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
          // Floating magical sparkles (same as splash)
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Magical shimmering title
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
                              "Cook Genie",
                              style: GoogleFonts.playfairDisplay(
                                fontSize: 50,
                                fontWeight: FontWeight.bold,
                                color: const Color.fromARGB(255, 204, 150, 204),
                                height: 1.1,
                                letterSpacing: 2,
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
                            "Your ingredients. Infinite magic.",
                            style: TextStyle(
                              fontSize: 17,
                              color: textColor.withOpacity(0.75),
                              fontStyle: FontStyle.italic,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 50),

                          // Email
                          FormContainerWidget(
                            controller: _emailController,
                            hintText: "Email",
                            isPasswordField: false,
                            inputType: TextInputType.emailAddress,
                            validator: (v) {
                              if (v == null || v.isEmpty)
                                return "Enter your email";
                              if (!v.contains('@'))
                                return "Enter a valid email";
                              return null;
                            },
                          ),
                          const SizedBox(height: 20),

                          // Password
                          FormContainerWidget(
                            controller: _passwordController,
                            hintText: "Password",
                            isPasswordField: true,
                            inputType: TextInputType.visiblePassword,
                            onFieldSubmitted: (_) => _signIn(),
                            validator: (v) {
                              if (v == null || v.isEmpty)
                                return "Enter your password";
                              if (v.length < 6) return "Password too short";
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Forgot Password
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  _isLoading
                                      ? null
                                      : () => Get.to(
                                        () => const ForgotPasswordScreen(),
                                      ),
                              child: Text(
                                "Forgot password?",
                                style: TextStyle(
                                  color: accentColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Pulsing Login Button
                          TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 1.0,
                              end: _isLoading ? 1.0 : 1.06,
                            ),
                            duration: const Duration(milliseconds: 1600),
                            curve: Curves.easeInOut,
                            builder:
                                (_, scale, __) => Transform.scale(
                                  scale: scale,
                                  child: SizedBox(
                                    width: double.infinity,
                                    height: 60,
                                    child: ElevatedButton(
                                      onPressed: _isLoading ? null : _signIn,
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
                                                width: 25,
                                                height: 25,
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 3,
                                                    ),
                                              )
                                              : const Text(
                                                "Enter the Kitchen",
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

                          // Google Sign-In
                          OutlinedButton.icon(
                            onPressed: _isLoading ? null : _signInWithGoogle,
                            icon: const Icon(Icons.g_mobiledata, size: 25),
                            label: const Text(
                              "Continue with Google",
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textColor,
                              side: BorderSide(
                                color: accentColor.withOpacity(0.6),
                                width: 2.5,
                              ),
                              minimumSize: const Size(double.infinity, 60),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Sign Up
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Don't have an account? ",
                                style: TextStyle(
                                  color: textColor.withOpacity(0.7),
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Get.to(() => const SignUpPage()),
                                child: Text(
                                  "Sign up",
                                  style: TextStyle(
                                    color: accentColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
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
