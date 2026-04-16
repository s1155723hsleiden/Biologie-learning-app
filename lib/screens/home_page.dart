import 'package:flutter/material.dart';
import '../const.dart';
import '../services/leaderboard_service.dart';
import '../services/room_service.dart';

class Medicine {
  final String name;
  final String description;
  final String imagePath;
  final String category; // 'Bio', 'Chem', 'Alt'
  final String explanationCorrect;
  final String explanationWrongBio;
  final String explanationWrongChem;
  final String explanationWrongAlt;

  Medicine({
    required this.name,
    required this.description,
    required this.imagePath,
    required this.category,
    required this.explanationCorrect,
    required this.explanationWrongBio,
    required this.explanationWrongChem,
    required this.explanationWrongAlt,
  });
}

class HomePage extends StatefulWidget {
  final String difficulty;
  final String? roomId;
  final LeaderboardService? leaderboardService;
  final RoomService? roomService;

  const HomePage({
    super.key,
    required this.difficulty,
    this.roomId,
    this.leaderboardService,
    this.roomService,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LeaderboardService _leaderboardService;
  late final RoomService _roomService;
  
  int score = 0;
  int currentMedicineIndex = 0;
  bool showResult = false;
  bool isCorrect = false;
  bool isFinished = false;
  bool isPaused = false;
  String currentExplanation = "";

  late Medicine currentMedicine;
  Stopwatch stopwatch = Stopwatch();

  final List<Medicine> medicines = [
    Medicine(
      name: "Ibuprofen",
      description: "Een pilletje uit de fabriek dat goed werkt tegen hoofdpijn of koorts. Je kan het makkelijk bij de drogist halen.",
      imagePath: 'lib/images/img_4.png',
      category: 'Chem',
      explanationCorrect: "Ibuprofen wordt beschouwd als een chemisch geneesmiddel omdat het een synthetische verbinding is, ontwikkeld in een laboratorium, en geen natuurlijk product dat direct uit een plant of dier wordt gewonnen.",
      explanationWrongBio: "Omdat dit medicijn uit levende organismen of cellen komt (biotechnologie), hoort het bij biologisch. Een gewone chemische fabriek kan dit complexe eiwit niet zomaar namaken.",
      explanationWrongChem: "Helemaal goed! Ibuprofen is inderdaad chemisch.", 
      explanationWrongAlt: "Jammer! Hoewel het uit de natuur komt, is het geen officieel geregistreerd medicijn. Er is geen hard wetenschappelijk bewijs dat dit middel de ziekte echt geneest of remt.",
    ),
    Medicine(
      name: "Ontstekingseiwit-remmers",
      description: "Een eiwit dat in een lab is gemaakt om ernstige reuma te remmen. Het moet via een infuus of prik.",
      imagePath: 'lib/images/or.png',
      category: 'Bio',
      explanationCorrect: "Een ontstekingseiwit-remmer wordt een biologisch geneesmiddel (of 'biological') genoemd omdat het niet chemisch geproduceerd is, maar gemaakt wordt met behulp van levende cellen of organismen.",
      explanationWrongBio: "Omdat dit medicijn uit levende organismen of cellen komt (biotechnologie), hoort het bij biologisch.",
      explanationWrongChem: "Dit middel is niet in een gewone fabriek gemaakt door stoffen te mengen, maar geproduceerd door levende cellen. Daarom is het biologisch.",
      explanationWrongAlt: "Dit is een officieel geregistreerd medicijn dat op een complexe manier wordt gemaakt in een lab, niet een simpel natuurproduct.",
    ),
    Medicine(
      name: "Prednison",
      description: "Een krachtig geneesmiddel dat je hele afweersysteem onderdrukt om een zware aanval van darmontsteking snel te stoppen.",
      imagePath: 'lib/images/pred.png',
      category: 'Chem',
      explanationCorrect: "Prednison wordt beschouwd als een chemisch (synthetisch) geneesmiddel omdat het een kunstmatige variant is van het lichaamseigen bijnierschorshormoon cortisol.",
      explanationWrongBio: "Hoewel het een hormoon nabootst, is het via chemische weg in een lab gemaakt, niet door levende cellen.",
      explanationWrongChem: "Prednison is een klassiek voorbeeld van een synthetisch (chemisch) medicijn.",
      explanationWrongAlt: "Dit is een zeer krachtig, wetenschappelijk bewezen medicijn, geen alternatief middel.",
    ),
    Medicine(
      name: "Diclofenac",
      description: "Een pil of gel tegen gewrichtspijn of een dikke enkel. Dit middel is bedacht om heel gericht een ontstekingseiwit (enzym) te blokkeren.",
      imagePath: 'lib/images/diclo.png',
      category: 'Chem',
      explanationCorrect: "Diclofenac wordt beschouwd als een chemisch geneesmiddel (synthetisch) omdat het een stof is die volledig in een laboratorium is ontwikkeld en geproduceerd via chemische synthese.",
      explanationWrongBio: "Dit middel wordt chemisch geproduceerd, er komen geen levende cellen aan te pas bij de productie.",
      explanationWrongChem: "Helemaal goed! Diclofenac is inderdaad een chemisch middel.",
      explanationWrongAlt: "Hoewel het breed verkrijgbaar is, is het een geregistreerd geneesmiddel met een chemische basis.",
    ),
    Medicine(
      name: "Kurkuma pillen",
      description: "Een extract uit een plant tegen stijve spieren. De werking is niet wetenschappelijk bewezen.",
      imagePath: 'lib/images/kurkuma.png',
      category: 'Alt',
      explanationCorrect: "Kurkuma (geelwortel) wordt vaak als alternatief geneesmiddel gezien. Het wordt in de kruidengeneeskunde gebruikt als een natuurlijk alternatief of aanvulling.",
      explanationWrongBio: "Kurkuma komt direct uit de natuur en wordt niet via biotechnologie in een lab geproduceerd.",
      explanationWrongChem: "Dit is een onbewerkt natuurproduct waarvan de werking niet wetenschappelijk is aangetoond volgens de officiële regels, dus het is geen chemisch medicijn.",
      explanationWrongAlt: "Jammer! Hoewel het uit de natuur komt, is het geen officieel geregistreerd medicijn.",
    ),
  ];

  @override
  void initState() {
    super.initState();
    medicines.shuffle(); // Randomize de volgorde van de medicijnen
    _leaderboardService = widget.leaderboardService ?? LeaderboardService();
    _roomService = widget.roomService ?? RoomService();
    currentMedicine = medicines[currentMedicineIndex];
    stopwatch.start();
  }

  void _handleChoice(String choice) {
    stopwatch.stop();
    setState(() {
      showResult = true;
      isCorrect = choice == currentMedicine.category;

      if (isCorrect) {
        int timeTaken = stopwatch.elapsedMilliseconds;
        int speedBonus = (1000 - (timeTaken / 10).clamp(0, 1000)).toInt();
        score += 500 + speedBonus;
        currentExplanation = currentMedicine.explanationCorrect;
      } else {
        score = (score - 250).clamp(0, 999999);
        if (choice == 'Bio') currentExplanation = currentMedicine.explanationWrongBio;
        if (choice == 'Chem') currentExplanation = currentMedicine.explanationWrongChem;
        if (choice == 'Alt') currentExplanation = currentMedicine.explanationWrongAlt;
      }
    });
    
    _saveProgress();
  }

  void _saveProgress() async {
    if (score > 0) {
      await _leaderboardService.saveHighScore(score);
      if (widget.roomId != null) {
        await _roomService.updateScore(widget.roomId!, score);
      }
    }
  }

  void _nextQuestion() {
    setState(() {
      if (currentMedicineIndex < medicines.length - 1) {
        currentMedicineIndex++;
        currentMedicine = medicines[currentMedicineIndex];
        showResult = false;
        stopwatch.reset();
        stopwatch.start();
      } else {
        isFinished = true;
      }
    });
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

  @override
  Widget build(BuildContext context) {
    if (isFinished) return _buildFinishScreen();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Image.asset(
          'lib/images/img_1.png',
          height: 40,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.pause, size: 35, color: Colors.white),
            onPressed: _togglePause,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              // Drop Target: Biologisch
              Center(
                child: DragTarget<String>(
                  builder: (context, candidateData, rejectedData) =>
                      _buildBioHeader(isHighlighted: candidateData.isNotEmpty),
                  onAcceptWithDetails: (data) => _handleChoice('Bio'),
                ),
              ),

              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Drop Target: Chemisch (Left)
                    Positioned(
                      left: 0,
                      child: DragTarget<String>(
                        builder: (context, candidateData, rejectedData) => _buildChemSide(isHighlighted: candidateData.isNotEmpty),
                        onAcceptWithDetails: (data) => _handleChoice('Chem'),
                      ),
                    ),

                    // Drop Target: Alternatief (Right)
                    Positioned(
                      right: 0,
                      child: DragTarget<String>(
                        builder: (context, candidateData, rejectedData) => _buildAltSide(isHighlighted: candidateData.isNotEmpty),
                        onAcceptWithDetails: (data) => _handleChoice('Alt'),
                      ),
                    ),

                    if (!showResult && !isPaused)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Draggable<String>(
                              data: currentMedicine.name,
                              feedback: Material(
                                color: Colors.transparent,
                                child: Image.asset(currentMedicine.imagePath, height: 120),
                              ),
                              childWhenDragging: Opacity(
                                opacity: 0.3,
                                child: Image.asset(currentMedicine.imagePath, height: 120),
                              ),
                              child: Image.asset(currentMedicine.imagePath, height: 120),
                            ),
                            const SizedBox(height: 20),
                            _buildInfoCard(),
                            const SizedBox(height: 10), 
                          ],
                        ),
                      ),
                  ],
                ),
              ),

              if (showResult)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _buildResultBox(),
                )
              else
                const SizedBox(height: 20),

              const SizedBox(height: 10),
            ],
          ),

          // Pause Menu Overlay
          if (isPaused) _buildPauseMenu(),
        ],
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
            border: Border.all(color: const Color(0xFF1D49A6), width: 5), // Blue border
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Pauzemenu",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _togglePause,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF56BC48), // Green button
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Ga verder",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D49A6), // Blue button
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: const Text(
                  "Terug naar minigames",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF81D475), width: 2),
      ),
      child: Column(
        children: [
          Text(
            currentMedicine.name,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 10),
          Text(
            currentMedicine.description,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 13, height: 1.3),
          ),
        ],
      ),
    );
  }

  Widget _buildResultBox() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isCorrect ? const Color(0xFF81D475) : Colors.red, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            isCorrect ? "Helemaal goed! Maar waarom?" : "Dat is helaas fout!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isCorrect ? const Color(0xFF4C8C4A) : Colors.red,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            currentExplanation,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: isCorrect ? _nextQuestion : () => setState(() => showResult = false),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF56BC48),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
            child: Text(
              isCorrect ? (currentMedicineIndex < medicines.length - 1 ? "Volgende" : "Finish") : "Probeer opnieuw",
              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishScreen() {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.stars, color: Colors.orange, size: 100),
            const SizedBox(height: 20),
            const Text(
              "Gefeliciteerd!",
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: headingColor),
            ),
            const SizedBox(height: 10),
            Text(
              "Je hebt het level gehaald\nmet $score punten!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: headingColor),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text(
                "Terug naar de minigames",
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBioHeader({bool isHighlighted = false}) {
    return Container(
      width: 280,
      height: 65,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFA1E495) : const Color(0xFF81D475),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: Text(
          "Biologisch",
          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildChemSide({bool isHighlighted = false}) {
    return Container(
      width: 65,
      height: 280,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFF5F9DF8) : const Color(0xFF3F7DE8),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 3,
          child: Text(
            "Chemisch",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
      ),
    );
  }

  Widget _buildAltSide({bool isHighlighted = false}) {
    return Container(
      width: 65,
      height: 280,
      decoration: BoxDecoration(
        color: isHighlighted ? const Color(0xFFF895AD) : const Color(0xFFE8758D),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(30),
          bottomLeft: Radius.circular(30),
        ),
      ),
      child: const Center(
        child: RotatedBox(
          quarterTurns: 1,
          child: Text(
            "Alternatief",
            style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
          ),
        ),
      ),
    );
  }
}
