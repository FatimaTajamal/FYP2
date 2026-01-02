// lib/pages/home_screen.dart
import 'package:cook_genie/pages/saved_recipes_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'RecipeScreen.dart';
import 'Categories.dart';
import 'voice_assistant_controller.dart';

// Daily Cooking Hack Provider (non-hardcoded, changes every day)
class DailyCookingHack {
  static final List<String> _hacks = [
    "Line your fridge shelves with plastic wrap — easy cleanup when things spill!",
    "Freeze fresh herbs in olive oil in ice cube trays for instant flavor bombs.",
    "Use a spoon to peel ginger in seconds — way faster than a knife.",
    "Add a pinch of salt to your coffee grounds to reduce bitterness.",
    "Crack eggs on a flat surface, not the edge of a bowl — fewer shell pieces!",
    "Keep brown sugar soft by storing it with a slice of bread or marshmallow.",
    "Use dental floss to cut perfect slices of cake or cheese.",
    "Warm a lemon in the microwave for 15 seconds — doubles the juice yield!",
    "Peel garlic easily: microwave for 10 seconds or shake in a jar.",
    "Cut cherry tomatoes in half all at once between two lids and slice!",
    "Revive stale bread: run under water briefly, then bake at 150°C for 6–8 mins.",
    "Use a wine bottle as a rolling pin in a pinch.",
    "Grate cold butter into flour for perfect flaky pastry every time.",
    "Freeze leftover wine in ice cube trays for cooking later.",
    "Use a hot spoon to easily scoop out squash or pumpkin seeds.",
  ];

  static String getTodayHack() {
    final now = DateTime.now();
    final dayOfYear = now.difference(DateTime(now.year, 1, 1)).inDays + 1;
    return _hacks[dayOfYear % _hacks.length];
  }
}

class HomeScreen extends StatefulWidget {
  final List<Map<String, dynamic>> savedRecipes;
  const HomeScreen({super.key, required this.savedRecipes});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  late final VoiceAssistantController voiceController;
  late final AnimationController _sparkleController;

  final List<Map<String, dynamic>> categories = [
    {
      "title": "Breakfast",
      "icon": Icons.free_breakfast,
      "color": const Color(0xFFFF9A76),
    },
    {
      "title": "Lunch",
      "icon": Icons.lunch_dining,
      "color": const Color(0xFF87EB8A),
    },
    {
      "title": "Dinner",
      "icon": Icons.restaurant_menu,
      "color": const Color(0xFF81BDEE),
    },
    {
      "title": "Brunch",
      "icon": Icons.brunch_dining,
      "color": const Color(0xFFCF86DC),
    },
    {"title": "Snacks", "icon": Icons.cookie, "color": const Color(0xFFE2AAA6)},
    {"title": "Dessert", "icon": Icons.cake, "color": const Color(0xFFFF6BCD)},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
    voiceController = Get.find<VoiceAssistantController>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!voiceController.hasWelcomed) {
        voiceController.hasWelcomed = true;
        voiceController.speak(
          "Welcome home, Chef. Your magical kitchen awaits. Say 'search' to find a recipe, or tap the bar.",
        );
      }
      if (!voiceController.isListening == false) {
        voiceController.startListeningOnHome(savedRecipes: widget.savedRecipes);
      }
    });
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    voiceController.onHomePageLeft();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !voiceController.isListening) {
      voiceController.restartListening(savedRecipes: widget.savedRecipes);
    } else if (state == AppLifecycleState.paused) {
      voiceController.stopListening();
    }
  }

  // Daily Cooking Hack Card
  Widget _buildDailyCookingHack() {
    final String todayHack = DailyCookingHack.getTodayHack();
    final String formattedDate = DateFormat(
      'EEEE, MMMM d',
    ).format(DateTime.now());
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);
    final accentColor = const Color(0xFF9D4EDD);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withOpacity(0.18),
            accentColor.withOpacity(0.08),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: accentColor.withOpacity(0.3), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.25),
            blurRadius: 40,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: accentColor, size: 28),
              const SizedBox(width: 12),
              Text(
                "Daily Cooking Hack",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            todayHack,
            style: TextStyle(
              fontSize: 16.8,
              height: 1.55,
              color: textColor.withOpacity(0.95),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              "— $formattedDate —",
              style: TextStyle(
                fontSize: 13,
                color: textColor.withOpacity(0.6),
                fontFamily: 'Courier',
                letterSpacing: 1.2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);
    final accentColor = const Color(0xFF9D4EDD);

    // Responsive category width
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = (screenWidth - 80) / 3.5; // ~3.5 items visible

    return Scaffold(
      backgroundColor: bgColor,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(
          "Cook Genie",
          style: GoogleFonts.playfairDisplay(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textColor,
        actions: [
          // LIKE / SAVED BUTTON — EXTREME RIGHT
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: const Icon(
                Icons.favorite,
                size: 28,
                color: Color(0xFF9D4EDD),
              ),
              splashRadius: 24,
              onPressed: () {
                // Navigate to Saved Recipes
                Get.to(
                  () => SavedRecipesScreen(
                    savedRecipes: widget.savedRecipes,
                    onBack: () => Get.back(),
                  ),
                );
              },
              tooltip: "Saved Recipes",
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Floating Magical Sparkles
          AnimatedBuilder(
            animation: _sparkleController,
            builder: (context, _) {
              return Stack(
                children: List.generate(16, (i) {
                  final t = (_sparkleController.value + i * 0.06) % 1;
                  final size = 16 + (i % 7) * 9;
                  final x = (i % 4) * Get.width / 4 + t * 160 - 80;
                  final y = t * Get.height * 1.5;
                  return Positioned(
                    left: x,
                    top: y,
                    child: Opacity(
                      opacity: 0.2 + t * 0.5,
                      child: Transform.rotate(
                        angle: t * 6.28,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accentColor.withOpacity(0.6),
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
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              child: Column(
                children: [
                  const SizedBox(height: 10),

                  // Hero Greeting
                  ShaderMask(
                    shaderCallback:
                        (bounds) => const LinearGradient(
                          colors: [
                            Color(0xFFB866FF),
                            Colors.white,
                            Color(0xFF9D4EDD),
                          ],
                          stops: [0.0, 0.5, 1.0],
                        ).createShader(bounds),
                    child: Text(
                      "Hello, Chef",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 204, 150, 204),
                        shadows: [
                          Shadow(
                            color: accentColor.withOpacity(0.9),
                            blurRadius: 50,
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "What magic shall we cook today?",
                    style: TextStyle(
                      fontSize: 17,
                      color: textColor.withOpacity(0.85),
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),

                  // Magical Search Bar
                  GestureDetector(
                    onTap: () {
                      voiceController.stopListening();
                      Get.to(
                        () => RecipeScreen(savedRecipes: widget.savedRecipes),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 26,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color:
                            isDark
                                ? Colors.white.withOpacity(0.11)
                                : Colors.white.withOpacity(0.97),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: accentColor.withOpacity(0.5),
                          width: 2.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.45),
                            blurRadius: 50,
                            spreadRadius: 12,
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, color: accentColor, size: 25),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              "Search recipes, ingredients, or say it out loud...",
                              style: TextStyle(
                                color: textColor.withOpacity(0.75),
                                fontSize: 17,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.mic, color: accentColor, size: 30),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 5),

                  // DAILY COOKING HACK
                  _buildDailyCookingHack(),

                  const SizedBox(height: 5),

                  // Categories Title
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Explore Categories",
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  // RESPONSIVE HORIZONTAL CATEGORIES
                  SizedBox(
                    height: 100,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 18),
                      itemBuilder: (context, index) {
                        final cat = categories[index];
                        return GestureDetector(
                          onTap: () {
                            voiceController.stopListening();
                            Get.to(
                              () =>
                                  CategoryRecipeScreen(category: cat['title']),
                            );
                          },
                          child: Container(
                            width: itemWidth.clamp(80, 100),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  cat['color'].withOpacity(0.95),
                                  cat['color'].withOpacity(0.75),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(34),
                              boxShadow: [
                                BoxShadow(
                                  color: cat['color'].withOpacity(0.6),
                                  blurRadius: 32,
                                  spreadRadius: 8,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  cat['icon'],
                                  size: 44,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  cat['title'],
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
