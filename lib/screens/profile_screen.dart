import 'package:flutter/material.dart';
import '../const.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircleAvatar(
            radius: 50,
            backgroundColor: primaryColor,
            child: Icon(Icons.person, size: 50, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            "Gebruikersprofiel",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: headingColor,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Naam: Gebruiker 1",
            style: TextStyle(fontSize: 18, color: headingColor),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: accentColor),
            child: const Text("Uitloggen", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}