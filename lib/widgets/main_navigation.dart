import 'package:flutter/material.dart';
import 'package:vibration/vibration.dart';
import '../screens/obgyn_screen.dart';
import '../screens/medicine_screen.dart';
import '../screens/surgery_screen.dart';
import '../screens/pediatrics_screen.dart';
import '../screens/about_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const ObGynScreen(),
    const MedicineScreen(),
    const SurgeryScreen(),
    const PediatricsScreen(),
    const AboutScreen(),
  ];

  final List<BottomNavigationBarItem> _navItems = [
    const BottomNavigationBarItem(
      icon: Icon(Icons.pregnant_woman),
      label: 'ObGyn',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.local_hospital),
      label: 'IM',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.healing),
      label: 'Surgery',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.child_care),
      label: 'Pediatrics',
    ),
    const BottomNavigationBarItem(
      icon: Icon(Icons.info_outline),
      label: 'About',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        items: _navItems,
        selectedIconTheme: const IconThemeData(size: 28),
        unselectedIconTheme: const IconThemeData(size: 24),
      ),
    );
  }

  void _onTabTapped(int index) async {
    // Haptic feedback
    final hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(duration: 50);
    }

    setState(() {
      _currentIndex = index;
    });
  }
}
