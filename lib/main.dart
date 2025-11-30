import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/lamp_provider.dart';
import 'services/schedule_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ScheduleService().init();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LampProvider(),
      child: MaterialApp(
        title: 'Smart Lamp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFFB300),
            primary: const Color(0xFFFFB300),
            secondary: const Color(0xFFFF6F00),
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Color(0xFF1A1A1A),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            color: Colors.white,
          ),
          fontFamily: 'SF Pro Display',
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            },
          ),
          textTheme: const TextTheme(
            displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF1A1A1A), letterSpacing: -0.5),
            displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A), letterSpacing: -0.3),
            displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFF1A1A1A)),
            headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
            bodyLarge: TextStyle(fontSize: 16, color: Color(0xFF4A4A4A)),
            bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF6A6A6A)),
          ),
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFFFB300),
            primary: const Color(0xFFFFB300),
            secondary: const Color(0xFFFF6F00),
            brightness: Brightness.dark,
            surface: const Color(0xFF1A1A1A),
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF000000),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Color(0xFFFFFFFF),
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
            color: const Color(0xFF1A1A1A),
          ),
          fontFamily: 'SF Pro Display',
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
            },
          ),
          textTheme: const TextTheme(
            displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFFFFFFFF), letterSpacing: -0.5),
            displayMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF), letterSpacing: -0.3),
            displaySmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Color(0xFFFFFFFF)),
            headlineMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFFFFFFFF)),
            bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFB0B0B0)),
            bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF8A8A8A)),
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
