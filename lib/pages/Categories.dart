// import 'package:flutter/material.dart';
// import 'RecipeSearch.dart'; // RecipeService (Gemini + caching)
// import 'RecipeScreen.dart'; // detail page

// class CategoryRecipeScreen extends StatefulWidget {
//   final String category;

//   const CategoryRecipeScreen({super.key, required this.category});

//   @override
//   _CategoryRecipeScreenState createState() => _CategoryRecipeScreenState();
// }

// class _CategoryRecipeScreenState extends State<CategoryRecipeScreen> {
//   // Full list of names (from Gemini) – we page through this
//   List<String> _allSuggestions = [];

//   // Fetched recipe objects so far (paged)
//   List<Map<String, dynamic>> categoryRecipes = [];
//   List<Map<String, dynamic>> filteredRecipes = [];

//   // Paging state
//   static const int _pageSize = 3;
//   int _loadedCount = 0;
//   bool isLoading = true; // first load
//   bool _loadingMore = false; // subsequent loads
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     fetchCategorySuggestionsAndFirstPage();
//   }

//   Future<void> fetchCategorySuggestionsAndFirstPage() async {
//     try {
//       // Get the list of suggested recipe names for this category (+diet prefs)
//       final List<String> suggestions =
//           await RecipeService.getRecipeSuggestionsByCategoryAndPreference(
//             category: widget.category,
//           );

//       setState(() {
//         _allSuggestions = suggestions;
//       });

//       // Load the first page (3) only
//       await _loadNextPage(initial: true);
//     } catch (_) {
//       if (mounted) {
//         setState(() {
//           isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _loadNextPage({bool initial = false}) async {
//     if (_loadingMore) return;
//     if (_loadedCount >= _allSuggestions.length) {
//       if (mounted) setState(() => isLoading = false);
//       return;
//     }

//     if (mounted) {
//       setState(() {
//         if (initial) {
//           isLoading = true; // show big loader on very first fetch
//         } else {
//           _loadingMore = true; // show small loader for "Load more"
//         }
//       });
//     }

//     final int nextEnd =
//         (_loadedCount + _pageSize) > _allSuggestions.length
//             ? _allSuggestions.length
//             : _loadedCount + _pageSize;

//     final List<String> slice = _allSuggestions.sublist(_loadedCount, nextEnd);

//     try {
//       // Fetch recipe objects for this slice
//       final List<Map<String, dynamic>> nextRecipes =
//           await RecipeService.getMultipleRecipes(slice);

//       if (!mounted) return;

//       // Optionally persist to your cache (as your original code did)
//       for (final r in nextRecipes) {
//         await RecipeService.saveRecipeAndPersist(r);
//       }

//       setState(() {
//         categoryRecipes.addAll(nextRecipes);
//         _applyFilter(_searchQuery); // refresh filtered view
//         _loadedCount = nextEnd;
//         isLoading = false;
//         _loadingMore = false;
//       });
//     } catch (_) {
//       if (!mounted) return;
//       setState(() {
//         isLoading = false;
//         _loadingMore = false;
//       });
//     }
//   }

//   void _applyFilter(String query) {
//     _searchQuery = query;
//     if (query.trim().isEmpty) {
//       filteredRecipes = List<Map<String, dynamic>>.from(categoryRecipes);
//     } else {
//       final lower = query.trim().toLowerCase();
//       filteredRecipes =
//           categoryRecipes.where((recipe) {
//             final title = (recipe['name'] ?? '').toString().toLowerCase();
//             return title.contains(lower);
//           }).toList();
//     }
//   }

//   void filterSearch(String query) {
//     setState(() {
//       _applyFilter(query);
//     });
//   }

//   void openRecipe(Map<String, dynamic> recipe) async {
//     // keep your caching behavior
//     await RecipeService.saveRecipeAndPersist(recipe);
//     if (!mounted) return;
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder:
//             (_) => RecipeScreen(
//               savedRecipes: categoryRecipes,
//               initialRecipe: recipe,
//             ),
//       ),
//     );
//   }

//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       child: TextField(
//         onChanged: filterSearch,
//         decoration: InputDecoration(
//           hintText: "Search in ${widget.category}...",
//           prefixIcon: const Icon(Icons.search),
//           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 12,
//             vertical: 10,
//           ),
//           isDense: true,
//         ),
//       ),
//     );
//   }

//   Widget _buildList() {
//     return Expanded(
//       child: ListView.builder(
//         itemCount: filteredRecipes.length,
//         itemBuilder: (context, index) {
//           final recipe = filteredRecipes[index];
//           return Card(
//             margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             elevation: 4,
//             child: ListTile(
//               onTap: () => openRecipe(recipe),
//               title: Text(
//                 recipe['name']?.toString() ?? 'No Title',
//                 maxLines: 1,
//                 overflow: TextOverflow.ellipsis,
//               ),
//               subtitle:
//                   (recipe['ingredients'] is List)
//                       ? Text(
//                         ((recipe['ingredients'] as List)
//                                 .map((i) => i['name'])
//                                 .whereType<String>()
//                                 .take(3)
//                                 .join(', ')) +
//                             '…',
//                       )
//                       : null,
//               trailing: const Icon(Icons.chevron_right),
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildLoadMore() {
//     final bool hasMore = _loadedCount < _allSuggestions.length;
//     // Hide "Load more" while searching
//     final bool show = _searchQuery.trim().isEmpty && hasMore;

//     if (!show) return const SizedBox.shrink();

//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
//       child: SizedBox(
//         width: double.infinity,
//         child: ElevatedButton(
//           onPressed: _loadingMore ? null : () => _loadNextPage(),
//           child:
//               _loadingMore
//                   ? const Padding(
//                     padding: EdgeInsets.symmetric(vertical: 6),
//                     child: SizedBox(
//                       width: 18,
//                       height: 18,
//                       child: CircularProgressIndicator(strokeWidth: 2),
//                     ),
//                   )
//                   : const Text("Load more"),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final body =
//         isLoading && categoryRecipes.isEmpty
//             ? const Center(child: CircularProgressIndicator())
//             : Column(
//               children: [
//                 _buildSearchBar(),
//                 const SizedBox(height: 8),
//                 if (filteredRecipes.isEmpty && categoryRecipes.isNotEmpty)
//                   const Padding(
//                     padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
//                     child: Align(
//                       alignment: Alignment.centerLeft,
//                       child: Text(
//                         "No match found in loaded recipes.",
//                         style: TextStyle(color: Colors.black54),
//                       ),
//                     ),
//                   ),
//                 _buildList(),
//                 _buildLoadMore(),
//               ],
//             );

//     return Scaffold(
//       appBar: AppBar(
//         title: Text("${widget.category} Recipes"),
//         backgroundColor: Colors.deepOrange,
//       ),
//       body: body,
//     );
//   }
// }

// lib/pages/Categories.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'RecipeSearch.dart';
import 'RecipeScreen.dart';

class CategoryRecipeScreen extends StatefulWidget {
  final String category;

  const CategoryRecipeScreen({super.key, required this.category});

  @override
  _CategoryRecipeScreenState createState() => _CategoryRecipeScreenState();
}

class _CategoryRecipeScreenState extends State<CategoryRecipeScreen>
    with TickerProviderStateMixin {
  late AnimationController _sparkleController;

  List<String> _allSuggestions = [];
  List<Map<String, dynamic>> categoryRecipes = [];
  List<Map<String, dynamic>> filteredRecipes = [];

  static const int _pageSize = 4;
  int _loadedCount = 0;
  bool isLoading = true;
  bool _loadingMore = false;
  String _searchQuery = '';
  bool get hasMore => _loadedCount < _allSuggestions.length;

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    fetchCategorySuggestionsAndFirstPage();
  }

  @override
  void dispose() {
    _sparkleController.dispose();
    super.dispose();
  }

  Future<void> fetchCategorySuggestionsAndFirstPage() async {
    try {
      final List<String> suggestions =
          await RecipeService.getRecipeSuggestionsByCategoryAndPreference(
            category: widget.category,
          );

      setState(() => _allSuggestions = suggestions);
      await _loadNextPage(initial: true);
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _loadNextPage({bool initial = false}) async {
    if (_loadingMore || _loadedCount >= _allSuggestions.length) return;

    setState(() {
      initial ? isLoading = true : _loadingMore = true;
    });

    final int nextEnd = (_loadedCount + _pageSize).clamp(
      0,
      _allSuggestions.length,
    );
    final slice = _allSuggestions.sublist(_loadedCount, nextEnd);

    try {
      final nextRecipes = await RecipeService.getMultipleRecipes(slice);

      for (final r in nextRecipes) {
        await RecipeService.saveRecipeAndPersist(r);
      }

      if (!mounted) return;

      setState(() {
        categoryRecipes.addAll(nextRecipes);
        _applyFilter(_searchQuery);
        _loadedCount = nextEnd;
        isLoading = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
          _loadingMore = false;
        });
      }
    }
  }

  void _applyFilter(String query) {
    _searchQuery = query;
    if (query.trim().isEmpty) {
      filteredRecipes = List.from(categoryRecipes);
    } else {
      final lower = query.toLowerCase().trim();
      filteredRecipes =
          categoryRecipes.where((r) {
            final title = (r['name'] ?? '').toString().toLowerCase();
            return title.contains(lower);
          }).toList();
    }
  }

  void openRecipe(Map<String, dynamic> recipe) async {
    await RecipeService.saveRecipeAndPersist(recipe);
    if (!mounted) return;
    Get.to(
      () => RecipeScreen(savedRecipes: categoryRecipes, initialRecipe: recipe),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
    final cardBg =
        isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.95);
    final accent = const Color(0xFF9D4EDD);
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "${widget.category} Recipes",
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: textColor,
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          // Magical background sparkles
          AnimatedBuilder(
            animation: _sparkleController,
            builder:
                (_, __) => Stack(
                  children: List.generate(10, (i) {
                    final t = (_sparkleController.value + i * 0.1) % 1.0;
                    return Positioned(
                      left: t * Get.width,
                      top: 100 + t * Get.height * 0.7,
                      child: Opacity(
                        opacity: 0.3 + t * 0.4,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accent.withOpacity(0.6),
                          size: 16 + t * 24,
                        ),
                      ),
                    );
                  }),
                ),
          ),

          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 16),

                // Search Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TextField(
                    onChanged: (q) => setState(() => _applyFilter(q)),
                    style: TextStyle(color: textColor),
                    decoration: InputDecoration(
                      hintText: "Search in ${widget.category}...",
                      hintStyle: TextStyle(color: textColor.withOpacity(0.6)),
                      prefixIcon: Icon(Icons.search, color: accent),
                      filled: true,
                      fillColor: cardBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide(color: accent, width: 2),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // Loading / Empty States
                if (isLoading && categoryRecipes.isEmpty)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF9D4EDD),
                      ),
                    ),
                  )
                else if (filteredRecipes.isEmpty && categoryRecipes.isNotEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        "No recipes match your search",
                        style: GoogleFonts.poppins(
                          color: textColor.withOpacity(0.6),
                          fontSize: 16,
                        ),
                      ),
                    ),
                  )
                else if (filteredRecipes.isEmpty)
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.restaurant_menu,
                            size: 70,
                            color: accent.withOpacity(0.4),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            "No recipes yet",
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 22,
                              color: textColor.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
                      itemCount:
                          filteredRecipes.length +
                          (_loadingMore || (hasMore && _searchQuery.isEmpty)
                              ? 1
                              : 0),
                      itemBuilder: (_, index) {
                        if (index >= filteredRecipes.length) {
                          if (_searchQuery.isNotEmpty)
                            return const SizedBox.shrink();
                          _loadNextPage();
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }

                        final recipe = filteredRecipes[index];

                        return GestureDetector(
                          onTap: () => openRecipe(recipe),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: cardBg,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: accent.withOpacity(0.3),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withOpacity(0.25),
                                  blurRadius: 20,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Recipe Image or Placeholder
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child:
                                      recipe['image_url'] != null &&
                                              recipe['image_url']
                                                  .toString()
                                                  .isNotEmpty
                                          ? Image.network(
                                            recipe['image_url'],
                                            width: 90,
                                            height: 90,
                                            fit: BoxFit.cover,
                                            errorBuilder:
                                                (_, __, ___) => Container(
                                                  color: accent.withOpacity(
                                                    0.2,
                                                  ),
                                                  child: const Icon(
                                                    Icons.restaurant,
                                                    color: Colors.white70,
                                                  ),
                                                ),
                                          )
                                          : Container(
                                            width: 90,
                                            height: 90,
                                            color: accent.withOpacity(0.2),
                                            child: const Icon(
                                              Icons.restaurant,
                                              color: Colors.white70,
                                            ),
                                          ),
                                ),
                                const SizedBox(width: 16),

                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        recipe['name'] ?? 'Delicious Recipe',
                                        style: GoogleFonts.playfairDisplay(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        (recipe['ingredients']
                                                    as List<dynamic>?)
                                                ?.take(3)
                                                .map((i) => i['name'])
                                                .join(', ') ??
                                            '',
                                        style: TextStyle(
                                          color: textColor.withOpacity(0.7),
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.access_time,
                                            size: 16,
                                            color: accent,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            recipe['time'] ?? '?? min',
                                            style: TextStyle(
                                              color: accent,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                Icon(
                                  Icons.chevron_right,
                                  color: accent,
                                  size: 30,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                // Load More Button
                if (_searchQuery.trim().isEmpty &&
                    _loadedCount < _allSuggestions.length)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 20,
                    ),
                    child: ElevatedButton.icon(
                      onPressed: _loadingMore ? null : _loadNextPage,
                      icon:
                          _loadingMore
                              ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                              : const Icon(Icons.refresh),
                      label: Text(
                        _loadingMore ? "Loading..." : "Load More Magic",
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 8,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
