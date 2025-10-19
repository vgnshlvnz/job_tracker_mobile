import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider with ChangeNotifier {
  static const String _themeKey = 'theme_mode';

  ThemeMode _themeMode = ThemeMode.light;
  bool _isLoading = true;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get isLoading => _isLoading;

  ThemeProvider() {
    _loadThemeFromPreferences();
  }

  /// Load theme preference from local storage
  Future<void> _loadThemeFromPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final themeName = prefs.getString(_themeKey) ?? 'light';

      _themeMode = themeName == 'dark' ? ThemeMode.dark : ThemeMode.light;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    _themeMode = _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();

    await _saveThemeToPreferences();
  }

  /// Set theme mode explicitly
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();

    await _saveThemeToPreferences();
  }

  /// Save theme preference to local storage
  Future<void> _saveThemeToPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, _themeMode == ThemeMode.dark ? 'dark' : 'light');
    } catch (e) {
      debugPrint('Error saving theme preference: $e');
    }
  }
}

// Light theme definition
class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,

    // Color scheme
    colorScheme: ColorScheme.light(
      primary: const Color(0xFF3498db),
      secondary: const Color(0xFF2ecc71),
      tertiary: const Color(0xFFe74c3c),
      surface: Colors.white,
      surfaceContainerHighest: const Color(0xFFf5f5f5),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFF333333),
      error: const Color(0xFFe74c3c),
    ),

    // App bar theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF3498db),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),

    // Card theme
    cardTheme: CardThemeData(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    // Floating action button theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF3498db),
      foregroundColor: Colors.white,
    ),

    // Input decoration theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF3498db), width: 2),
      ),
    ),

    // Chip theme
    chipTheme: ChipThemeData(
      backgroundColor: Colors.grey[200]!,
      labelStyle: const TextStyle(color: Color(0xFF333333)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,

    // Color scheme
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF3498db),
      secondary: const Color(0xFF27ae60),
      tertiary: const Color(0xFFe74c3c),
      surface: const Color(0xFF2d2d2d),
      surfaceContainerHighest: const Color(0xFF1a1a1a),
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: const Color(0xFFe0e0e0),
      error: const Color(0xFFe74c3c),
    ),

    // App bar theme
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF2d2d2d),
      foregroundColor: Color(0xFFe0e0e0),
      elevation: 0,
      centerTitle: true,
    ),

    // Card theme
    cardTheme: CardThemeData(
      elevation: 4,
      color: const Color(0xFF2d2d2d),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),

    // Floating action button theme
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Color(0xFF3498db),
      foregroundColor: Colors.white,
    ),

    // Input decoration theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF3d3d3d),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Color(0xFF3498db), width: 2),
      ),
    ),

    // Chip theme
    chipTheme: const ChipThemeData(
      backgroundColor: Color(0xFF3d3d3d),
      labelStyle: TextStyle(color: Color(0xFFe0e0e0)),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
  );

  // Status colors (consistent across themes)
  static const Map<String, Color> statusColors = {
    'Applied': Color(0xFF3498db),
    'Under Review': Color(0xFF9b59b6),
    'In Process': Color(0xFFf39c12),
    'Interview Scheduled': Color(0xFFe67e22),
    'Interview Completed': Color(0xFF16a085),
    'Offer Received': Color(0xFF27ae60),
    'Accepted': Color(0xFF2ecc71),
    'Rejected': Color(0xFFe74c3c),
    'Withdrawn': Color(0xFF95a5a6),
    'Offer Declined': Color(0xFF7f8c8d),
  };

  // Priority colors
  static const Map<String, Color> priorityColors = {
    'low': Color(0xFF95a5a6),
    'medium': Color(0xFF3498db),
    'high': Color(0xFFf39c12),
    'urgent': Color(0xFFe74c3c),
  };

  // Get status color
  static Color getStatusColor(String status) {
    return statusColors[status] ?? const Color(0xFF95a5a6);
  }

  // Get priority color
  static Color getPriorityColor(String priority) {
    return priorityColors[priority] ?? const Color(0xFF95a5a6);
  }
}
