import 'package:flutter/material.dart';
import '../const.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildPodium(),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            children: [
              _buildLeaderboardItem(1, "User 1", const [Color(0xFFFDBB2D), Color(0xFFB21F1F)]),
              _buildLeaderboardItem(2, "User 2", const [Color(0xFFBDC3C7), Color(0xFF2C3E50)]),
              _buildLeaderboardItem(3, "User 3", const [Color(0xFF804A00), Color(0xFF3B240B)]),
              _buildLeaderboardItem(4, "User 4", null),
              _buildLeaderboardItem(5, "User 5", null),
              _buildLeaderboardItem(6, "User 6", null),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPodium() {
    return Container(
      height: 250,
      width: double.infinity,
      color: const Color(0xFF4A89F3),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Background "ground"
          Positioned(
            bottom: 0,
            child: Container(
              height: 20,
              width: 500,
              color: const Color(0xFFF5C06A),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2nd Place
              _podiumPillar(height: 100, rank: "2", label: "2"),
              const SizedBox(width: 10),
              // 1st Place
              _podiumPillar(height: 140, rank: "1", label: "1", hasCrown: true),
              const SizedBox(width: 10),
              // 3rd Place
              _podiumPillar(height: 80, rank: "3", label: "3"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _podiumPillar({required double height, required String rank, required String label, bool hasCrown = false}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (hasCrown)
          const Icon(Icons.workspace_premium, color: Colors.orange, size: 30),
        const Icon(Icons.account_circle, color: Colors.white, size: 40),
        const SizedBox(height: 5),
        Container(
          width: 60,
          height: height,
          decoration: const BoxDecoration(
            color: Color(0xFF2C2C2C),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(5),
              topRight: Radius.circular(5),
            ),
          ),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.orange, width: 2),
              ),
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem(int rank, String name, List<Color>? gradientColors) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      height: 60,
      decoration: BoxDecoration(
        color: gradientColors == null ? const Color(0xFFE0E0E0) : null,
        gradient: gradientColors != null
            ? LinearGradient(
                colors: gradientColors,
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
            : null,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(2),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.account_circle, color: Colors.grey, size: 40),
          ),
          const SizedBox(width: 15),
          Text(
            name,
            style: TextStyle(
              color: gradientColors != null ? Colors.white : Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Spacer(),
          Text(
            "$rank",
            style: TextStyle(
              color: gradientColors != null ? Colors.white : Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 20),
        ],
      ),
    );
  }
}