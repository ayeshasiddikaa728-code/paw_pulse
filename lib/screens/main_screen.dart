import 'package:flutter/material.dart';
import 'home_dashboard_screen.dart';
import 'owner_vets_screen.dart';
import 'pet_places_screen.dart';
import 'pets_screen.dart';
import 'reminders_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> screens = [
      HomeDashboardScreen(
        onNavigateToPets: () => setState(() => _selectedIndex = 1),
        onNavigateToReminders: () => setState(() => _selectedIndex = 2),
      ),
      const PetsScreen(),
      const RemindersScreen(),
      const PetPlacesScreen(),
      const OwnerVetsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFFC1CC),
        onDestinationSelected: (int index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded, color: Color(0xFFD81B60)),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded, color: Color(0xFFD81B60)),
            label: 'Pets',
          ),
          NavigationDestination(
            icon: Icon(Icons.alarm_outlined),
            selectedIcon: Icon(Icons.alarm_rounded, color: Color(0xFFD81B60)),
            label: 'Reminders',
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront_rounded, color: Color(0xFFD81B60)),
            label: 'Shops/Foster',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services_rounded, color: Color(0xFFD81B60)),
            label: 'Vets',
          ),
        ],
      ),
    );
  }
}