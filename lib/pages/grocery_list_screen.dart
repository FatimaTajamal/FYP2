// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:flutter_slidable/flutter_slidable.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../theme/theme_provider.dart';
// import 'grocery_storage.dart';

// class GroceryController extends GetxController {
//   var groceryList = <Map<String, dynamic>>[].obs;

//   @override
//   void onInit() {
//     super.onInit();
//     loadFromStorage();
//   }

//   void addItem(String item) {
//     if (item.isNotEmpty && !groceryList.any((e) => e['name'] == item)) {
//       groceryList.add({"name": item, "checked": false});
//       GroceryStorage().addIngredients([item]);
//     }
//   }

//   void addItems(List<String> items) {
//     bool added = false;
//     for (var item in items) {
//       if (item.isNotEmpty && !groceryList.any((e) => e['name'] == item)) {
//         groceryList.add({"name": item, "checked": false});
//         added = true;
//       }
//     }
//     if (added) {
//       groceryList.refresh();
//       GroceryStorage().addIngredients(items);
//     }
//   }

//   void toggleCheck(int index) {
//     groceryList[index]["checked"] = !groceryList[index]["checked"];
//     groceryList.refresh();
//   }

//   void removeItem(int index) async {
//     final removed = groceryList.removeAt(index);
//     final existing = await GroceryStorage().getIngredients();
//     existing.remove(removed["name"]);
//     await GroceryStorage.overwriteIngredients(existing);
//   }

//   void clearAll() async {
//     groceryList.clear();
//     await GroceryStorage().clearIngredients();
//   }

//   void loadFromStorage() async {
//     final savedItems = await GroceryStorage().getIngredients();
//     for (var item in savedItems) {
//       if (!groceryList.any((e) => e['name'] == item)) {
//         groceryList.add({"name": item, "checked": false});
//       }
//     }
//   }
// }

// class GroceryListScreen extends StatelessWidget {
//   final GroceryController controller = Get.put(GroceryController());
//   GroceryListScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     final _ = Get.find<ThemeProvider>();
//     TextEditingController input = TextEditingController();

//     return Scaffold(
//       backgroundColor: Theme.of(context).scaffoldBackgroundColor,
//       appBar: AppBar(
//         title: Text(
//           "My Grocery List",
//           style: GoogleFonts.poppins(
//             fontWeight: FontWeight.w600,
//             color: Theme.of(context).appBarTheme.foregroundColor,
//           ),
//         ),
//         centerTitle: true,
//         backgroundColor:
//             Theme.of(context).appBarTheme.backgroundColor ?? Colors.deepOrange,
//         foregroundColor:
//             Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
//         elevation: 0,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.delete_forever),
//             tooltip: "Clear All",
//             color:
//                 Theme.of(context).appBarTheme.foregroundColor ?? Colors.white,
//             onPressed: () async {
//               final confirm = await showDialog<bool>(
//                 context: context,
//                 builder:
//                     (_) => AlertDialog(
//                       title: Text(
//                         "Clear Grocery List",
//                         style: TextStyle(
//                           color: Theme.of(context).textTheme.titleLarge?.color,
//                         ),
//                       ),
//                       content: Text(
//                         "Are you sure you want to remove all items?",
//                         style: TextStyle(
//                           color: Theme.of(context).textTheme.bodyMedium?.color,
//                         ),
//                       ),
//                       actions: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context, false),
//                           child: Text(
//                             "Cancel",
//                             style: TextStyle(
//                               color:
//                                   Theme.of(context).textTheme.bodyMedium?.color,
//                             ),
//                           ),
//                         ),
//                         TextButton(
//                           onPressed: () => Navigator.pop(context, true),
//                           child: Text(
//                             "Clear",
//                             style: TextStyle(
//                               color:
//                                   Theme.of(context).textTheme.bodyMedium?.color,
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//               );
//               if (confirm == true) controller.clearAll();
//             },
//           ),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _buildInputField(context, input),
//             const SizedBox(height: 20),
//             Text(
//               "Your Items",
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.w600,
//                 color: Theme.of(context).textTheme.titleLarge?.color,
//               ),
//             ),
//             const SizedBox(height: 12),
//             _buildGroceryList(context),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInputField(BuildContext context, TextEditingController input) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: Theme.of(context).cardColor,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Theme.of(context).shadowColor.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: TextField(
//               controller: input,
//               style: GoogleFonts.poppins(
//                 fontSize: 16,
//                 color: Theme.of(context).textTheme.bodyMedium?.color,
//               ),
//               decoration: InputDecoration(
//                 hintText: "Add grocery item...",
//                 hintStyle: TextStyle(
//                   color: Theme.of(
//                     context,
//                   ).textTheme.bodyMedium?.color?.withOpacity(0.5),
//                 ),
//                 border: InputBorder.none,
//               ),
//               onSubmitted: (val) {
//                 controller.addItem(val.trim());
//                 input.clear();
//               },
//             ),
//           ),
//           IconButton(
//             icon: const Icon(
//               Icons.add_circle,
//               color: Colors.deepOrange,
//               size: 30,
//             ),
//             onPressed: () {
//               controller.addItem(input.text.trim());
//               input.clear();
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGroceryList(BuildContext context) {
//     return Expanded(
//       child: Obx(() {
//         if (controller.groceryList.isEmpty) {
//           return Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(
//                   Icons.shopping_cart_outlined,
//                   size: 60,
//                   color: Theme.of(
//                     context,
//                   ).textTheme.bodyMedium?.color?.withOpacity(0.4),
//                 ),
//                 const SizedBox(height: 12),
//                 Text(
//                   "Your grocery list is empty",
//                   style: GoogleFonts.poppins(
//                     fontSize: 16,
//                     color: Theme.of(
//                       context,
//                     ).textTheme.bodyMedium?.color?.withOpacity(0.6),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         }

//         return ListView.separated(
//           itemCount: controller.groceryList.length,
//           separatorBuilder: (_, __) => const SizedBox(height: 8),
//           itemBuilder: (context, index) {
//             final item = controller.groceryList[index];
//             return Slidable(
//               key: ValueKey(item["name"]),
//               endActionPane: ActionPane(
//                 motion: const DrawerMotion(),
//                 children: [
//                   SlidableAction(
//                     onPressed: (_) => controller.removeItem(index),
//                     backgroundColor: Colors.red,
//                     foregroundColor: Colors.white,
//                     icon: Icons.delete,
//                     label: 'Delete',
//                   ),
//                 ],
//               ),
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: Theme.of(context).cardColor,
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Theme.of(context).shadowColor.withOpacity(0.1),
//                       blurRadius: 4,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: ListTile(
//                   leading: Checkbox(
//                     value: item["checked"],
//                     activeColor: Colors.deepOrange,
//                     checkColor: Colors.white,
//                     onChanged: (_) => controller.toggleCheck(index),
//                   ),
//                   title: Text(
//                     item["name"],
//                     style: GoogleFonts.poppins(
//                       fontSize: 17,
//                       decoration:
//                           item["checked"] ? TextDecoration.lineThrough : null,
//                       color:
//                           item["checked"]
//                               ? Theme.of(
//                                 context,
//                               ).textTheme.bodyMedium?.color?.withOpacity(0.6)
//                               : Theme.of(context).textTheme.bodyMedium?.color,
//                     ),
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       }),
//     );
//   }
// }
// lib/pages/grocery_list_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme_provider.dart';
import 'grocery_storage.dart';

class GroceryController extends GetxController {
  var groceryList = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadFromStorage();
  }

  void addItem(String item) {
    final trimmed = item.trim();
    if (trimmed.isEmpty) return;
    if (!groceryList.any(
      (e) => e['name'].toString().toLowerCase() == trimmed.toLowerCase(),
    )) {
      groceryList.add({"name": trimmed, "checked": false});
      GroceryStorage().addIngredients([trimmed]);
    }
  }

  void addItems(List<String> items) {
    bool added = false;
    for (var item in items) {
      final trimmed = item.trim();
      if (trimmed.isNotEmpty &&
          !groceryList.any(
            (e) => e['name'].toString().toLowerCase() == trimmed.toLowerCase(),
          )) {
        groceryList.add({"name": trimmed, "checked": false});
        added = true;
      }
    }
    if (added) {
      groceryList.refresh();
      GroceryStorage().addIngredients(items.map((e) => e.trim()).toList());
    }
  }

  void toggleCheck(int index) {
    groceryList[index]["checked"] = !groceryList[index]["checked"];
    groceryList.refresh();
  }

  void removeItem(int index) async {
    final removedName = groceryList.removeAt(index)["name"];
    final existing = await GroceryStorage().getIngredients();
    existing.remove(removedName);
    await GroceryStorage.overwriteIngredients(existing);
  }

  void clearAll() async {
    groceryList.clear();
    await GroceryStorage().clearIngredients();
  }

  void loadFromStorage() async {
    final saved = await GroceryStorage().getIngredients();
    groceryList.assignAll(
      saved.map((item) => {"name": item, "checked": false}).toList(),
    );
  }
}

class GroceryListScreen extends StatefulWidget {
  const GroceryListScreen({super.key});

  @override
  State<GroceryListScreen> createState() => _GroceryListScreenState();
}

class _GroceryListScreenState extends State<GroceryListScreen>
    with TickerProviderStateMixin {
  final GroceryController controller = Get.put(GroceryController());
  final TextEditingController _inputController = TextEditingController();
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _addItemAndClear() {
    final text = _inputController.text.trim();
    if (text.isNotEmpty) {
      controller.addItem(text);
      _inputController.clear();
      Get.snackbar(
        "Added",
        text,
        backgroundColor: const Color(0xFF9D4EDD).withOpacity(0.9),
        colorText: Colors.white,
        duration: const Duration(milliseconds: 800),
        margin: const EdgeInsets.all(16),
        borderRadius: 16,
        icon: const Icon(Icons.check_circle, color: Colors.white),
      );
    }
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
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Grocery List",
          style: GoogleFonts.playfairDisplay(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: textColor,
            shadows: [
              Shadow(color: accentColor.withOpacity(0.6), blurRadius: 25),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.delete_sweep_rounded,
              color: textColor.withOpacity(0.8),
              size: 28,
            ),
            onPressed: () async {
              final confirm = await Get.dialog<bool>(
                AlertDialog(
                  backgroundColor: cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  title: Text(
                    "Clear Everything?",
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  content: Text(
                    "All items will be removed permanently.",
                    style: TextStyle(color: textColor.withOpacity(0.8)),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(result: false),
                      child: Text(
                        "Cancel",
                        style: TextStyle(color: textColor.withOpacity(0.6)),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Get.back(result: true),
                      child: const Text(
                        "Clear All",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
              if (confirm == true) controller.clearAll();
            },
          ),
          const SizedBox(width: 12),
        ],
      ),

      body: Stack(
        children: [
          // Floating sparkles background
          AnimatedBuilder(
            animation: _glowController,
            builder: (context, _) {
              return Stack(
                children: List.generate(10, (i) {
                  final t = (_glowController.value + i * 0.1) % 1.0;
                  return Positioned(
                    left: (i % 4) * Get.width / 4 + t * 60,
                    top: 100 + t * Get.height * 0.7,
                    child: Opacity(
                      opacity: 0.3 + t * 0.3,
                      child: Icon(
                        Icons.auto_awesome,
                        color: accentColor.withOpacity(0.4),
                        size: 16 + t * 20,
                      ),
                    ),
                  );
                }),
              );
            },
          ),

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Magical Input Field
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(32),
                      border: Border.all(
                        color: accentColor.withOpacity(0.5),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: accentColor.withOpacity(0.4),
                          blurRadius: 30,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            style: TextStyle(color: textColor, fontSize: 18),
                            textInputAction: TextInputAction.done,
                            decoration: InputDecoration(
                              hintText: "Add grocery item...",
                              hintStyle: TextStyle(
                                color: textColor.withOpacity(0.6),
                              ),
                              border: InputBorder.none,
                            ),
                            onSubmitted: (_) => _addItemAndClear(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap: _addItemAndClear,
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: accentColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: accentColor.withOpacity(0.7),
                                  blurRadius: 20,
                                  spreadRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.add,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  Text(
                    "Your Items",
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Grocery List
                  Expanded(
                    child: Obx(() {
                      if (controller.groceryList.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.shopping_basket_outlined,
                                size: 100,
                                color: textColor.withOpacity(0.3),
                              ),
                              const SizedBox(height: 24),
                              Text(
                                "No items yet",
                                style: TextStyle(
                                  fontSize: 20,
                                  color: textColor.withOpacity(0.6),
                                ),
                              ),
                              Text(
                                "Tap + to add your first item",
                                style: TextStyle(
                                  color: textColor.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.separated(
                        itemCount: controller.groceryList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          final item = controller.groceryList[index];
                          final bool isChecked = item["checked"];

                          return Slidable(
                            key: ValueKey(item["name"]),
                            endActionPane: ActionPane(
                              motion: const StretchMotion(),
                              extentRatio: 0.3,
                              children: [
                                SlidableAction(
                                  onPressed:
                                      (_) => controller.removeItem(index),
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  icon: Icons.delete_forever,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ],
                            ),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: cardColor,
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: accentColor.withOpacity(0.4),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accentColor.withOpacity(0.2),
                                    blurRadius: 20,
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => controller.toggleCheck(index),
                                    child: AnimatedContainer(
                                      duration: const Duration(
                                        milliseconds: 300,
                                      ),
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color:
                                            isChecked
                                                ? accentColor
                                                : Colors.transparent,
                                        border: Border.all(
                                          color: accentColor,
                                          width: 3,
                                        ),
                                      ),
                                      child:
                                          isChecked
                                              ? const Icon(
                                                Icons.check,
                                                color: Colors.white,
                                                size: 22,
                                              )
                                              : const SizedBox(
                                                width: 22,
                                                height: 22,
                                              ),
                                    ),
                                  ),
                                  const SizedBox(width: 18),
                                  Expanded(
                                    child: Text(
                                      item["name"],
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                        color:
                                            isChecked
                                                ? textColor.withOpacity(0.5)
                                                : textColor,
                                        decoration:
                                            isChecked
                                                ? TextDecoration.lineThrough
                                                : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
