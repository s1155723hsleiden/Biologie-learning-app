import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../const.dart';
import '../../services/leaderboard_service.dart';
import '../../services/room_service.dart';
import '../lobby_screen.dart';
import 'minigame3_question_screen.dart';

class Minigame3Screen extends StatefulWidget {
  final String difficulty;
  final String? roomId;
  final LeaderboardService? leaderboardService;
  final RoomService? roomService;
  final bool showDistributie;
  final bool showMetabolisme;
  final bool showExcretie;
  final int initialScore;

  const Minigame3Screen({
    super.key,
    required this.difficulty,
    this.roomId,
    this.leaderboardService,
    this.roomService,
    this.showDistributie = false,
    this.showMetabolisme = false,
    this.showExcretie = false,
    this.initialScore = 0,
  });

  @override
  State<Minigame3Screen> createState() => _Minigame3ScreenState();
}

class _Minigame3ScreenState extends State<Minigame3Screen> {
  late final LeaderboardService _leaderboardService;
  late final RoomService _roomService;
  
  bool isPaused = false;
  late int score;
  Stopwatch stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _leaderboardService = widget.leaderboardService ?? LeaderboardService();
    _roomService = widget.roomService ?? RoomService();
    score = widget.initialScore;
    stopwatch.start();
  }

  void _togglePause() {
    setState(() {
      isPaused = !isPaused;
      if (isPaused) {
        stopwatch.stop();
      } else {
        stopwatch.start();
      }
    });
  }

  void _goBackToLobby() {
    if (widget.roomId != null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => RoomLobbyScreen(roomId: widget.roomId!),
        ),
        (route) => route.isFirst,
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: _buildCurrentUI(),
      ),
    );
  }

  Widget _buildCurrentUI() {
    if (widget.showExcretie) {
      return _buildExcretieUI();
    }
    if (widget.showMetabolisme) {
      return _buildMetabolismeUI();
    }
    if (widget.showDistributie) {
      return _buildDistributieUI();
    }
    return _buildAbsorptieUI();
  }

  Widget _buildAbsorptieUI() {
    return Scaffold(
      backgroundColor: const Color(0xFF8B0000),
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: IntestinePainter())),
          Column(
            children: [
              const SizedBox(height: 60),
              const Center(
                child: Text(
                  "Absorbtie",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(color: Colors.black26, offset: Offset(0, 4), blurRadius: 10)],
                  ),
                ),
              ),
              const Center(
                child: Text(
                  "Je bevindt je in de dunne darm.",
                  style: TextStyle(color: Colors.white70, fontSize: 18, fontStyle: FontStyle.italic),
                ),
              ),
              const Spacer(),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 40),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "Je medicijn is opgelost en wordt opgenomen in het bloed",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: _buildGaVerderButton(() {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Minigame3QuestionScreen(
                      initialQuestionIndex: 0,
                      currentScore: score,
                      difficulty: widget.difficulty,
                      roomId: widget.roomId,
                    )),
                  );
                }),
              ),
            ],
          ),
          if (isPaused) _buildPauseMenu(),
        ],
      ),
    );
  }

  Widget _buildDistributieUI() {
    return Scaffold(
      backgroundColor: const Color(0xFF4B0000),
      appBar: _buildAppBar(),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              Center(
                child: Container(
                  width: constraints.maxWidth * 0.6,
                  height: double.infinity,
                  color: const Color(0xFF8B0000),
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: 60),
                  const Center(
                    child: Text(
                      "Distributie",
                      style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const Center(
                    child: Text(
                      "Je bevindt je in de bloedvaten.",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                  const Spacer(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      "Het medicijn reist door je lichaam",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 60),
                    child: _buildGaVerderButton(() {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => Minigame3QuestionScreen(
                          initialQuestionIndex: 3,
                          currentScore: score,
                          difficulty: widget.difficulty,
                          roomId: widget.roomId,
                        )),
                      );
                    }),
                  ),
                ],
              ),
              if (isPaused) _buildPauseMenu(),
            ],
          );
        }
      ),
    );
  }

  Widget _buildMetabolismeUI() {
    return Scaffold(
      backgroundColor: const Color(0xFF3B0000),
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: LiverPainter())),
          Column(
            children: [
              const SizedBox(height: 60),
              const Center(
                child: Text(
                  "Metabolisme",
                  style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                ),
              ),
              const Center(
                child: Text(
                  "Je bevindt je in de lever.",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Het medicijn wordt afgebroken",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: _buildGaVerderButton(() {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Minigame3QuestionScreen(
                      initialQuestionIndex: 6,
                      currentScore: score,
                      difficulty: widget.difficulty,
                      roomId: widget.roomId,
                    )),
                  );
                }),
              ),
            ],
          ),
          if (isPaused) _buildPauseMenu(),
        ],
      ),
    );
  }

  Widget _buildExcretieUI() {
    return Scaffold(
      backgroundColor: const Color(0xFF2B0000), 
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: KidneyPainter())),
          Column(
            children: [
              const SizedBox(height: 60),
              const Center(
                child: Text(
                  "Excretie",
                  style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold),
                ),
              ),
              const Center(
                child: Text(
                  "Je bevindt je in de nieren.",
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
              const Spacer(),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  "Het medicijn verlaat het lichaam",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 60),
                child: _buildGaVerderButton(() {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => Minigame3QuestionScreen(
                      initialQuestionIndex: 9,
                      currentScore: score,
                      difficulty: widget.difficulty,
                      roomId: widget.roomId,
                    )),
                  );
                }),
              ),
            ],
          ),
          if (isPaused) _buildPauseMenu(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: secondaryColor,
      elevation: 0,
      centerTitle: true,
      automaticallyImplyLeading: false,
      title: Image.asset('assets/images/header_logo.png', height: 40),
      actions: [
        IconButton(
          icon: const Icon(Icons.pause, size: 35, color: Colors.white),
          onPressed: _togglePause,
        ),
        const SizedBox(width: 10),
      ],
    );
  }

  Widget _buildGaVerderButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 260,
        height: 70,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B0000), Color(0xFF4B0000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10, offset: const Offset(0, 5)),
          ],
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: const Center(
          child: Text(
            "Ga verder",
            style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildPauseMenu() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFF1D49A6), width: 5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Pauzemenu", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black)),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _togglePause,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF56BC48),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Ga verder", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: _goBackToLobby,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D49A6),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: Text(
                  widget.roomId != null ? "Terug naar lobby" : "Terug naar minigames",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IntestinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF660000)..style = PaintingStyle.fill;
    final pathLeft = Path();
    pathLeft.moveTo(0, 0);
    for (double i = 0; i <= size.height; i += 60) {
      pathLeft.quadraticBezierTo(50, i + 30, 0, i + 60);
    }
    canvas.drawPath(pathLeft, paint);
    final pathRight = Path();
    pathRight.moveTo(size.width, 0);
    for (double i = 0; i <= size.height; i += 60) {
      pathRight.quadraticBezierTo(size.width - 50, i + 30, size.width, i + 60);
    }
    canvas.drawPath(pathRight, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class LiverPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF2B0000)..style = PaintingStyle.fill;
    final path = Path();
    path.moveTo(size.width * 0.1, size.height * 0.4);
    path.quadraticBezierTo(size.width * 0.5, size.height * 0.2, size.width * 0.9, size.height * 0.4);
    path.quadraticBezierTo(size.width, size.height * 0.6, size.width * 0.8, size.height * 0.8);
    path.quadraticBezierTo(size.width * 0.4, size.height * 0.9, size.width * 0.1, size.height * 0.7);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class KidneyPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF1B0000)..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.28, size.height * 0.45),
        width: size.width * 0.38,
        height: size.height * 0.32,
      ),
      paint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.72, size.height * 0.55),
        width: size.width * 0.38,
        height: size.height * 0.32,
      ),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
