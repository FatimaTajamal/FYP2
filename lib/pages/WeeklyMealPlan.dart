// // lib/pages/weekly_meal_plan_screen.dart
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'RecipeSearch.dart'; // Your RecipeService

// class WeeklyMealPlanScreen extends StatefulWidget {
//   const WeeklyMealPlanScreen({super.key});

//   @override
//   State<WeeklyMealPlanScreen> createState() => _WeeklyMealPlanScreenState();
// }

// class _WeeklyMealPlanScreenState extends State<WeeklyMealPlanScreen>
//     with TickerProviderStateMixin {
//   late AnimationController _sparkleController;

//   String _goal = 'Muscle Gain';
//   String _diet = 'Balanced';
//   int _calories = 2800;
//   bool _lowSalt = false;
//   bool _isGenerating = false;
//   List<Map<String, dynamic>>? _generatedPlan;

//   final List<String> goals = [
//     'Muscle Gain',
//     'Weight Loss',
//     'Maintenance',
//     'Lean Bulk',
//     'Recomposition',
//   ];

//   final List<String> diets = [
//     'Balanced',
//     'High Protein',
//     'Low Carb',
//     'Keto',
//     'Vegetarian',
//     'Vegan',
//     'Pescatarian',
//     'Low Salt',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _sparkleController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 25),
//     )..repeat();
//     _loadSavedPreferences();
//   }

//   @override
//   void dispose() {
//     _sparkleController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadSavedPreferences() async {
//     final userId = FirebaseAuth.instance.currentUser?.uid;
//     if (userId == null) return;

//     try {
//       final doc =
//           await FirebaseFirestore.instance
//               .collection('users')
//               .doc(userId)
//               .get();
//       if (doc.exists && doc.data() != null) {
//         setState(() {
//           _goal = doc.data()!['mealPlanGoal'] ?? 'Muscle Gain';
//           _diet = doc.data()!['mealPlanDiet'] ?? 'Balanced';
//           _calories = doc.data()!['mealPlanCalories'] ?? 2800;
//           _lowSalt = doc.data()!['lowSalt'] == true;
//         });
//       }
//     } catch (e) {
//       debugPrint("Error loading meal plan preferences: $e");
//     }
//   }

//   Future<void> _savePreferences() async {
//     final userId = FirebaseAuth.instance.currentUser?.uid;
//     if (userId == null) return;

//     await FirebaseFirestore.instance.collection('users').doc(userId).set({
//       'mealPlanGoal': _goal,
//       'mealPlanDiet': _diet,
//       'mealPlanCalories': _calories,
//       'lowSalt': _lowSalt,
//       'lastMealPlanGenerated': FieldValue.serverTimestamp(),
//     }, SetOptions(merge: true));
//   }

//   Future<void> _generateWeeklyPlan() async {
//     if (_isGenerating) return;
//     setState(() {
//       _isGenerating = true;
//       _generatedPlan = null;
//     });

//     await _savePreferences();

//     final prompt = """
// You are a world-class nutritionist and chef. Create a delicious, realistic 7-day meal plan.

// Goal: $_goal
// Daily calories: $_calories kcal (±200)
// Dietary style: $_diet${_lowSalt ? ' + Very Low Salt' : ''}
// Include: Breakfast, Snack 1, Lunch, Snack 2, Dinner — every day.

// Return ONLY valid JSON array with exactly this structure:
// [
//   {
//     "day": "Monday",
//     "meals": {
//       "breakfast": "Fluffy Protein Pancakes with Mixed Berries",
//       "snack1": "Greek Yogurt with Honey & Walnuts",
//       "lunch": "Grilled Chicken Quinoa Power Bowl",
//       "snack2": "Apple Slices with Almond Butter",
//       "dinner": "Baked Salmon with Roasted Broccoli & Sweet Potato"
//     }
//   },
//   ...
// ]
// No markdown, no extra text, no explanations.
// """;

//     try {
//       final planText = await RecipeService.generateWeeklyMealPlan(prompt);
//       final List<dynamic> parsed = jsonDecode(planText);

//       // Save all recipes to Saved Recipes
//       for (var day in parsed) {
//         final meals = day['meals'] as Map<String, dynamic>;
//         for (var mealName in meals.values) {
//           final recipe = await RecipeService.getRecipe(mealName.toString());
//           if (recipe != null) {
//             await RecipeService.saveRecipeAndPersist(recipe);
//           }
//         }
//       }

//       setState(() => _generatedPlan = parsed.cast<Map<String, dynamic>>());

//       Get.snackbar(
//         "Success!",
//         "Your 7-day meal plan is ready!\nCheck 'Saved Recipes' tab",
//         backgroundColor: Colors.green,
//         colorText: Colors.white,
//         duration: const Duration(seconds: 5),
//         icon: const Icon(Icons.auto_awesome, color: Colors.white),
//       );
//     } catch (e) {
//       Get.snackbar(
//         "Failed",
//         "Could not generate plan. Check internet and try again.",
//         backgroundColor: Colors.red,
//         colorText: Colors.white,
//       );
//     } finally {
//       setState(() => _isGenerating = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final accent = const Color(0xFF9D4EDD);
//     final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);
//     final cardBg =
//         isDark
//             ? Colors.white.withOpacity(0.09)
//             : Colors.white.withOpacity(0.97);

//     return Scaffold(
//       extendBodyBehindAppBar: true,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         title: Text(
//           "Weekly Meal Plan",
//           style: GoogleFonts.playfairDisplay(
//             fontSize: 30,
//             fontWeight: FontWeight.bold,
//             color: textColor,
//           ),
//         ),
//         centerTitle: true,
//         leading: IconButton(
//           icon: const Icon(Icons.close_rounded),
//           color: textColor,
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Stack(
//         children: [
//           // Animated Sparkles
//           AnimatedBuilder(
//             animation: _sparkleController,
//             builder:
//                 (_, __) => Stack(
//                   children: List.generate(18, (i) {
//                     final t = (_sparkleController.value + i * 0.06) % 1;
//                     return Positioned(
//                       left: t * Get.width,
//                       top: 60 + t * Get.height * 0.85,
//                       child: Opacity(
//                         opacity: 0.3 + t * 0.4,
//                         child: Icon(
//                           Icons.auto_awesome,
//                           color: accent.withOpacity(0.6),
//                           size: 16 + t * 36,
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//           ),

//           // Main Scrollable Content
//           SafeArea(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
//               child: Column(
//                 children: [
//                   // Premium Settings Card
//                   Container(
//                     padding: const EdgeInsets.all(28),
//                     decoration: BoxDecoration(
//                       color: cardBg,
//                       borderRadius: BorderRadius.circular(34),
//                       border: Border.all(
//                         color: accent.withOpacity(0.3),
//                         width: 1.5,
//                       ),
//                       boxShadow: [
//                         BoxShadow(
//                           color: accent.withOpacity(0.25),
//                           blurRadius: 30,
//                           spreadRadius: 2,
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         _buildDropdown(
//                           "Goal",
//                           _goal,
//                           goals,
//                           (v) => setState(() => _goal = v!),
//                         ),
//                         const SizedBox(height: 22),
//                         _buildDropdown(
//                           "Diet Style",
//                           _diet,
//                           diets,
//                           (v) => setState(() => _diet = v!),
//                         ),
//                         const SizedBox(height: 22),
//                         _buildCalorieSlider(accent),
//                         const SizedBox(height: 22),
//                         SwitchListTile(
//                           title: Text(
//                             "Low Salt",
//                             style: GoogleFonts.poppins(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                               color: textColor,
//                             ),
//                           ),
//                           subtitle: Text(
//                             "Under 1500mg sodium/day",
//                             style: GoogleFonts.poppins(fontSize: 13),
//                           ),
//                           value: _lowSalt,
//                           activeColor: accent,
//                           onChanged: (v) => setState(() => _lowSalt = v),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const SizedBox(height: 50),

//                   // Generate Button
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton.icon(
//                       onPressed: _isGenerating ? null : _generateWeeklyPlan,
//                       icon:
//                           _isGenerating
//                               ? const SizedBox(
//                                 width: 28,
//                                 height: 28,
//                                 child: CircularProgressIndicator(
//                                   color: Colors.white,
//                                   strokeWidth: 3,
//                                 ),
//                               )
//                               : const Icon(Icons.auto_awesome, size: 34),
//                       label: Text(
//                         _isGenerating
//                             ? "Creating Your Perfect Week..."
//                             : "Generate My Weekly Plan",
//                         style: GoogleFonts.poppins(
//                           fontSize: 21,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: accent,
//                         foregroundColor: Colors.white,
//                         padding: const EdgeInsets.symmetric(vertical: 24),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(32),
//                         ),
//                         elevation: 20,
//                         shadowColor: accent.withOpacity(0.7),
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 40),

//                   // Generated Plan Preview
//                   if (_generatedPlan != null) ...[
//                     Text(
//                       "Your 7-Day Meal Plan",
//                       style: GoogleFonts.playfairDisplay(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: textColor,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       "Tap any day to expand • All recipes saved to your collection",
//                       style: GoogleFonts.poppins(
//                         fontSize: 14,
//                         color: textColor.withOpacity(0.7),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                     const SizedBox(height: 20),
//                     ..._generatedPlan!.map(
//                       (day) => Card(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         elevation: 4,
//                         color: cardBg,
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(20),
//                         ),
//                         child: ExpansionTile(
//                           leading: CircleAvatar(
//                             backgroundColor: accent,
//                             child: Text(
//                               day['day'].substring(0, 2),
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           title: Text(
//                             day['day'],
//                             style: GoogleFonts.playfairDisplay(
//                               fontSize: 19,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                           children:
//                               (day['meals'] as Map).entries.map<Widget>((e) {
//                                 final mealType = e.key
//                                     .replaceAll('1', ' 1')
//                                     .replaceAll('2', ' 2');
//                                 return ListTile(
//                                   leading: Icon(
//                                     {
//                                           'breakfast': Icons.free_breakfast,
//                                           'snack1': Icons.cookie,
//                                           'lunch': Icons.lunch_dining,
//                                           'snack2': Icons.cookie,
//                                           'dinner': Icons.dinner_dining,
//                                         }[e.key] ??
//                                         Icons.restaurant_menu,
//                                     color: accent,
//                                   ),
//                                   title: Text(
//                                     capitalize(mealType),
//                                     style: GoogleFonts.poppins(
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                   subtitle: Text(
//                                     e.value,
//                                     style: GoogleFonts.poppins(fontSize: 15),
//                                   ),
//                                 );
//                               }).toList(),
//                         ),
//                       ),
//                     ),
//                   ],

//                   const SizedBox(height: 60),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDropdown(
//     String label,
//     String value,
//     List<String> items,
//     Function(String?) onChanged,
//   ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: 17,
//             fontWeight: FontWeight.w600,
//             color: Theme.of(context).textTheme.bodyLarge?.color,
//           ),
//         ),
//         const SizedBox(height: 10),
//         DropdownButtonFormField<String>(
//           value: value,
//           items:
//               items
//                   .map(
//                     (e) => DropdownMenuItem(
//                       value: e,
//                       child: Text(e, style: GoogleFonts.poppins()),
//                     ),
//                   )
//                   .toList(),
//           onChanged: onChanged,
//           decoration: InputDecoration(
//             filled: true,
//             fillColor: const Color.fromARGB(
//               255,
//               114,
//               111,
//               111,
//             ).withOpacity(0.12),
//             contentPadding: const EdgeInsets.symmetric(
//               horizontal: 20,
//               vertical: 18,
//             ),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(20),
//               borderSide: BorderSide.none,
//             ),
//           ),
//           dropdownColor: Theme.of(
//             context,
//           ).scaffoldBackgroundColor.withOpacity(0.98),
//         ),
//       ],
//     );
//   }

//   Widget _buildCalorieSlider(Color accent) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               "Daily Calories",
//               style: GoogleFonts.poppins(
//                 fontSize: 17,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//             Text(
//               "$_calories kcal",
//               style: GoogleFonts.playfairDisplay(
//                 fontSize: 22,
//                 color: accent,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ],
//         ),
//         Slider(
//           value: _calories.toDouble(),
//           min: 1000,
//           max: 5000,
//           divisions: 70,
//           activeColor: accent,
//           thumbColor: accent,
//           onChanged: (v) => setState(() => _calories = v.round()),
//         ),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               "1000",
//               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
//             ),
//             Text(
//               "5000",
//               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   String capitalize(String s) => s
//       .split(' ')
//       .map((word) => word[0].toUpperCase() + word.substring(1))
//       .join(' ');
// }

// weekly_meal_plan_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'RecipeSearch.dart';

class WeeklyMealPlanScreen extends StatefulWidget {
  const WeeklyMealPlanScreen({super.key});

  @override
  State<WeeklyMealPlanScreen> createState() => _WeeklyMealPlanScreenState();
}

class _WeeklyMealPlanScreenState extends State<WeeklyMealPlanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _sparkleController;

  String _goal = 'Muscle Gain';
  String _diet = 'Balanced';
  int _calories = 2800;
  bool _lowSalt = false;

  bool _isGenerating = false;
  List<Map<String, dynamic>>? _generatedPlan;

  /// Options
  final List<String> goals = const [
    'Muscle Gain',
    'Weight Loss',
    'Maintenance',
    'Lean Bulk',
    'Recomposition',
  ];

  final List<String> diets = const [
    'Balanced',
    'High Protein',
    'Low Carb',
    'Keto',
    'Vegetarian',
    'Vegan',
    'Pescatarian',
    'Low Salt',
  ];

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();

    _loadPreferences();
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------
  //  FIREBASE – LOAD & SAVE PREFERENCES
  // ------------------------------------------------------

  Future<void> _loadPreferences() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      final doc =
          await FirebaseFirestore.instance.collection('users').doc(uid).get();

      if (!doc.exists) return;
      final data = doc.data()!;

      setState(() {
        _goal = data['mealPlanGoal'] ?? _goal;
        _diet = data['mealPlanDiet'] ?? _diet;
        _calories = data['mealPlanCalories'] ?? _calories;
        _lowSalt = data['lowSalt'] ?? false;
      });
    } catch (e) {
      debugPrint("Error loading preferences: $e");
    }
  }

  Future<void> _savePreferences() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'mealPlanGoal': _goal,
      'mealPlanDiet': _diet,
      'mealPlanCalories': _calories,
      'lowSalt': _lowSalt,
      'lastMealPlanGenerated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // ------------------------------------------------------
  //  GENERATE WEEKLY MEAL PLAN (AI)
  // ------------------------------------------------------

  Future<void> _generateWeeklyPlan() async {
    if (_isGenerating) return;

    setState(() {
      _isGenerating = true;
      _generatedPlan = null;
    });

    await _savePreferences();

    final prompt = """
You are a world-class nutritionist. Create a realistic, delicious, 7-day meal plan.

Goal: $_goal
Calories: $_calories ±200
Diet: $_diet ${_lowSalt ? '+ Very Low Salt' : ''}

Each day must include:
- breakfast
- snack1
- lunch
- snack2
- dinner

Return ONLY a valid JSON array like:
[
  {
    "day": "Monday",
    "meals": {
      "breakfast": "...",
      "snack1": "...",
      "lunch": "...",
      "snack2": "...",
      "dinner": "..."
    }
  }
]
""";

    try {
      final raw = await RecipeService.generateWeeklyMealPlan(prompt);

      final decoded = jsonDecode(raw);
      if (decoded is! List) throw Exception("Invalid JSON returned");

      final List<Map<String, dynamic>> casted =
          decoded.map((e) => Map<String, dynamic>.from(e)).toList();

      // Save every meal recipe to Saved Recipes
      for (var day in casted) {
        final meals = Map<String, dynamic>.from(day['meals']);
        for (final meal in meals.values) {
          final recipe = await RecipeService.getRecipe(meal.toString());
          if (recipe != null) {
            await RecipeService.saveRecipeAndPersist(recipe);
          }
        }
      }

      setState(() => _generatedPlan = casted);

      Get.snackbar(
        "Success!",
        "Your 7-day plan is ready & all recipes are saved!",
        backgroundColor: Colors.green,
        colorText: Colors.white,
        icon: const Icon(Icons.check_circle, color: Colors.white),
        duration: const Duration(seconds: 4),
      );
    } catch (e) {
      Get.snackbar(
        "Error",
        "Could not generate plan. Try again.",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.error, color: Colors.white),
      );
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  // ------------------------------------------------------
  //  UI
  // ------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = const Color(0xFF9D4EDD);

    final textColor = isDark ? Colors.white : Colors.black87;
    final cardBg = isDark ? Colors.white12 : Colors.white;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          color: textColor,
          onPressed: () => Get.back(),
        ),
        title: Text(
          "Weekly Meal Plan",
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          _buildSparkleBackground(accent),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                children: [
                  _buildSettingsCard(cardBg, textColor, accent),
                  const SizedBox(height: 40),
                  _buildGenerateButton(accent),
                  const SizedBox(height: 30),
                  if (_generatedPlan != null)
                    _buildGeneratedPlan(cardBg, accent, textColor),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------
  //  WIDGETS
  // ------------------------------------------------------

  Widget _buildSparkleBackground(Color accent) {
    return AnimatedBuilder(
      animation: _sparkleController,
      builder: (_, __) {
        return Stack(
          children: List.generate(20, (i) {
            final t = (_sparkleController.value + i * 0.07) % 1;
            return Positioned(
              left: t * Get.width,
              top: 40 + t * Get.height * 0.9,
              child: Opacity(
                opacity: 0.3 + t * 0.4,
                child: Icon(
                  Icons.auto_awesome,
                  color: accent.withOpacity(0.5),
                  size: 14 + t * 32,
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSettingsCard(Color cardBg, Color textColor, Color accent) {
    return Container(
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accent.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: accent.withOpacity(0.22),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        children: [
          _dropdown("Goal", _goal, goals, (v) => setState(() => _goal = v!)),
          const SizedBox(height: 22),
          _dropdown(
            "Diet Style",
            _diet,
            diets,
            (v) => setState(() => _diet = v!),
          ),
          const SizedBox(height: 22),
          _calorieSlider(accent),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(
              "Low Salt",
              style: GoogleFonts.poppins(
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              "Under 1500mg/day",
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            value: _lowSalt,
            onChanged: (v) => setState(() => _lowSalt = v),
            activeColor: accent,
          ),
        ],
      ),
    );
  }

  Widget _buildGenerateButton(Color accent) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isGenerating ? null : _generateWeeklyPlan,
        icon:
            _isGenerating
                ? const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
                : const Icon(Icons.auto_awesome, size: 30),
        label: Text(
          _isGenerating ? "Creating Your Plan..." : "Generate Weekly Plan",
          style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          padding: const EdgeInsets.symmetric(vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          foregroundColor: Colors.white,
          elevation: 15,
        ),
      ),
    );
  }

  Widget _buildGeneratedPlan(Color cardBg, Color accent, Color textColor) {
    return Column(
      children: [
        Text(
          "Your 7-Day Meal Plan",
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 14),
        ..._generatedPlan!.map((day) {
          final meals = Map<String, dynamic>.from(day['meals']);

          return Card(
            color: cardBg,
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: accent,
                child: Text(
                  day['day'][0],
                  style: const TextStyle(color: Colors.white),
                ),
              ),
              title: Text(
                day['day'],
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              children:
                  meals.entries.map((e) {
                    return ListTile(
                      leading: Icon(
                        {
                              'breakfast': Icons.free_breakfast,
                              'lunch': Icons.lunch_dining,
                              'dinner': Icons.dinner_dining,
                              'snack1': Icons.cookie,
                              'snack2': Icons.cookie,
                            }[e.key] ??
                            Icons.fastfood,
                        color: accent,
                      ),
                      title: Text(
                        StringExt(e.key).capitalize(),
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        e.value,
                        style: GoogleFonts.poppins(fontSize: 15),
                      ),
                    );
                  }).toList(),
            ),
          );
        }),
      ],
    );
  }

  Widget _dropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField(
          value: value,
          items:
              items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
          onChanged: onChanged,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.withOpacity(0.12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
        ),
      ],
    );
  }

  Widget _calorieSlider(Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Daily Calories",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "$_calories kcal",
              style: GoogleFonts.playfairDisplay(fontSize: 22, color: accent),
            ),
          ],
        ),
        Slider(
          value: _calories.toDouble(),
          min: 1000,
          max: 5000,
          activeColor: accent,
          onChanged: (v) => setState(() => _calories = v.round()),
          divisions: 80,
        ),
      ],
    );
  }
}

extension StringExt on String {
  String capitalize() => this[0].toUpperCase() + substring(1);
}
