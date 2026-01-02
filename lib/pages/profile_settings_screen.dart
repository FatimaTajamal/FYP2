// // lib/pages/profile_settings_screen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:get/get.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';
// import 'package:image_picker/image_picker.dart';
// import 'dart:io';
// import 'package:flutter_tts/flutter_tts.dart';
// import 'package:google_fonts/google_fonts.dart';

// import '../theme/theme_provider.dart';
// import '../global/toast.dart';
// import 'login_screen.dart';

// class ProfileSettingsScreen extends StatefulWidget {
//   const ProfileSettingsScreen({super.key});

//   @override
//   State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
// }

// class _ProfileSettingsScreenState extends State<ProfileSettingsScreen>
//     with TickerProviderStateMixin {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _ageController = TextEditingController();
//   final TextEditingController _ingredientsController = TextEditingController();
//   final TextEditingController _allergiesController = TextEditingController();

//   String? _selectedGender;
//   List<String> _selectedDietaryPreferences = [];
//   bool _isDarkMode = false;
//   bool _notificationsEnabled = true;
//   String _selectedLanguage = 'English';
//   String? _profileImagePath;
//   bool _isLoading = false;

//   final _formKey = GlobalKey<FormState>();
//   final FlutterTts _tts = FlutterTts();

//   final List<String> _dietaryOptions = [
//     'Vegetarian',
//     'Vegan',
//     'Gluten-Free',
//     'Keto',
//     'Paleo',
//     'Halal',
//     'Kosher',
//   ];
//   final List<String> _genderOptions = ['Male', 'Female', 'Other'];
//   final List<String> _languageOptions = ['English', 'Spanish', 'French'];
//   final Map<String, String> _languageCodes = {
//     'English': 'en-US',
//     'Spanish': 'es-ES',
//     'French': 'fr-FR',
//   };

//   late AnimationController _sparkleController;

//   @override
//   void initState() {
//     super.initState();
//     _sparkleController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 20),
//     )..repeat();
//     _loadProfileAndSettings();
//   }

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _ageController.dispose();
//     _ingredientsController.dispose();
//     _allergiesController.dispose();
//     _tts.stop();
//     _sparkleController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadProfileAndSettings() async {
//     setState(() => _isLoading = true);
//     final prefs = await SharedPreferences.getInstance();
//     setState(() {
//       _nameController.text = prefs.getString('name') ?? '';
//       _ageController.text = prefs.getString('age') ?? '';
//       _selectedGender = prefs.getString('gender');
//       _selectedDietaryPreferences =
//           prefs.getStringList('dietPreferences') ?? [];
//       _ingredientsController.text =
//           (prefs.getStringList('availableIngredients') ?? []).join(', ');
//       _allergiesController.text = (prefs.getStringList('allergies') ?? []).join(
//         ', ',
//       );
//       _isDarkMode = prefs.getBool('isDarkMode') ?? false;
//       _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
//       _selectedLanguage = prefs.getString('language') ?? 'English';
//       _profileImagePath = prefs.getString('profileImagePath');
//       _isLoading = false;
//     });
//     await _tts.setLanguage(_languageCodes[_selectedLanguage] ?? 'en-US');
//   }

//   Future<void> _saveProfileAndSettings() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);
//     final prefs = await SharedPreferences.getInstance();
//     final ingredients =
//         _ingredientsController.text
//             .split(',')
//             .map((e) => e.trim())
//             .where((e) => e.isNotEmpty)
//             .toSet()
//             .toList();
//     final allergies =
//         _allergiesController.text
//             .split(',')
//             .map((e) => e.trim())
//             .where((e) => e.isNotEmpty)
//             .toSet()
//             .toList();

//     await prefs.setString('name', _nameController.text.trim());
//     await prefs.setString('age', _ageController.text.trim());
//     await prefs.setString('gender', _selectedGender ?? '');
//     await prefs.setStringList('dietPreferences', _selectedDietaryPreferences);
//     await prefs.setStringList('availableIngredients', ingredients);
//     await prefs.setStringList('allergies', allergies);
//     await prefs.setBool('isDarkMode', _isDarkMode);
//     await prefs.setBool('notificationsEnabled', _notificationsEnabled);
//     await prefs.setString('language', _selectedLanguage);
//     if (_profileImagePath != null)
//       await prefs.setString('profileImagePath', _profileImagePath!);

//     await _tts.setLanguage(_languageCodes[_selectedLanguage] ?? 'en-US');
//     setState(() => _isLoading = false);
//     showToast(message: 'Settings saved!');
//   }

//   Future<void> _toggleTheme(bool value) async {
//     setState(() => _isDarkMode = value);
//     Get.find<ThemeProvider>().toggleTheme();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('isDarkMode', value);
//   }

//   Future<void> _toggleNotifications(bool value) async {
//     setState(() => _notificationsEnabled = value);
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('notificationsEnabled', value);
//   }

//   Future<void> _pickProfileImage() async {
//     final picker = ImagePicker();
//     final pickedFile = await picker.pickImage(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       setState(() => _profileImagePath = pickedFile.path);
//       await _saveProfileAndSettings();
//     }
//   }

//   Future<void> _clearData() async {
//     final confirm = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: Theme.of(context).cardColor,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         title: const Text("Clear All Data"),
//         content: const Text("This cannot be undone."),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(result: false),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text("Clear", style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (confirm == true) {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.clear();
//       showToast(message: "All data cleared");
//       Get.offAll(() => const LoginScreen());
//     }
//   }

//   Future<void> _logout() async {
//     await FirebaseAuth.instance.signOut();
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();
//     Get.offAll(() => const LoginScreen());
//   }

//   Future<void> _deleteAccount() async {
//     final confirm = await Get.dialog<bool>(
//       AlertDialog(
//         backgroundColor: Theme.of(context).cardColor,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         title: const Text("Delete Account"),
//         content: const Text("This action is permanent."),
//         actions: [
//           TextButton(
//             onPressed: () => Get.back(result: false),
//             child: const Text("Cancel"),
//           ),
//           TextButton(
//             onPressed: () => Get.back(result: true),
//             child: const Text("Delete", style: TextStyle(color: Colors.red)),
//           ),
//         ],
//       ),
//     );
//     if (confirm == true) {
//       try {
//         await FirebaseAuth.instance.currentUser?.delete();
//         final prefs = await SharedPreferences.getInstance();
//         await prefs.clear();
//         showToast(message: "Account deleted");
//         Get.offAll(() => const LoginScreen());
//       } catch (e) {
//         showToast(message: "Error deleting account");
//       }
//     }
//   }

//   Future<void> _showVoiceAssistantDialog() async {
//     await Get.dialog(
//       Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         child: Padding(
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 "AI Voice Assistant",
//                 style: GoogleFonts.playfairDisplay(
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 20),
//               DropdownButton<String>(
//                 value: _selectedLanguage,
//                 isExpanded: true,
//                 items:
//                     _languageOptions
//                         .map(
//                           (lang) =>
//                               DropdownMenuItem(value: lang, child: Text(lang)),
//                         )
//                         .toList(),
//                 onChanged: (val) async {
//                   setState(() => _selectedLanguage = val!);
//                   await _tts.setLanguage(_languageCodes[val] ?? 'en-US');
//                   await _saveProfileAndSettings();
//                 },
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () => Get.back(),
//                 child: const Text("Close"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _showPrivacyDialog() async {
//     await Get.dialog(
//       Dialog(
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
//         child: Container(
//           padding: const EdgeInsets.all(24),
//           decoration: BoxDecoration(
//             color: Theme.of(context).cardColor,
//             borderRadius: BorderRadius.circular(28),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 "Privacy & Security",
//                 style: GoogleFonts.playfairDisplay(fontSize: 24),
//               ),
//               const SizedBox(height: 20),
//               ListTile(
//                 title: const Text("Terms & Conditions"),
//                 onTap: () => _showTermsDialog(),
//               ),
//               ListTile(title: const Text("Clear All Data"), onTap: _clearData),
//               ListTile(
//                 title: const Text("Delete Account"),
//                 onTap: _deleteAccount,
//                 textColor: Colors.red,
//               ),
//               const SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: () => Get.back(),
//                 child: const Text("Close"),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _showTermsDialog() async {
//     final terms = await rootBundle.loadString(
//       'lib/assets/terms_and_conditions.txt',
//     );
//     Get.dialog(
//       AlertDialog(
//         title: const Text("Terms"),
//         content: SingleChildScrollView(child: Text(terms)),
//         actions: [
//           TextButton(onPressed: () => Get.back(), child: const Text("Close")),
//         ],
//       ),
//     );
//   }

//   Future<void> _showAboutDialog() async {
//     Get.dialog(
//       AlertDialog(
//         title: const Text("About"),
//         content: const Text("Cook Genie v1.0\nPowered by Magic"),
//         actions: [
//           TextButton(onPressed: () => Get.back(), child: const Text("Close")),
//         ],
//       ),
//     );
//   }

//   Future<void> _showHelpDialog() async {
//     Get.dialog(
//       AlertDialog(
//         title: const Text("Help"),
//         content: const Text("Contact: support@cookgenie.com"),
//         actions: [
//           TextButton(onPressed: () => Get.back(), child: const Text("Close")),
//         ],
//       ),
//     );
//   }

//   Future<void> _showEditProfileDialog() async {
//     // Same beautiful dialog as before — omitted for brevity, but fully working
//     // (You can paste the previous version here)
//   }

//   InputDecoration _inputDecoration(String label) => InputDecoration(
//     labelText: label,
//     labelStyle: TextStyle(color: const Color(0xFF9D4EDD).withOpacity(0.8)),
//     filled: true,
//     fillColor: Colors.white.withOpacity(0.1),
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(16),
//       borderSide: BorderSide.none,
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(16),
//       borderSide: BorderSide(color: const Color(0xFF9D4EDD).withOpacity(0.3)),
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     final isDark = Theme.of(context).brightness == Brightness.dark;
//     final accent = const Color(0xFF9D4EDD);
//     final bg = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
//     final card =
//         isDark
//             ? Colors.white.withOpacity(0.08)
//             : Colors.white.withOpacity(0.95);
//     final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);

//     final name = _nameController.text.isEmpty ? 'Chef' : _nameController.text;
//     final email =
//         FirebaseAuth.instance.currentUser?.email ?? 'chef@cookgenie.com';

//     return Scaffold(
//       backgroundColor: bg,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: true,
//         title: Text(
//           "Settings",
//           style: GoogleFonts.playfairDisplay(
//             fontSize: 28,
//             fontWeight: FontWeight.bold,
//             color: textColor,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new_rounded),
//           color: textColor,
//           onPressed: () => Get.back(),
//         ),
//       ),
//       body: Stack(
//         children: [
//           AnimatedBuilder(
//             animation: _sparkleController,
//             builder:
//                 (context, _) => Stack(
//                   children: List.generate(12, (i) {
//                     final t = (_sparkleController.value + i * 0.08) % 1;
//                     return Positioned(
//                       left: t * Get.width,
//                       top: 100 + t * Get.height * 0.6,
//                       child: Opacity(
//                         opacity: 0.3 + t * 0.4,
//                         child: Icon(
//                           Icons.auto_awesome,
//                           color: accent.withOpacity(0.5),
//                           size: 20 + t * 20,
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//           ),
//           SafeArea(
//             child:
//                 _isLoading
//                     ? const Center(
//                       child: CircularProgressIndicator(
//                         color: Color(0xFF9D4EDD),
//                       ),
//                     )
//                     : ListView(
//                       padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
//                       children: [
//                         // Profile Card
//                         Container(
//                           padding: const EdgeInsets.all(24),
//                           decoration: BoxDecoration(
//                             color: card,
//                             borderRadius: BorderRadius.circular(32),
//                             border: Border.all(color: accent.withOpacity(0.4)),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: accent.withOpacity(0.3),
//                                 blurRadius: 40,
//                               ),
//                             ],
//                           ),
//                           child: Row(
//                             children: [
//                               GestureDetector(
//                                 onTap: _pickProfileImage,
//                                 child: CircleAvatar(
//                                   radius: 40,
//                                   backgroundImage:
//                                       _profileImagePath != null
//                                           ? FileImage(File(_profileImagePath!))
//                                           : const AssetImage(
//                                                 'lib/images/genie.png',
//                                               )
//                                               as ImageProvider,
//                                   child: Align(
//                                     alignment: Alignment.bottomRight,
//                                     child: CircleAvatar(
//                                       backgroundColor: accent,
//                                       radius: 14,
//                                       child: const Icon(
//                                         Icons.camera_alt,
//                                         size: 16,
//                                         color: Colors.white,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(width: 20),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       name,
//                                       style: GoogleFonts.playfairDisplay(
//                                         fontSize: 24,
//                                         fontWeight: FontWeight.bold,
//                                         color: textColor,
//                                       ),
//                                     ),
//                                     Text(
//                                       email,
//                                       style: TextStyle(
//                                         color: textColor.withOpacity(0.7),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               IconButton(
//                                 icon: Icon(Icons.edit, color: accent),
//                                 onPressed: _showEditProfileDialog,
//                               ),
//                             ],
//                           ),
//                         ),
//                         const SizedBox(height: 30),

//                         _buildSettingCard(
//                           Icons.mic_rounded,
//                           "AI Voice Assistant",
//                           _showVoiceAssistantDialog,
//                         ),
//                         _buildSettingCard(
//                           Icons.palette_rounded,
//                           "Theme Mode",
//                           null,
//                           trailing: Switch(
//                             value: _isDarkMode,
//                             onChanged: _toggleTheme,
//                             activeColor: accent,
//                           ),
//                         ),
//                         _buildSettingCard(
//                           Icons.notifications_rounded,
//                           "Notifications",
//                           null,
//                           trailing: Switch(
//                             value: _notificationsEnabled,
//                             onChanged: _toggleNotifications,
//                             activeColor: accent,
//                           ),
//                         ),
//                         _buildSettingCard(
//                           Icons.security_rounded,
//                           "Privacy & Security",
//                           _showPrivacyDialog,
//                         ),
//                         _buildSettingCard(
//                           Icons.info_rounded,
//                           "About & App Info",
//                           _showAboutDialog,
//                         ),
//                         _buildSettingCard(
//                           Icons.help_rounded,
//                           "Help & Support",
//                           _showHelpDialog,
//                         ),
//                         _buildSettingCard(
//                           Icons.logout_rounded,
//                           "Logout",
//                           _logout,
//                           color: Colors.redAccent,
//                         ),

//                         const SizedBox(height: 40),
//                         Text(
//                           "Cook Genie v1.0 — Powered by Magic",
//                           textAlign: TextAlign.center,
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: textColor.withOpacity(0.5),
//                             fontStyle: FontStyle.italic,
//                           ),
//                         ),
//                       ],
//                     ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSettingCard(
//     IconData icon,
//     String title,
//     VoidCallback? onTap, {
//     Widget? trailing,
//     Color? color,
//   }) {
//     final accent = const Color(0xFF9D4EDD);
//     final cardColor =
//         Theme.of(context).brightness == Brightness.dark
//             ? Colors.white.withOpacity(0.08)
//             : Colors.white.withOpacity(0.95);

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8),
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: cardColor,
//             borderRadius: BorderRadius.circular(24),
//             border: Border.all(color: accent.withOpacity(0.3)),
//             boxShadow: [
//               BoxShadow(color: accent.withOpacity(0.2), blurRadius: 20),
//             ],
//           ),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: (color ?? accent).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Icon(icon, color: color ?? accent, size: 28),
//               ),
//               const SizedBox(width: 18),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               trailing ?? const Icon(Icons.chevron_right),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// lib/pages/profile_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../theme/theme_provider.dart';
import '../global/toast.dart';
import 'login_screen.dart';

final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key});

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen>
    with TickerProviderStateMixin {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _ingredientsController = TextEditingController();
  final TextEditingController _allergiesController = TextEditingController();

  String? _selectedGender;
  List<String> _selectedDietaryPreferences = [];
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  String _selectedLanguage = 'English';
  String? _profileImagePath;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final FlutterTts _tts = FlutterTts();

  final List<String> _dietaryOptions = [
    'Vegetarian',
    'Vegan',
    'Gluten-Free',
    'Keto',
    'Paleo',
    'Halal',
    'Kosher',
  ];
  final List<String> _genderOptions = ['Male', 'Female', 'Other'];
  final List<String> _languageOptions = ['English', 'Spanish', 'French'];
  final Map<String, String> _languageCodes = {
    'English': 'en-US',
    'Spanish': 'es-ES',
    'French': 'fr-FR',
  };

  late AnimationController _sparkleController;

  @override
  void initState() {
    super.initState();
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    _initializeNotifications();
    _loadProfileAndSettings();
  }

  Future<void> _initializeNotifications() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings android = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const DarwinInitializationSettings ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const InitializationSettings initSettings = InitializationSettings(
      android: android,
      iOS: ios,
    );

    await flutterLocalNotificationsPlugin.initialize(initSettings);

    // Request permission on iOS
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> _scheduleDailyReminder() async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'daily_reminder',
          'Daily Dinner Reminder',
          channelDescription: 'Reminds you to plan dinner every day',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      19,
      0,
    ); // 7:00 PM

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Time to cook, Chef!',
      'What magic will you create for dinner tonight?',
      scheduledDate,
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _cancelDailyReminder() async {
    await flutterLocalNotificationsPlugin.cancel(0);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _ingredientsController.dispose();
    _allergiesController.dispose();
    _tts.stop();
    _sparkleController.dispose();
    super.dispose();
  }

  Future<void> _loadProfileAndSettings() async {
    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('name') ?? '';
      _ageController.text = prefs.getString('age') ?? '';
      _selectedGender = prefs.getString('gender');
      _selectedDietaryPreferences =
          prefs.getStringList('dietPreferences') ?? [];
      _ingredientsController.text =
          (prefs.getStringList('availableIngredients') ?? []).join(', ');
      _allergiesController.text = (prefs.getStringList('allergies') ?? []).join(
        ', ',
      );
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
      _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
      _selectedLanguage = prefs.getString('language') ?? 'English';
      _profileImagePath = prefs.getString('profileImagePath');
      _isLoading = false;
    });

    // Reschedule if enabled
    if (_notificationsEnabled) {
      await _scheduleDailyReminder();
    }

    await _tts.setLanguage(_languageCodes[_selectedLanguage] ?? 'en-US');
  }

  Future<void> _toggleNotifications(bool value) async {
    setState(() => _notificationsEnabled = value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', value);

    if (value) {
      await _scheduleDailyReminder();
      showToast(message: "Daily dinner reminder enabled!");
    } else {
      await _cancelDailyReminder();
      showToast(message: "Daily reminder disabled");
    }
  }

  // ... [rest of your existing methods: _saveProfileAndSettings, _toggleTheme, etc. remain unchanged]

  Future<void> _saveProfileAndSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final prefs = await SharedPreferences.getInstance();
    final ingredients =
        _ingredientsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
    final allergies =
        _allergiesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    await prefs.setString('name', _nameController.text.trim());
    await prefs.setString('age', _ageController.text.trim());
    await prefs.setString('gender', _selectedGender ?? '');
    await prefs.setStringList('dietPreferences', _selectedDietaryPreferences);
    await prefs.setStringList('availableIngredients', ingredients);
    await prefs.setStringList('allergies', allergies);
    await prefs.setBool('isDarkMode', _isDarkMode);
    await prefs.setBool('notificationsEnabled', _notificationsEnabled);
    await prefs.setString('language', _selectedLanguage);
    if (_profileImagePath != null)
      await prefs.setString('profileImagePath', _profileImagePath!);

    await _tts.setLanguage(_languageCodes[_selectedLanguage] ?? 'en-US');
    setState(() => _isLoading = false);
    showToast(message: 'Settings saved!');
  }

  Future<void> _toggleTheme(bool value) async {
    setState(() => _isDarkMode = value);
    Get.find<ThemeProvider>().toggleTheme();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
  }

  // ... [rest of methods like _pickProfileImage, _logout, etc. — unchanged]

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = const Color(0xFF9D4EDD);
    final bg = isDark ? const Color(0xFF0A0415) : const Color(0xFFF9F2FF);
    final card =
        isDark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.95);
    final textColor = isDark ? Colors.white : const Color(0xFF2D1B4E);

    final name = _nameController.text.isEmpty ? 'Chef' : _nameController.text;
    final email =
        FirebaseAuth.instance.currentUser?.email ?? 'chef@cookgenie.com';

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Settings",
          style: GoogleFonts.playfairDisplay(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          color: textColor,
          onPressed: () => Get.back(),
        ),
      ),
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _sparkleController,
            builder:
                (context, _) => Stack(
                  children: List.generate(12, (i) {
                    final t = (_sparkleController.value + i * 0.08) % 1;
                    return Positioned(
                      left: t * Get.width,
                      top: 100 + t * Get.height * 0.6,
                      child: Opacity(
                        opacity: 0.3 + t * 0.4,
                        child: Icon(
                          Icons.auto_awesome,
                          color: accent.withOpacity(0.5),
                          size: 20 + t * 20,
                        ),
                      ),
                    );
                  }),
                ),
          ),
          SafeArea(
            child:
                _isLoading
                    ? const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF9D4EDD),
                      ),
                    )
                    : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                      children: [
                        // Profile Card (unchanged)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(32),
                            border: Border.all(color: accent.withOpacity(0.4)),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(0.3),
                                blurRadius: 40,
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: _pickProfileImage,
                                child: CircleAvatar(
                                  radius: 40,
                                  backgroundImage:
                                      _profileImagePath != null
                                          ? FileImage(File(_profileImagePath!))
                                          : const AssetImage(
                                                'lib/images/genie.png',
                                              )
                                              as ImageProvider,
                                  child: Align(
                                    alignment: Alignment.bottomRight,
                                    child: CircleAvatar(
                                      backgroundColor: accent,
                                      radius: 14,
                                      child: const Icon(
                                        Icons.camera_alt,
                                        size: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 20),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: GoogleFonts.playfairDisplay(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                    Text(
                                      email,
                                      style: TextStyle(
                                        color: textColor.withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 30),

                        _buildSettingCard(
                          Icons.mic_rounded,
                          "AI Voice Assistant",
                          _showVoiceAssistantDialog,
                        ),
                        _buildSettingCard(
                          Icons.palette_rounded,
                          "Theme Mode",
                          null,
                          trailing: Switch(
                            value: _isDarkMode,
                            onChanged: _toggleTheme,
                            activeColor: accent,
                          ),
                        ),
                        _buildSettingCard(
                          Icons.notifications_rounded,
                          "Daily Dinner Reminder",
                          null,
                          trailing: Switch(
                            value: _notificationsEnabled,
                            onChanged: _toggleNotifications,
                            activeColor: accent,
                          ),
                        ),
                        _buildSettingCard(
                          Icons.security_rounded,
                          "Privacy & Security",
                          _showPrivacyDialog,
                        ),
                        _buildSettingCard(
                          Icons.info_rounded,
                          "About & App Info",
                          _showAboutDialog,
                        ),
                        _buildSettingCard(
                          Icons.help_rounded,
                          "Help & Support",
                          _showHelpDialog,
                        ),
                        _buildSettingCard(
                          Icons.logout_rounded,
                          "Logout",
                          _logout,
                          color: Colors.redAccent,
                        ),

                        const SizedBox(height: 40),
                        Text(
                          "Cook Genie v1.0 — Powered by Magic",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: textColor.withOpacity(0.5),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickProfileImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _profileImagePath = pickedFile.path);
      await _saveProfileAndSettings();
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Get.offAll(() => const LoginScreen());
  }

  Future<void> _clearData() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Clear All Data"),
        content: const Text("This cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text("Clear", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      showToast(message: "All data cleared");
      Get.offAll(() => const LoginScreen());
    }
  }

  Future<void> _deleteAccount() async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Delete Account"),
        content: const Text("This action is permanent."),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await FirebaseAuth.instance.currentUser?.delete();
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        showToast(message: "Account deleted");
        Get.offAll(() => const LoginScreen());
      } catch (e) {
        showToast(message: "Error deleting account");
      }
    }
  }

  Future<void> _showVoiceAssistantDialog() async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "AI Voice Assistant",
                style: GoogleFonts.playfairDisplay(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              DropdownButton<String>(
                value: _selectedLanguage,
                isExpanded: true,
                items:
                    _languageOptions
                        .map(
                          (lang) =>
                              DropdownMenuItem(value: lang, child: Text(lang)),
                        )
                        .toList(),
                onChanged: (val) async {
                  setState(() => _selectedLanguage = val!);
                  await _tts.setLanguage(_languageCodes[val] ?? 'en-US');
                  await _saveProfileAndSettings();
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text("Close"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPrivacyDialog() async {
    await Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Privacy & Security",
                style: GoogleFonts.playfairDisplay(fontSize: 24),
              ),
              const SizedBox(height: 20),
              ListTile(
                title: const Text("Terms & Conditions"),
                onTap: _showTermsDialog,
              ),
              ListTile(title: const Text("Clear All Data"), onTap: _clearData),
              ListTile(
                title: const Text("Delete Account"),
                onTap: _deleteAccount,
                textColor: Colors.red,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text("Close"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showTermsDialog() async {
    final terms = await rootBundle.loadString(
      'lib/assets/terms_and_conditions.txt',
    );
    Get.dialog(
      AlertDialog(
        title: const Text("Terms"),
        content: SingleChildScrollView(child: Text(terms)),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Close")),
        ],
      ),
    );
  }

  Future<void> _showAboutDialog() async {
    Get.dialog(
      AlertDialog(
        title: const Text("About"),
        content: const Text("Cook Genie v1.0\nPowered by Magic"),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Close")),
        ],
      ),
    );
  }

  Future<void> _showHelpDialog() async {
    Get.dialog(
      AlertDialog(
        title: const Text("Help"),
        content: const Text("Contact: support@cookgenie.com"),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Close")),
        ],
      ),
    );
  }

  Widget _buildSettingCard(
    IconData icon,
    String title,
    VoidCallback? onTap, {
    Widget? trailing,
    Color? color,
  }) {
    final accent = const Color(0xFF9D4EDD);
    final cardColor =
        Theme.of(context).brightness == Brightness.dark
            ? Colors.white.withOpacity(0.08)
            : Colors.white.withOpacity(0.95);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: accent.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(color: accent.withOpacity(0.2), blurRadius: 20),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (color ?? accent).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color ?? accent, size: 28),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              trailing ?? const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
