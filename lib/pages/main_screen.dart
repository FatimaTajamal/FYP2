// import 'package:flutter/material.dart';
// import 'home_screen.dart';
// import 'saved_recipes_screen.dart';
// import 'grocery_list_screen.dart';
// import 'profile_settings_screen.dart';
// import 'IngredientSearchScreen.dart';

// class MainScreen extends StatefulWidget {
//   const MainScreen({super.key});

//   @override
//   State<MainScreen> createState() => _MainScreenState();
// }

// class _MainScreenState extends State<MainScreen> {
//   int _currentIndex = 0;
//   final List<Map<String, dynamic>> savedRecipes = [];
//   late List<Widget> _screens;

//   @override
//   void initState() {
//     super.initState();
//     _buildScreens();
//   }

//   void _buildScreens() {
//     _screens = [
//       HomeScreen(savedRecipes: savedRecipes),
//       IngredientSearchScreen(savedRecipes: savedRecipes),
//       SavedRecipesScreen(
//         savedRecipes: savedRecipes,
//         onBack: () {
//           setState(() {
//             _currentIndex = 0;
//           });
//         },
//       ),
//       GroceryListScreen(),
//       ProfileSettingsScreen(),
//     ];
//   }

//   void _updateScreens() {
//     setState(() {
//       _buildScreens();
//       if (savedRecipes.isEmpty && _currentIndex == 1) {
//         _currentIndex = 0;
//       }
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _screens[_currentIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _currentIndex,
//         onTap: (index) {
//           setState(() {
//             _currentIndex = index;
//           });
//         },
//         items: const [
//           BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.kitchen),
//             label: 'Ingredients',
//           ),
//           BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.shopping_cart),
//             label: 'Grocery',
//           ),
//           BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
//         ],
//         selectedItemColor: Theme.of(context).primaryColor,
//         unselectedItemColor: Theme.of(context).unselectedWidgetColor,
//         backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
//         type: BottomNavigationBarType.fixed, // ⬅ important for 6+ items
//       ),
//     );
//   }
// }

// lib/screens/main_screen.dart
import 'dart:ui';

import 'package:cook_genie/pages/WeeklyMealPlan.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../pages/home_screen.dart';
import '../pages/saved_recipes_screen.dart';
import '../pages/grocery_list_screen.dart';
import '../pages/profile_settings_screen.dart';
import '../pages/IngredientSearchScreen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  int _currentIndex = 0;
  final List<Map<String, dynamic>> savedRecipes = [];

  late final AnimationController _sparkleController;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _buildScreens();
  }

  void _buildScreens() {
    _screens = [
      HomeScreen(savedRecipes: savedRecipes),
      IngredientSearchScreen(savedRecipes: savedRecipes),
      WeeklyMealPlanScreen(),
      // SavedRecipesScreen(
      //   savedRecipes: savedRecipes,
      //   onBack: () => setState(() => _currentIndex = 0),
      // ),
      GroceryListScreen(),
      ProfileSettingsScreen(),
    ];
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  // Custom glowing icons
  Widget _buildNavIcon(IconData icon, bool isSelected) {
    final color = isSelected ? const Color(0xFF9D4EDD) : Colors.grey.shade400;
    final size = isSelected ? 30.0 : 26.0;

    return AnimatedScale(
      scale: isSelected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      child: Icon(icon, size: size, color: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
    final accentColor = const Color(0xFF9D4EDD);
    final navBg =
        isDark ? Colors.black.withOpacity(0.7) : Colors.white.withOpacity(0.9);

    return Scaffold(
      extendBody: true, // Allows content behind bottom nav
      body: Stack(
        children: [
          // Full-screen background
          Container(color: bgColor),

          // Floating sparkles (same magic as HomeScreen)
          AnimatedBuilder(
            animation: _sparkleController,
            builder: (context, _) {
              return Stack(
                children: List.generate(12, (i) {
                  final t = (_sparkleController.value + i * 0.08) % 1;
                  final size = 14 + (i % 6) * 8;
                  final x = (i % 3) * Get.width / 3 + t * 100 - 50;
                  final y = Get.height - 200 + t * 300;

                  return Positioned(
                    left: x,
                    bottom: y,
                    child: Opacity(
                      opacity: 0.3 + t * 0.4,
                      child: Transform.rotate(
                        angle: t * 6.28,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accentColor.withOpacity(0.5),
                          size: size.toDouble(),
                        ),
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Main Content
          _screens[_currentIndex],
        ],
      ),

      // MAGICAL BOTTOM NAVIGATION BAR
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(34),
          gradient: LinearGradient(
            colors:
                isDark
                    ? [
                      Colors.white.withOpacity(0.1),
                      Colors.white.withOpacity(0.05),
                    ]
                    : [
                      Colors.white.withOpacity(0.95),
                      Colors.white.withOpacity(0.85),
                    ],
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.4),
              blurRadius: 40,
              spreadRadius: 8,
            ),
          ],
          border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
              backgroundColor: navBg,
              type: BottomNavigationBarType.fixed,
              selectedFontSize: 12,
              unselectedFontSize: 11,
              selectedItemColor: accentColor,
              unselectedItemColor: Colors.grey.shade500,
              showSelectedLabels: true,
              showUnselectedLabels: true,
              elevation: 0,
              items: [
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.home_rounded, _currentIndex == 0),
                  label: 'Home',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(
                    Icons.kitchen_rounded,
                    _currentIndex == 1,
                  ),
                  label: 'Ingredients',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.calendar_today, _currentIndex == 2),
                  label: 'Meal Plan',
                ),
                // BottomNavigationBarItem(
                //   icon: _buildNavIcon(
                //     Icons.bookmark_rounded,
                //     _currentIndex == 3,
                //   ),
                //   label: 'Saved',
                // ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(
                    Icons.shopping_basket_rounded,
                    _currentIndex == 3,
                  ),
                  label: 'Grocery',
                ),
                BottomNavigationBarItem(
                  icon: _buildNavIcon(Icons.person_rounded, _currentIndex == 4),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
