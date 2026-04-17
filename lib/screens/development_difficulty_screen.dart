import 'package:flutter/material.dart';
import '../const.dart';
import 'development_game_screen.dart';

class DevelopmentDifficultyScreen extends StatefulWidget {
  final int gameId;
  final String? roomId;

  const DevelopmentDifficultyScreen({super.key, required this.gameId, this.roomId});

  @override
  State<DevelopmentDifficultyScreen> createState() => _DevelopmentDifficultyScreenState();
}

class _DevelopmentDifficultyScreenState extends State<DevelopmentDifficultyScreen> {
  int selectedLevel = 1;

  void _startGame() {
    if (selectedLevel == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DevelopmentGameScreen(
            difficulty: "Makkelijk",
            roomId: widget.roomId,
          ),
        ),
      );
    } else {
      // Level 2 nog te implementeren of zelfde scherm met andere data
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Level 2 komt binnenkort!")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/images/img_1.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Notebook Header
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              color: Color(0xFFF0F0F0),
            ),
            child: Stack(
              children: [
                Column(
                  children: [
                    _buildNotebookLine("Tijdens deze minigame gaan we het hebben"),
                    _buildNotebookLine("over het ontwikkelingsproces van een"),
                    _buildNotebookLine("geneesmiddel, dit gebeurt erg zorgvuldig!"),
                    _buildNotebookLine("Veel succes!"),
                    const SizedBox(height: 10),
                  ],
                ),
                // Red vertical line
                Positioned(
                  left: 40,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 2,
                    color: Colors.red.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
          
          // Zigzag / Torn paper effect
          Container(
            height: 20,
            width: double.infinity,
            color: const Color(0xFFF0F0F0),
            child: CustomPaint(
              painter: ZigZagPainter(),
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  
                  // Level Selection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _levelButton(1, 'assets/images/img_2.png'),
                      const SizedBox(width: 20),
                      _levelButton(2, 'assets/images/img_3.png'),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Start Game Button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 50),
                    child: ElevatedButton(
                      onPressed: _startGame,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00C853),
                        minimumSize: const Size(double.infinity, 60),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        "Start Game",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 28,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 60),

                  // Extra Explanation Section
                  const Text(
                    "Nog extra uitleg nodig?",
                    style: TextStyle(
                      fontSize: 20,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () {
                      // Extra uitleg actie
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00C853),
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                      elevation: 5,
                    ),
                    child: const Text(
                      "Klik hier!",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotebookLine(String text) {
    return Container(
      width: double.infinity,
      height: 45,
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Color(0xFF1D49A6), width: 2),
        ),
      ),
      padding: const EdgeInsets.only(left: 50, bottom: 5),
      alignment: Alignment.bottomLeft,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _levelButton(int level, String imagePath) {
    bool isSelected = selectedLevel == level;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedLevel = level;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : primaryColor.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  )
                ]
              : null,
        ),
        child: Row(
          children: [
            Text(
              "Level $level",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Image.asset(
              imagePath,
              height: 25,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

class ZigZagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    Path path = Path();
    path.moveTo(0, size.height);
    
    double x = 0;
    double y = size.height;
    double step = 20;
    
    while (x < size.width) {
      x += step;
      y = (y == size.height) ? 0 : size.height;
      path.lineTo(x, y);
    }
    
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
