import 'package:cloud_firestore/cloud_firestore.dart' show QueryDocumentSnapshot, QuerySnapshot;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/leaderboard_service.dart';
import '../services/room_service.dart';
import '../const.dart';
import 'join_room_screen.dart';
import 'lobby_screen.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  bool _isGlobal = true;
  String _selectedGame = 'Algemeen'; // 'Algemeen', 'Medicijn Match', 'Ontwikkeling', 'Route'

  // Haal de Room ID op via een Future, zodat we altijd de actuele data hebben
  Future<String?> _getRoomId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('current_room_id');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getRoomId(),
      builder: (context, snapshot) {
        final currentRoomId = snapshot.data;

        return Column(
          children: [
            // Toggle tussen Globaal en Kamer
            Container(
              color: secondaryColor,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text("Globaal")),
                          selected: _isGlobal,
                          onSelected: (selected) {
                            setState(() => _isGlobal = true);
                          },
                          selectedColor: primaryColor,
                          labelStyle: TextStyle(color: _isGlobal ? Colors.white : Colors.black),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text("Mijn Room")),
                          selected: !_isGlobal,
                          onSelected: (selected) {
                            setState(() => _isGlobal = false);
                          },
                          selectedColor: primaryColor,
                          labelStyle: TextStyle(color: !_isGlobal ? Colors.white : Colors.black),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Game Filter
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _gameFilterChip("Algemeen"),
                        const SizedBox(width: 8),
                        _gameFilterChip("Medicijn Match"),
                        const SizedBox(width: 8),
                        _gameFilterChip("Ontwikkeling"),
                        const SizedBox(width: 8),
                        _gameFilterChip("Route"),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (!_isGlobal && currentRoomId != null)
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.black12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.meeting_room, size: 16, color: headingColor),
                    const SizedBox(width: 8),
                    Text(
                      "Room Code: $currentRoomId",
                      style: const TextStyle(fontWeight: FontWeight.bold, color: headingColor),
                    ),
                    const SizedBox(width: 15),
                    TextButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RoomLobbyScreen(roomId: currentRoomId),
                          ),
                        );
                      },
                      icon: const Icon(Icons.arrow_forward, size: 16, color: primaryColor),
                      label: const Text(
                        "Naar Lobby",
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

            Expanded(
              child: _isGlobal
                  ? _buildLeaderboardStream(LeaderboardService().getTopScores(game: _selectedGame))
                  : (currentRoomId != null
                      ? _buildLeaderboardStream(RoomService().playersStream(currentRoomId))
                      : _buildJoinRoomState()),
            ),
          ],
        );
      },
    );
  }

  Widget _gameFilterChip(String game) {
    final isSelected = _selectedGame == game;
    return ChoiceChip(
      label: Text(game, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _selectedGame = game);
      },
      selectedColor: highlightColor,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(color: isSelected ? Colors.black : Colors.black54),
    );
  }

  Widget _buildLeaderboardStream(Stream<QuerySnapshot> stream) {
    return StreamBuilder<QuerySnapshot>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Fout bij laden: ${snapshot.error}"));
        }

        final docs = snapshot.data?.docs ?? [];
        
        if (docs.isEmpty && !_isGlobal) {
          return const Center(
            child: Text(
              "Nog geen scores in deze kamer.",
              style: TextStyle(color: headingColor),
            ),
          );
        }

        final top3 = docs.take(3).toList();

        return Column(
          children: [
            _buildPodium(top3),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                itemCount: docs.length,
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final rank = index + 1;
                  final int photoId = data['photoId'] ?? (rank % 32) + 1;

                  List<Color>? gradient;
                  if (rank == 1) gradient = const [Color(0xFFFDBB2D), Color(0xFFB21F1F)];
                  if (rank == 2) gradient = const [Color(0xFFBDC3C7), Color(0xFF2C3E50)];
                  if (rank == 3) gradient = const [Color(0xFF804A00), Color(0xFF3B240B)];

                  // Score bepalen op basis van geselecteerde game
                  int displayScore = _getRawScore(data);

                  return _buildLeaderboardItem(
                    rank,
                    data['username'] ?? data['nickname'] ?? "Onbekend",
                    displayScore,
                    gradient,
                    photoId,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  int _getRawScore(Map<String, dynamic> data) {
    if (_selectedGame == 'Algemeen') {
      return data['score'] ?? 0;
    } else {
      final scores = data['scores'];
      if (scores != null && scores is Map) {
        return scores[_selectedGame] ?? 0;
      }
      return 0;
    }
  }

  Widget _buildJoinRoomState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "Je zit momenteel niet in een kamer.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: headingColor),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const JoinRoomScreen()),
              );
              // Forceer een rebuild na terugkomst zodat de nieuwe kamer-ID wordt opgehaald
              setState(() {});
            },
            icon: const Icon(Icons.add),
            label: const Text("Join een Room"),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ],
      ),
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
              if (second != null) ...[
                _podiumPillar(
                  height: 100,
                  rank: "2",
                  label: _getDisplayScore(second),
                  name: second['username'] ?? second['nickname'] ?? "",
                  photoId: second['photoId'] ?? (2 % 32) + 1,
                ),
                const SizedBox(width: 10),
              ],
              if (first != null)
                _podiumPillar(
                  height: 140,
                  rank: "1",
                  label: _getDisplayScore(first),
                  name: first['username'] ?? first['nickname'] ?? "",
                  hasCrown: true,
                  photoId: first['photoId'] ?? (1 % 32) + 1,
                ),
              if (third != null) ...[
                const SizedBox(width: 10),
                _podiumPillar(
                  height: 80,
                  rank: "3",
                  label: _getDisplayScore(third),
                  name: third['username'] ?? third['nickname'] ?? "",
                  photoId: third['photoId'] ?? (3 % 32) + 1,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  String _getDisplayScore(Map<String, dynamic> data) {
    return _getRawScore(data).toString();
  }

  Widget _podiumPillar({
    required double height,
    required String rank,
    required String label,
    required String name,
    required int photoId,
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
          backgroundImage: AssetImage('assets/images/profiel/profile$photoId.png'),
        ),
        SizedBox(
          width: 70,
          child: Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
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
              backgroundImage: AssetImage('assets/images/profiel/profile$photoId.png'),
            ),
          ),
          const SizedBox(width: 15),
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
