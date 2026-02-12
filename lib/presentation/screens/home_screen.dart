import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weather__charge/presentation/bloc/theme/theme_bloc.dart';
import 'package:weather__charge/presentation/screens/battery_screen.dart';
import 'package:weather__charge/presentation/screens/weather_screen.dart';
import 'package:weather__charge/presentation/screens/parking_screen.dart';
import 'package:weather__charge/presentation/screens/settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  late AnimationController _fabAnimationController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fabAnimationController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      extendBody: true,
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: const [
          BatteryScreen(),
          WeatherScreen(),
          ParkingScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: theme.shadowColor.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(25),
          child: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            type: BottomNavigationBarType.fixed,
            backgroundColor: isDark ? theme.colorScheme.surface : Colors.white,
            selectedItemColor: theme.colorScheme.primary,
            unselectedItemColor:
                theme.colorScheme.onSurface.withValues(alpha: 0.6),
            elevation: 0,
            selectedFontSize: 12,
            unselectedFontSize: 10,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.battery_charging_full_rounded, size: 24),
                activeIcon: Icon(Icons.battery_charging_full_rounded, size: 28),
                label: 'Battery',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.wb_sunny_outlined, size: 24),
                activeIcon: Icon(Icons.wb_sunny, size: 28),
                label: 'Weather',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.local_parking_outlined, size: 24),
                activeIcon: Icon(Icons.local_parking, size: 28),
                label: 'Parking',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined, size: 24),
                activeIcon: Icon(Icons.settings, size: 28),
                label: 'Settings',
              ),
            ],
          ),
        ),
      ),
      // floatingActionButton: AnimatedScale(
      //   scale: _selectedIndex == 2 ? 1.0 : 0.0,
      //   duration: const Duration(milliseconds: 300),
      //   child: FloatingActionButton(
      //     onPressed: _selectedIndex == 2 ? () {
      //       // This will be handled by the parking screen
      //     } : null,
      //     backgroundColor: theme.colorScheme.secondary,
      //     child: Icon(
      //       Icons.play_arrow,
      //       color: theme.colorScheme.onSecondary,
      //     ),
      //   ),
      // ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }
}
