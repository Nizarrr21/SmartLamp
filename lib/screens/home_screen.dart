import 'package:flutter/material.dart';
import 'control_screen.dart';
import 'calibration_screen.dart';
import 'schedule_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ControlScreen(),
    const CalibrationScreen(),
    const ScheduleScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: isDark 
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
          child: NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            height: 70,
            indicatorColor: const Color(0xFFFFB300).withOpacity(0.2),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.lightbulb_outline, size: 24),
                selectedIcon: Icon(Icons.lightbulb, size: 28),
                label: 'Kontrol',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_outlined, size: 24),
                selectedIcon: Icon(Icons.tune, size: 28),
                label: 'Kalibrasi',
              ),
              NavigationDestination(
                icon: Icon(Icons.schedule_outlined, size: 24),
                selectedIcon: Icon(Icons.schedule, size: 28),
                label: 'Jadwal',
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined, size: 24),
                selectedIcon: Icon(Icons.settings, size: 28),
                label: 'Pengaturan',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
