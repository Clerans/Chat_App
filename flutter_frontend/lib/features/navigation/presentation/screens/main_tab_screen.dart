import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../calls/presentation/screens/calls_screen.dart';
import '../../../chat/presentation/screens/home_screen.dart';
import '../../../contacts/presentation/screens/contacts_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    CallsScreen(),
    ContactsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        height: 65,
        decoration: const BoxDecoration(
          color: AppColors.darkBackground,
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: AppColors.darkBackground,
          selectedItemColor: const Color(0xFF1F8EF1),
          unselectedItemColor: AppColors.darkTextSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.messageSquare, size: 24),
              activeIcon: Icon(LucideIcons.messageSquare, size: 24),
              label: 'Messages',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.phone, size: 24),
              activeIcon: Icon(LucideIcons.phone, size: 24),
              label: 'Calls',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.users, size: 24),
              activeIcon: Icon(LucideIcons.users, size: 24),
              label: 'Contacts',
            ),
            BottomNavigationBarItem(
              icon: Icon(LucideIcons.user, size: 24),
              activeIcon: Icon(LucideIcons.user, size: 24),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
