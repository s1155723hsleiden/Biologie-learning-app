import 'package:flutter/material.dart';
import '../const.dart';
import 'screens/home_screen.dart';
import 'screens/game_menu_screen.dart';
import 'screens/leaderboard_screen.dart';
import 'screens/profile_screen.dart';

class MainLayout extends StatefulWidget {
  final int initialIndex;
  const MainLayout({super.key, this.initialIndex = 1});

  @override
  State<MainLayout> createState() => MainLayoutState();
}

class MainLayoutState extends State<MainLayout> {
  late int _selectedIndex;
  late PageController _pageController;
  
  Key _leaderboardKey = UniqueKey();

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void navigateToTab(int index) {
    if (index == _selectedIndex) return;
    
    // Als we naar het scorebord gaan (index 0), verversen we de Key zodat hij opnieuw laadt
    if (index == 0) {
      setState(() {
        _leaderboardKey = UniqueKey();
      });
    }

    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Image.asset(
          'assets/images/header_logo.png',
          height: 40,
          fit: BoxFit.contain,
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const AlwaysScrollableScrollPhysics(),
        onPageChanged: (index) {
          if (index == 0) {
            setState(() {
              _leaderboardKey = UniqueKey();
            });
          }
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          LeaderboardScreen(key: _leaderboardKey),
          HomeScreen(onGoToGames: () => navigateToTab(2)),
          const GameMenuScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: AppNavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: navigateToTab,
      ),
    );
  }
}

class AppNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AppNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: secondaryColor,
        indicatorColor: Colors.green,
        overlayColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return Colors.green.withOpacity(0.2);
          }
          return null;
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            );
          }
          return const TextStyle(
            color: Colors.white,
            fontSize: 12,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: Colors.black);
          }
          return const IconThemeData(color: Colors.white);
        }),
      ),
      child: NavigationBar(
        height: 70,
        selectedIndex: selectedIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: "Scorebord",
          ),
          NavigationDestination(
            icon: Icon(Icons.home),
            label: "Thuis",
          ),
          NavigationDestination(
            icon: Icon(Icons.videogame_asset),
            label: "Spellen",
          ),
          NavigationDestination(
            icon: Icon(Icons.person),
            label: "Profiel",
          ),
        ],
      ),
    );
  }
}
