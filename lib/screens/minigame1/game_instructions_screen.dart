import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../const.dart';
import 'home_page.dart';

class GameInstructionsScreen extends StatelessWidget {
  final String difficulty;
  final int gameId;
  final String? roomId;

  const GameInstructionsScreen({
    super.key,
    required this.difficulty,
    required this.gameId,
    this.roomId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Image.asset(
          'assets/images/header_logo.png',
          height: 40,
        ),
      ),
      body: Column(
        children: [
          _buildBioHeader(),
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  child: _buildChemSide(),
                ),
                Positioned(
                  right: 0,
                  child: _buildAltSide(),
                ),
                Center(
                  child: Image.asset(
                    'assets/images/pill.png',
                    height: 110,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                const Text(
                  "In deze game ontdek je of een ontstekingsremmer uit een reageerbuis, een levende cel of direct uit de natuur komt.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.black87),
                ),
                const SizedBox(height: 15),
                const Text(
                  "Gebruik je biologische kennis over afweer en biotechnologie om elk middel naar de juiste categorie te swipen voordat de tijd op is!",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => HomePage(
                          difficulty: difficulty,
                          roomId: roomId,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: secondaryColor,
                    padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Begin!",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildBioHeader() {
    return Container(
      width: 280,
      height: 65,
      decoration: const BoxDecoration(
        color: Color(0xFF81D475),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: Text(
          "Biologisch",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildChemSide() {
    return Container(
      width: 65,
      height: 280,
      decoration: const BoxDecoration(
        color: Color(0xFF3F7DE8),
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            "Chemisch",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAltSide() {
    return Container(
      width: 65,
      height: 280,
      decoration: const BoxDecoration(
        color: Color(0xFFE8758D),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 1,
          child: Text(
            "Alternatief",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
