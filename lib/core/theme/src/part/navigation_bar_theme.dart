part of '../theme_data.dart';

class _NavigationBarLightThemeData with ThemeExtensions {
  NavigationBarThemeData call() {
    return NavigationBarThemeData(
      indicatorColor: lightColor.primary.withValues(alpha: 0.1),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: lightColor.primary);
        }
        return IconThemeData(color: lightColor.icon);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: lightColor.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return TextStyle(color: lightColor.text.secondary, fontSize: 12);
      }),
    );
  }
}

class _NavigationBarDarkThemeData with ThemeExtensions {
  NavigationBarThemeData call() {
    return NavigationBarThemeData(
      indicatorColor: darkColor.primary.withValues(alpha: 0.2),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: darkColor.primary);
        }
        return IconThemeData(color: darkColor.icon);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            color: darkColor.primary,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return TextStyle(color: darkColor.text.secondary, fontSize: 12);
      }),
    );
  }
}
