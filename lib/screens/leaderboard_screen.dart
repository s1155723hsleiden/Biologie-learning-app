import 'package:flutter/material.dart';
import 'package:uxade_med1/const.dart';

import '../main_layout.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 0,
      child: ListView(
        children: const [
          ListTile(
            title: Text("Gebruiker 1", style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}