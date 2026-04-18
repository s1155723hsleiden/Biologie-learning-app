import 'package:flutter/material.dart';
import 'minigame1/home_page.dart';

class GameScreen extends StatelessWidget {
  final String difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  Widget build(BuildContext context) {
    return HomePage(difficulty: difficulty);
  }
}