import 'package:cloud_firestore/cloud_firestore.dart' show QueryDocumentSnapshot, QuerySnapshot;
import 'package:flutter/material.dart';
import '../services/leaderboard_service.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: LeaderboardService().getTopScores(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Fout bij laden: ${snapshot.error}"));
        }

        final docs = snapshot.data?.docs ?? [];
        final top3 = docs.take(16).toList();

        return Column(
          children: [
            // Het podium (Top 3)
            _buildPodium(top3),

            // De rest van de lijst
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final rank = index + 1;

                  // Haal de opgeslagen photoId op (uit LoginScreen), fallback naar 1
                  final int photoId = data['photoId'] ?? (rank % 16) + 1;

                  // Kleurverloop voor de top 3
                  List<Color>? gradient;
                  if (rank == 1) gradient = const [Color(0xFFFDBB2D), Color(0xFFB21F1F)];
                  if (rank == 2) gradient = const [Color(0xFFBDC3C7), Color(0xFF2C3E50)];
                  if (rank == 3) gradient = const [Color(0xFF804A00), Color(0xFF3B240B)];

                  return _buildLeaderboardItem(
                    rank,
                    data['username'] ?? "Onbekend",
                    data['score'] ?? 0,
                    gradient,
                    photoId, // Geef de photoId mee
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPodium(List<QueryDocumentSnapshot> top3) {
    Map<String, dynamic>? first, second, third;
    if (top3.isNotEmpty) first = top3[0].data() as Map<String, dynamic>;
    if (top3.length > 1) second = top3[1].data() as Map<String, dynamic>;
    if (top3.length > 2) third = top3[2].data() as Map<String, dynamic>;

    return Container(
      height: 250,
      width: double.infinity,
      color: const Color(0xFF4A89F3),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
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
              // Nummer 2
              _podiumPillar(
                height: 100,
                rank: "2",
                label: second?['score']?.toString() ?? "-",
                name: second?['username'] ?? "",
                // DEZELFDE SOM: (2 % 4) + 1
                photoId: second?['photoId'] ?? (2 % 16) + 1,
              ),
              const SizedBox(width: 10),
              // Nummer 1
              _podiumPillar(
                height: 140,
                rank: "1",
                label: first?['score']?.toString() ?? "-",
                name: first?['username'] ?? "",
                hasCrown: true,
                // DEZELFDE SOM: (1 % 4) + 1
                photoId: first?['photoId'] ?? (1 % 16) + 1,
              ),
              const SizedBox(width: 10),
              // Nummer 3
              _podiumPillar(
                height: 80,
                rank: "3",
                label: third?['score']?.toString() ?? "-",
                name: third?['username'] ?? "",
                // DEZELFDE SOM: (3 % 4) + 1
                photoId: third?['photoId'] ?? (3 % 16) + 1,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _podiumPillar({
    required double height,
    required String rank,
    required String label,
    required String name,
    required int photoId, // photoId is nu verplicht
    bool hasCrown = false,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if (hasCrown)
          const Icon(Icons.workspace_premium, color: Colors.orange, size: 30),
        CircleAvatar(
          radius: 20,
          backgroundColor: Colors.transparent,
          backgroundImage: AssetImage('lib/images/profile$photoId.png'),
        ),
        Text(
          name,
          style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
        ),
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
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLeaderboardItem(int rank, String name, int score, List<Color>? gradientColors, int photoId) {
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
          Padding(
            padding: const EdgeInsets.only(left: 5.0),
            child: CircleAvatar(
              radius: 22,
              backgroundColor: Colors.transparent,
              backgroundImage: AssetImage('lib/images/profile$photoId.png'),
            ),
          ),
          const SizedBox(width: 15), // Afstand tussen foto en naam
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: gradientColors != null ? Colors.white : Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  "Score: $score",
                  style: TextStyle(
                    color: gradientColors != null ? Colors.white70 : Colors.black54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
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