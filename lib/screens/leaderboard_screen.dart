import 'package:flutter/material.dart';
import 'package:uxade_med1/const.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: secondaryColor,
        title: const Text("Leaderboard"),
      ),

      body: ListView(
        children: List.generate(5, (index) {
          return ListTile(
            leading: const Icon(Icons.person),
            title: Text("Gebruiker ${index + 1}"),
            trailing: Text("${index + 1}"),
          );
        }),
      ),
    );
  }
}