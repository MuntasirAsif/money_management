import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'theme_extensions/extensions.dart';

part 'part/app_bar_theme.dart';
part 'part/bottom_navigation_bar_theme_data.dart';
part 'part/button_theme_data.dart';
part 'part/checkbox_theme.dart';
part 'part/dropdown_menu_theme_data.dart';
part 'part/input_decoration_theme.dart';
part 'part/navigation_bar_theme.dart';

class $LightThemeData with ThemeExtensions {
  ThemeData call() {
    return ThemeData(
      brightness: Brightness.light,
      extensions: <ThemeExtension<dynamic>>[lightColor, textStyle, dimensions],
      colorScheme: ColorScheme.light(
        primary: lightColor.primary,
        onPrimary: lightColor.onPrimary,
        secondary: lightColor.secondary,
        surface: lightColor.scaffoldBackground,
        onSurface: lightColor.text.primary,
        error: lightColor.error,
      ),
      appBarTheme: _AppBarLightTheme()(),
      scaffoldBackgroundColor: lightColor.scaffoldBackground,
      bottomNavigationBarTheme: _BottomNavigationBarLightThemeData()(),
      navigationBarTheme: _NavigationBarLightThemeData()(),
      elevatedButtonTheme: _ElevatedButtonLightThemeData()(),
      filledButtonTheme: _FilledButtonLightThemeData()(),
      textButtonTheme: _TextButtonLightThemeData()(),
      iconTheme: IconThemeData(color: lightColor.icon),
      primaryIconTheme: IconThemeData(color: lightColor.primary),
      checkboxTheme: _CheckboxTheme()(),
      inputDecorationTheme: _InputDecorationLightTheme()(),
      dropdownMenuTheme: _DropdownMenuLightThemeData()(),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: lightColor.primary,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.light().textTheme,
      ).apply(
        bodyColor: lightColor.text.primary,
        displayColor: lightColor.text.primary,
      ),
    );
  }
}

class $DarkThemeData with ThemeExtensions {
  ThemeData call() {
    return ThemeData(
      brightness: Brightness.dark,
      extensions: <ThemeExtension<dynamic>>[darkColor, textStyle, dimensions],
      colorScheme: ColorScheme.dark(
        primary: darkColor.primary,
        onPrimary: darkColor.onPrimary,
        secondary: darkColor.secondary,
        surface: darkColor.scaffoldBackground,
        onSurface: darkColor.text.primary,
        error: darkColor.error,
      ),
      appBarTheme: _AppBarDarkTheme()(),
      scaffoldBackgroundColor: darkColor.scaffoldBackground,
      bottomNavigationBarTheme: _BottomNavigationBarDarkThemeData()(),
      navigationBarTheme: _NavigationBarDarkThemeData()(),
      elevatedButtonTheme: _ElevatedButtonDarkThemeData()(),
      filledButtonTheme: _FilledButtonDarkThemeData()(),
      textButtonTheme: _TextButtonDarkThemeData()(),
      iconTheme: IconThemeData(color: darkColor.icon),
      primaryIconTheme: IconThemeData(color: darkColor.primary),
      checkboxTheme: _CheckboxTheme()(),
      inputDecorationTheme: _InputDecorationDarkTheme()(),
      dropdownMenuTheme: _DropdownMenuDarkThemeData()(),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: darkColor.onPrimary,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: darkColor.text.primary,
        displayColor: darkColor.text.primary,
      ),
    );
  }
}
