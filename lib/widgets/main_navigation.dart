import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../screens/obgyn_screen.dart';
import '../screens/medicine_screen.dart';
import '../screens/surgery_screen.dart';
import '../screens/pediatrics_screen.dart';
import '../screens/protocols/clinical_protocols_screen.dart';
import '../screens/about_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/ward_round/patient_list_screen.dart';
import '../screens/ehr/patient_chart_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const FavoritesScreen(),
    const PatientListScreen(),
    const ObGynScreen(),
    const MedicineScreen(),
    const SurgeryScreen(),
    const PediatricsScreen(),
    const ClinicalProtocolsScreen(),
    const PatientChartScreen(patientId: '123'), // Hardcoded patient ID
    const AboutScreen(),
  ];

  final List<NavigationDestination> _destinations = const [
    NavigationDestination(icon: Icon(Icons.star_outline), label: 'Favorites'),
    NavigationDestination(
        icon: Icon(Icons.medical_services_outlined), label: 'Ward Round'),
    NavigationDestination(icon: Icon(Icons.pregnant_woman), label: 'ObGyn'),
    NavigationDestination(icon: Icon(Icons.local_hospital), label: 'IM'),
    NavigationDestination(icon: Icon(Icons.healing), label: 'Surgery'),
    NavigationDestination(icon: Icon(Icons.child_care), label: 'Pediatrics'),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Protocols',
    ),
    NavigationDestination(icon: Icon(Icons.monitor_heart_outlined), label: 'EHR'),
    NavigationDestination(icon: Icon(Icons.info_outline), label: 'About'),
  ];

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;
    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (i) => _onTabTapped(i),
              labelType: NavigationRailLabelType.selected,
              destinations: const [
                NavigationRailDestination(
                  icon: Icon(Icons.star_outline),
                  label: Text('Favorites'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.medical_services_outlined),
                  label: Text('Ward Round'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.pregnant_woman),
                  label: Text('ObGyn'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.local_hospital),
                  label: Text('IM'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.healing),
                  label: Text('Surgery'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.child_care),
                  label: Text('Pediatrics'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  selectedIcon: Icon(Icons.menu_book),
                  label: Text('Protocols'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.monitor_heart_outlined),
                  label: Text('EHR'),
                ),
                NavigationRailDestination(
                  icon: Icon(Icons.info_outline),
                  label: Text('About'),
                ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: IndexedStack(index: _currentIndex, children: _screens),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        destinations: _destinations,
        onDestinationSelected: (i) => _onTabTapped(i),
      ),
    );
  }

  void _onTabTapped(int index) async {
    // Haptic feedback (skip on web; guard exceptions)
    if (!kIsWeb) {
      try {
        // Using services haptic provides basic feedback if available
        // (keep light touch; avoid plugin on web)
        // HapticFeedback.lightImpact(); // optional
      } catch (_) {}
    }

    setState(() {
      _currentIndex = index;
    });
  }
}