import 'package:flutter/material.dart';
import '../const.dart';
import '../screens/home_screen.dart';
import '../screens/game_menu_screen.dart';
import '../screens/leaderboard_screen.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final int currentIndex;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentIndex,
  });

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return;

    Widget page;

    switch (index) {
      case 0:
        page = const LeaderboardScreen();
        break;
      case 1:
        page = const HomeScreen();
        break;
      case 2:
        page = const GameMenuScreen();
        break;
      default:
        page = const HomeScreen();
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      /// 🔝 HEADER
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false, // Removes default back button if present
        title: const Text(
          "STUDIESTAP",
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
      ),

      body: child,

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: currentIndex,
        backgroundColor: secondaryColor,
        selectedItemColor: accentColor,
        unselectedItemColor: textColor.withOpacity(0.7),
        showUnselectedLabels: true,
        onTap: (index) => _navigate(context, index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: "Scorebord",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.videogame_asset),
            label: "Spellen",
          ),
        ],
      ),
    );
  }
}