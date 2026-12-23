import 'package:material_ui/material_ui.dart';

class AppTheme {
  const AppTheme._();

  static const Color orange = Color(0xFFF47B20);
  static const Color orangeHover = Color(0xFFD95D0B);
  static const Color softOrange = Color(0xFFFFF1E5);
  static const Color darkOrange = Color(0xFFA94308);
  static const Color charcoal = Color(0xFF171717);
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrey = Color(0xFFF4F4F4);
  static const Color border = Color(0xFFE5E5E5);
  static const Color error = darkOrange;

  static ThemeData get light {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: orange,
          brightness: Brightness.light,
        ).copyWith(
          primary: orange,
          onPrimary: white,
          secondary: darkOrange,
          onSecondary: white,
          surface: white,
          onSurface: charcoal,
          error: error,
          onError: white,
          outline: border,
        );
    final textTheme = ThemeData.light().textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: charcoal,
      displayColor: charcoal,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightGrey,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        backgroundColor: white,
        foregroundColor: charcoal,
        surfaceTintColor: white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: orange,
          foregroundColor: white,
          disabledBackgroundColor: border,
          disabledForegroundColor: charcoal,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: orange,
          foregroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: orange, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: error, width: 2),
        ),
      ),
      dividerColor: border,
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: orange,
        linearTrackColor: softOrange,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: softOrange,
        selectedColor: orange,
        disabledColor: lightGrey,
        side: const BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: white,
        surfaceTintColor: white,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: white,
        surfaceTintColor: white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: charcoal,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: white),
        behavior: SnackBarBehavior.floating,
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: softOrange,
        surfaceTintColor: white,
      ),
    );
  }
}
