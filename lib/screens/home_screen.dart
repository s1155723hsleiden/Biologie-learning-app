import 'package:flutter/material.dart';
import '../const.dart';
import '../main_layout.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentIndex: 1,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Welkom bij StudieSTAP",
              style: TextStyle(
                fontSize: 26,
                color: headingColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                "Welkom bij de workshop van ziekte tot zalf.",
                textAlign: TextAlign.center,
                style: TextStyle(color: headingColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}