import 'package:flutter/material.dart';

class AppTheme {
  // Light theme colors
  static final ColorScheme _lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Colors.teal,
    onPrimary: Colors.white,
    primaryContainer: Colors.teal.shade100,
    onPrimaryContainer: Colors.teal.shade900,
    secondary: Colors.blueAccent,
    onSecondary: Colors.white,
    secondaryContainer: Colors.blueAccent.shade100,
    onSecondaryContainer: Colors.blue.shade900,
    tertiary: Colors.orangeAccent,
    onTertiary: Colors.black,
    tertiaryContainer: Colors.orangeAccent.shade100,
    onTertiaryContainer: Colors.deepOrange.shade900,
    error: Colors.redAccent,
    onError: Colors.white,
    errorContainer: Colors.red.shade100,
    onErrorContainer: Colors.red.shade900,
    background: Colors.grey[50]!,
    onBackground: Colors.black87,
    surface: Colors.white,
    onSurface: Colors.black87,
    surfaceVariant: Colors.grey[200]!,
    onSurfaceVariant: Colors.grey[800]!,
    outline: Colors.grey[400]!,
    outlineVariant: Colors.grey[300]!,
    shadow: Colors.black.withOpacity(0.1),
    scrim: Colors.black.withOpacity(0.2),
    inverseSurface: Colors.black,
    onInverseSurface: Colors.white,
    inversePrimary: Colors.tealAccent,
    surfaceTint: Colors.teal,
  );

  // Dark theme colors
  static final ColorScheme _darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Colors.tealAccent,
    onPrimary: Colors.black,
    primaryContainer: Colors.teal.shade700,
    onPrimaryContainer: Colors.tealAccent.shade100,
    secondary: Colors.blueAccent,
    onSecondary: Colors.black,
    secondaryContainer: Colors.blue.shade700,
    onSecondaryContainer: Colors.blue.shade100,
    tertiary: Colors.orangeAccent,
    onTertiary: Colors.black,
    tertiaryContainer: Colors.deepOrange.shade700,
    onTertiaryContainer: Colors.orange.shade100,
    error: Colors.redAccent,
    onError: Colors.black,
    errorContainer: Colors.red.shade700,
    onErrorContainer: Colors.red.shade100,
    background: Colors.grey[900]!,
    onBackground: Colors.white,
    surface: Colors.grey[850]!,
    onSurface: Colors.white,
    surfaceVariant: Colors.grey[800]!,
    onSurfaceVariant: Colors.grey[300]!,
    outline: Colors.grey[600]!,
    outlineVariant: Colors.grey[700]!,
    shadow: Colors.black.withOpacity(0.3),
    scrim: Colors.black.withOpacity(0.4),
    inverseSurface: Colors.white,
    onInverseSurface: Colors.black,
    inversePrimary: Colors.teal,
    surfaceTint: Colors.tealAccent,
  );

  // Light theme
  static final ThemeData lightTheme = ThemeData(
    colorScheme: _lightColorScheme,
    useMaterial3: true,

    // Use colorScheme properties instead of direct color assignments
    scaffoldBackgroundColor: _lightColorScheme.background,

    appBarTheme: AppBarTheme(
      backgroundColor: _lightColorScheme.surface,
      foregroundColor: _lightColorScheme.onSurface,
      centerTitle: true,
      elevation: 0,
    ),

cardTheme: CardThemeData(
      color: _lightColorScheme.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
    ),

    // Use colorScheme for FAB
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _lightColorScheme.primaryContainer,
      foregroundColor: _lightColorScheme.onPrimaryContainer,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Update slider theme for Material 3
    sliderTheme: SliderThemeData(
      activeTrackColor: _lightColorScheme.primary,
      inactiveTrackColor: _lightColorScheme.primary.withOpacity(0.24),
      thumbColor: _lightColorScheme.primary,
      overlayColor: _lightColorScheme.primary.withOpacity(0.12),
      tickMarkShape: const RoundSliderTickMarkShape(),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
    ),

    // Add navigationBarTheme for Material 3
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: _lightColorScheme.primaryContainer,
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _lightColorScheme.onSurface,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: _lightColorScheme.onSurfaceVariant,
        );
      }),
      iconTheme: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return IconThemeData(
            size: 24,
            color: _lightColorScheme.onSurface,
          );
        }
        return IconThemeData(
          size: 24,
          color: _lightColorScheme.onSurfaceVariant,
        );
      }),
    ),

    // Keep bottom navigation bar theme for backward compatibility
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _lightColorScheme.surface,
      selectedItemColor: _lightColorScheme.primary,
      unselectedItemColor: _lightColorScheme.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // Update text theme for Material 3
    textTheme: TextTheme(
      displayLarge: TextStyle(color: _lightColorScheme.onBackground),
      displayMedium: TextStyle(color: _lightColorScheme.onBackground),
      displaySmall: TextStyle(color: _lightColorScheme.onBackground),
      headlineMedium: TextStyle(color: _lightColorScheme.onBackground),
      headlineSmall: TextStyle(color: _lightColorScheme.onBackground),
      titleLarge: TextStyle(color: _lightColorScheme.onBackground),
      titleMedium: TextStyle(color: _lightColorScheme.onBackground),
      titleSmall: TextStyle(color: _lightColorScheme.onBackground),
      bodyLarge: TextStyle(color: _lightColorScheme.onBackground),
      bodyMedium: TextStyle(color: _lightColorScheme.onBackground),
      bodySmall: TextStyle(color: _lightColorScheme.onSurfaceVariant),
      labelLarge: TextStyle(color: _lightColorScheme.onBackground),
      labelMedium: TextStyle(color: _lightColorScheme.onBackground),
      labelSmall: TextStyle(color: _lightColorScheme.onBackground),
    ),

    // Add input decoration theme for text fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _lightColorScheme.surfaceVariant.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _lightColorScheme.error, width: 2),
      ),
    ),
  );

  // Dark theme
  static final ThemeData darkTheme = ThemeData(
    colorScheme: _darkColorScheme,
    useMaterial3: true,

    // Use colorScheme properties instead of direct color assignments
    scaffoldBackgroundColor: _darkColorScheme.background,

    appBarTheme: AppBarTheme(
      backgroundColor: _darkColorScheme.surface,
      foregroundColor: _darkColorScheme.onSurface,
      centerTitle: true,
      elevation: 0,
    ),

cardTheme: CardThemeData(
        color: _darkColorScheme.surface,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        clipBehavior: Clip.antiAlias,
      ),

    // Use colorScheme for FAB
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: _darkColorScheme.primaryContainer,
      foregroundColor: _darkColorScheme.onPrimaryContainer,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),

    // Update slider theme for Material 3
    sliderTheme: SliderThemeData(
      activeTrackColor: _darkColorScheme.primary,
      inactiveTrackColor: _darkColorScheme.primary.withOpacity(0.24),
      thumbColor: _darkColorScheme.primary,
      overlayColor: _darkColorScheme.primary.withOpacity(0.12),
      tickMarkShape: const RoundSliderTickMarkShape(),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
    ),

    // Add navigationBarTheme for Material 3
    navigationBarTheme: NavigationBarThemeData(
      indicatorColor: _darkColorScheme.primaryContainer,
      labelTextStyle: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: _darkColorScheme.onSurface,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.normal,
          color: _darkColorScheme.onSurfaceVariant,
        );
      }),
      iconTheme: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.selected)) {
          return IconThemeData(
            size: 24,
            color: _darkColorScheme.onSurface,
          );
        }
        return IconThemeData(
          size: 24,
          color: _darkColorScheme.onSurfaceVariant,
        );
      }),
    ),

    // Keep bottom navigation bar theme for backward compatibility
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: _darkColorScheme.surface,
      selectedItemColor: _darkColorScheme.primary,
      unselectedItemColor: _darkColorScheme.onSurfaceVariant,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),

    // Update text theme for Material 3
    textTheme: TextTheme(
      displayLarge: TextStyle(color: _darkColorScheme.onBackground),
      displayMedium: TextStyle(color: _darkColorScheme.onBackground),
      displaySmall: TextStyle(color: _darkColorScheme.onBackground),
      headlineMedium: TextStyle(color: _darkColorScheme.onBackground),
      headlineSmall: TextStyle(color: _darkColorScheme.onBackground),
      titleLarge: TextStyle(color: _darkColorScheme.onBackground),
      titleMedium: TextStyle(color: _darkColorScheme.onBackground),
      titleSmall: TextStyle(color: _darkColorScheme.onBackground),
      bodyLarge: TextStyle(color: _darkColorScheme.onBackground),
      bodyMedium: TextStyle(color: _darkColorScheme.onBackground),
      bodySmall: TextStyle(color: _darkColorScheme.onSurfaceVariant),
      labelLarge: TextStyle(color: _darkColorScheme.onBackground),
      labelMedium: TextStyle(color: _darkColorScheme.onBackground),
      labelSmall: TextStyle(color: _darkColorScheme.onBackground),
    ),

    // Add input decoration theme for text fields
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _darkColorScheme.surfaceVariant.withOpacity(0.5),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.outline, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.error, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _darkColorScheme.error, width: 2),
      ),
    ),
  );
}
