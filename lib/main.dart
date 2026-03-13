import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/service/notification_service.dart';
import 'core/service/cache/cache_service.dart';
import 'core/routes/part_of.dart';
import 'core/theme/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    final prefs = await SharedPreferences.getInstance();

    await NotificationService.init();
    await NotificationService.scheduleDailyReminder();

    ErrorWidget.builder = (FlutterErrorDetails details) {
      return Material(
        child: SafeArea(
          child: Container(
            color: Colors.red,
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Text(
                details.exceptionAsString(),
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
          ),
        ),
      );
    };

    runApp(
      ProviderScope(
        overrides: [
          cacheServiceProvider.overrideWithValue(SharedPreferencesService(prefs)),
        ],
        child: const MyApp(),
      ),
    );
  } catch (e, stack) {
    debugPrint('Initialization error: $e\n$stack');
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Failed to initialize app:\n$e',
                style: const TextStyle(color: Colors.red, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    //final themeMode = ref.watch(themeControllerProvider);

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return MaterialApp.router(
          title: 'Money Management',
          debugShowCheckedModeBanner: false,
          themeMode: ThemeMode.light,
          routerConfig: router,
          theme: $LightThemeData()(),
          darkTheme: $DarkThemeData()(),
        );
      },
    );
  }
}
