// import 'package:flutter/material.dart';
// import '../services/saved_recipes_service.dart';
// import 'RecipeScreen.dart';

// class SavedRecipesScreen extends StatefulWidget {
//   final List<Map<String, dynamic>> savedRecipes;
//   final VoidCallback onBack;

//   const SavedRecipesScreen({
//     super.key,
//     required this.savedRecipes,
//     required this.onBack,
//   });

//   @override
//   State<SavedRecipesScreen> createState() => _SavedRecipesScreenState();
// }

// class _SavedRecipesScreenState extends State<SavedRecipesScreen> {
//   List<Map<String, dynamic>> _localSaved = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadFromStorage();
//   }

//   Future<void> _loadFromStorage() async {
//     final all = await SavedRecipesService.loadAll();
//     if (!mounted) return;
//     setState(() {
//       // Prefer storage; fall back to list passed in
//       _localSaved =
//           all.isNotEmpty
//               ? all
//               : List<Map<String, dynamic>>.from(widget.savedRecipes);
//     });
//   }

//   void _openRecipe(Map<String, dynamic> recipe) {
//     Navigator.of(context)
//         .push(
//           MaterialPageRoute(
//             builder:
//                 (_) => RecipeScreen(
//                   savedRecipes: widget.savedRecipes,
//                   initialRecipe: recipe,
//                   //showSearchBar: false, // HIDE SEARCH BAR for saved items
//                 ),
//           ),
//         )
//         .then((_) async {
//           // refresh in case the user unsaved it from detail
//           await _loadFromStorage();
//           if (mounted) setState(() {});
//         });
//   }

//   Future<void> _remove(Map<String, dynamic> recipe) async {
//     // Immediate UI update (no second tap)
//     setState(() {
//       final name = (recipe['name'] ?? '').toString();
//       _localSaved.removeWhere((r) => (r['name'] ?? '').toString() == name);
//       // keep legacy in-memory list in sync too
//       widget.savedRecipes.removeWhere(
//         (r) => (r['name'] ?? '').toString() == name,
//       );
//     });

//     // Persist change
//     await SavedRecipesService.remove(recipe);

//     // Optional: ensure storage/UI fully in sync
//     await _loadFromStorage();

//     if (!mounted) return;
//     ScaffoldMessenger.of(
//       context,
//     ).showSnackBar(const SnackBar(content: Text('Removed from Saved')));
//   }

//   @override
//   Widget build(BuildContext context) {
//     final body =
//         _localSaved.isEmpty
//             ? const Center(child: Text('No saved recipes yet!'))
//             : ListView.separated(
//               padding: const EdgeInsets.all(12),
//               itemCount: _localSaved.length,
//               separatorBuilder: (_, __) => const SizedBox(height: 8),
//               itemBuilder: (context, index) {
//                 final r = _localSaved[index];
//                 return Card(
//                   child: ListTile(
//                     onTap: () => _openRecipe(r),
//                     title: Text(r['name']?.toString() ?? 'Untitled'),
//                     subtitle:
//                         (r['ingredients'] is List)
//                             ? Text(
//                               ((r['ingredients'] as List)
//                                       .map((i) => i['name'])
//                                       .whereType<String>()
//                                       .take(3)
//                                       .join(', ')) +
//                                   '…',
//                             )
//                             : null,
//                     trailing: IconButton(
//                       icon: const Icon(Icons.delete_outline),
//                       onPressed: () => _remove(r),
//                       tooltip: 'Remove',
//                     ),
//                   ),
//                 );
//               },
//             );

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Saved Recipes'),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: widget.onBack,
//         ),
//       ),
//       body: body,
//     );
//   }
// }

// lib/pages/saved_recipes_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/saved_recipes_service.dart';
import 'RecipeScreen.dart';

class SavedRecipesScreen extends StatefulWidget {
  final List<Map<String, dynamic>> savedRecipes;
  final VoidCallback onBack;

  const SavedRecipesScreen({
    super.key,
    required this.savedRecipes,
    required this.onBack,
  });

  @override
  State<SavedRecipesScreen> createState() => _SavedRecipesScreenState();
}

class _SavedRecipesScreenState extends State<SavedRecipesScreen>
    with TickerProviderStateMixin {
  List<Map<String, dynamic>> _localSaved = [];
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _loadFromStorage();

    // Subtle floating glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  Future<void> _loadFromStorage() async {
    final all = await SavedRecipesService.loadAll();
    if (!mounted) return;
    setState(() {
      _localSaved =
          all.isNotEmpty
              ? all
              : List<Map<String, dynamic>>.from(widget.savedRecipes);
    });
  }

  void _openRecipe(Map<String, dynamic> recipe) {
    Navigator.of(context)
        .push(
          PageRouteBuilder(
            pageBuilder:
                (context, animation, secondaryAnimation) => RecipeScreen(
                  savedRecipes: widget.savedRecipes,
                  initialRecipe: recipe,
                ),
            transitionsBuilder: (
              context,
              animation,
              secondaryAnimation,
              child,
            ) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        )
        .then((_) async {
          await _loadFromStorage();
          if (mounted) setState(() {});
        });
  }

  Future<void> _remove(Map<String, dynamic> recipe) async {
    final name = (recipe['name'] ?? '').toString();

    setState(() {
      _localSaved.removeWhere((r) => (r['name'] ?? '').toString() == name);
      widget.savedRecipes.removeWhere(
        (r) => (r['name'] ?? '').toString() == name,
      );
    });

    await SavedRecipesService.remove(recipe);
    await _loadFromStorage();

    if (!mounted) return;
    Get.snackbar(
      "Removed",
      "$name removed from saved",
      backgroundColor: Colors.redAccent.withOpacity(0.9),
      colorText: Colors.white,
      icon: const Icon(Icons.delete_forever, color: Colors.white),
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = const Color(0xFF9D4EDD);
    final bgColor = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
    final cardColor =
        isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.95);
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Saved Recipes",
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
            shadows: [
              Shadow(color: accentColor.withOpacity(0.6), blurRadius: 20),
            ],
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: widget.onBack,
        ),
      ),
      body: Stack(
        children: [
          // Subtle floating sparkles in background
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return Stack(
                children: List.generate(8, (i) {
                  final t = (_glowController.value + i * 0.1) % 1;
                  return Positioned(
                    left: (i % 3) * Get.width / 3 + t * 80,
                    top: t * Get.height,
                    child: Opacity(
                      opacity: 0.3 + t * 0.4,
                      child: Icon(
                        Icons.auto_awesome,
                        color: accentColor.withOpacity(0.4),
                        size: 20 + t * 20,
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Main Content
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child:
                _localSaved.isEmpty
                    ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 80,
                            color: textColor.withOpacity(0.4),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            "No saved recipes yet",
                            style: TextStyle(
                              fontSize: 20,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                          Text(
                            "Save your favorites and they’ll appear here",
                            style: TextStyle(
                              fontSize: 16,
                              color: textColor.withOpacity(0.5),
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.only(top: 10),
                      itemCount: _localSaved.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final r = _localSaved[index];
                        final title =
                            r['name']?.toString() ?? 'Untitled Recipe';
                        final ingredients =
                            (r['ingredients'] as List?)
                                ?.map((i) => i['name'])
                                .whereType<String>()
                                .take(3)
                                .join(', ') ??
                            '';

                        return GestureDetector(
                          onTap: () => _openRecipe(r),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(28),
                              border: Border.all(
                                color: accentColor.withOpacity(0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withOpacity(0.25),
                                  blurRadius: 30,
                                  spreadRadius: 5,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Recipe Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      if (ingredients.isNotEmpty)
                                        Text(
                                          "$ingredients${((r['ingredients'] as List?)?.length ?? 0) > 3 ? ' …' : ''}",
                                          style: TextStyle(
                                            fontSize: 15,
                                            color: textColor.withOpacity(0.7),
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                                // Remove Button
                                GestureDetector(
                                  onTap: () => _remove(r),
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.redAccent.withOpacity(0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.redAccent,
                                      size: 28,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
