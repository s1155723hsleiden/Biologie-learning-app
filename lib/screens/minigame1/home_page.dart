import 'package:flutter/material.dart';
import '../../const.dart';
import '../../services/leaderboard_service.dart';
import '../../services/room_service.dart';
import '../lobby_screen.dart';

class Medicine {
  final String name;
  final String description;
  final String imagePath;
  final String? framePath;
  final String category; // 'Bio', 'Chem', 'Alt'
  final String explanationCorrect;
  final String explanationWrongBio;
  final String explanationWrongChem;
  final String explanationWrongAlt;

  Medicine({
    required this.name,
    required this.description,
    required this.imagePath,
    this.framePath,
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
  List<Medicine> medicines = [];

  final List<Medicine> _easyMedicines = [
    Medicine(
      name: "Ibuprofen",
      description: "Een pilletje uit de fabriek dat goed werkt tegen hoofdpijn of koorts. Je kan het makkelijk bij de drogist halen.",
      imagePath: 'assets/images/minigame1/ibuprofen.png',
      category: 'Chem',
      explanationCorrect: "Ibuprofen wordt beschouwd als een chemisch geneesmiddel omdat het een synthetische verbinding is, ontwikkeld in een laboratorium, en geen natuurlijk product dat direct uit een plant of dier wordt gewonnen.",
      explanationWrongBio: "Omdat dit medicijn uit levende organismen of cellen komt (biotechnologie), hoort het bij biologisch. Een gewone chemische fabriek kan dit complexe eiwit niet zomaar namaken.",
      explanationWrongChem: "Helemaal goed! Ibuprofen is inderdaad chemisch.",
      explanationWrongAlt: "Jammer! Hoewel het uit de natuur komt, is het geen officieel geregistreerd medicijn. Er is geen hard wetenschappelijk bewijs dat dit middel de ziekte echt geneest of remt.",
    ),
    Medicine(
      name: "Ontstekingseiwit-remmers",
      description: "Een eiwit dat in een lab is gemaakt om ernstige reuma te remmen. Het moet via een infuus of prik.",
      imagePath: 'assets/images/minigame1/or.png',
      category: 'Bio',
      explanationCorrect: "Een ontstekingseiwit-remmer wordt een biologisch geneesmiddel (of 'biological') genoemd omdat het niet chemisch geproduceerd is, maar gemaakt wordt met behulp van levende cellen of organismen.",
      explanationWrongBio: "Omdat dit medicijn uit levende organismen of cellen komt (biotechnologie), hoort het bij biologisch.",
      explanationWrongChem: "Dit middel is niet in een gewone fabriek gemaakt door stoffen te mengen, maar geproduceerd door levende cellen.",
      explanationWrongAlt: "Dit is een officieel geregistreerd medicijn dat op een complexe manier wordt gemaakt in een lab, niet een simpel natuurproduct.",
    ),
    Medicine(
      name: "Prednison",
      description: "Een krachtig geneesmiddel dat je hele afweersysteem onderdrukt om een zware aanval van darmontsteking snel te stoppen.",
      imagePath: 'assets/images/minigame1/pred.png',
      category: 'Chem',
      explanationCorrect: "Prednison wordt beschouwd als een chemisch (synthetisch) geneesmiddel omdat het een kunstmatige variant is van het lichaamseigen bijnierschorshormoon cortisol.",
      explanationWrongBio: "Hoewel het een hormoon nabootst, is het via chemische weg in een lab gemaakt, niet door levende cellen.",
      explanationWrongChem: "Prednison is een klassiek voorbeeld van een synthetisch (chemisch) medicijn.",
      explanationWrongAlt: "Dit is een zeer krachtig, wetenschappelijk bewezen medicijn, geen alternatief middel.",
    ),
    Medicine(
      name: "Diclofenac",
      description: "Een pil of gel tegen gewrichtspijn of een dikke enkel. Dit middel is bedacht om heel gericht een ontstekingseiwit (enzym) te blokkeren.",
      imagePath: 'assets/images/minigame1/diclo.png',
      category: 'Chem',
      explanationCorrect: "Diclofenac wordt beschouwd als een chemisch geneesmiddel (synthetisch) omdat het een stof is die volledig in een laboratorium is ontwikkeld en geproduceerd via chemische synthese.",
      explanationWrongBio: "Dit middel wordt chemisch geproduceerd, er komen geen levende cellen aan te pas bij de productie.",
      explanationWrongChem: "Helemaal goed! Diclofenac is inderdaad een chemisch middel.",
      explanationWrongAlt: "Hoewel het breed verkrijgbaar is, is het een geregistreerd geneesmiddel met een chemische basis.",
    ),
    Medicine(
      name: "Kurkuma pillen",
      description: "Een extract uit een plant tegen stijve spieren. De werking is niet wetenschappelijk bewezen.",
      imagePath: 'assets/images/minigame1/kurkuma.png',
      category: 'Alt',
      explanationCorrect: "Kurkuma (geelwortel) wordt vaak als alternatief geneesmiddel gezien. Het wordt in de kruidengeneeskunde gebruikt als een natuurlijk alternatief of aanvulling.",
      explanationWrongBio: "Kurkuma komt direct uit de natuur en wordt niet via biotechnologie in een lab geproduceerd.",
      explanationWrongChem: "Dit is een onbewerkt natuurproduct waarvan de werking niet wetenschappelijk is aangetoond volgens de officiële regels, dus het is geen chemisch medicijn.",
      explanationWrongAlt: "Jammer! Hoewel het uit de natuur komt, is het geen officieel geregistreerd medicijn.",
    ),
  ];

  final List<Medicine> _mediumMedicines = [
    Medicine(
      name: "Methotrexaat",
      description: "Een pil of injectie (klein molecuul) die de snelle celdeling remt en de afweer onderdrukt bij ernstige reuma of darmontstekingen.",
      imagePath: 'assets/images/minigame1/methot.png',
      category: 'Chem',
      explanationCorrect: "Helemaal goed! Methotrexaat is inderdaad een chemisch (synthetisch) geneesmiddel.",
      explanationWrongBio: "Hoewel het heel gericht werkt, is het een klein molecuul dat chemisch wordt gemaakt, niet door levende cellen.",
      explanationWrongChem: "Correct!",
      explanationWrongAlt: "Dit is een krachtig geregistreerd medicijn met een wetenschappelijk bewezen werking.",
    ),
    Medicine(
      name: "Arnica zalf",
      description: "Een zalf op basis van een bergplant die zou helpen bij blauwe plekken en spierpijn. De werking is niet officieel bewezen.",
      imagePath: 'assets/images/minigame1/arnica.png',
      category: 'Alt',
      explanationCorrect: "Arnica is een bekend voorbeeld van een homeopathisch of kruidenmiddel. Omdat de werking niet volgens de officiële regels is aangetoond, is het een alternatief middel.",
      explanationWrongBio: "Omdat dit medicijn uit levende organismen of cellen komt (biotechnologie), hoort het bij biologisch. Een gewone chemische fabriek kan dit complexe eiwit niet zomaar namaken.",
      explanationWrongChem: "Dit middel is niet in een fabriek ontworpen als nieuw molecuul, maar komt rechtstreeks uit de natuur.",
      explanationWrongAlt: "Correct!",
    ),
    Medicine(
      name: "Celecoxib",
      description: "Een moderne pijnstiller in pilvorm met een specifiek ontworpen molecuul dat heel gericht één enzym blokkeert om pijn en zwelling te verminderen.",
      imagePath: 'assets/images/minigame1/celec.png',
      category: 'Chem',
      explanationCorrect: "Helemaal goed! Celecoxib is een 'kleine molecule' die volledig chemisch is ontworpen om heel precies te passen op een enzym.",
      explanationWrongBio: "Hoewel het heel specifiek werkt, is het een chemische stof en geen product van levende cellen.",
      explanationWrongChem: "Correct!",
      explanationWrongAlt: "Dit is een officieel geregistreerd medicijn dat uitgebreid is getest in laboratoria.",
    ),
    Medicine(
      name: "Gedroogd gemberpoeder",
      description: "Gedroogd gemberpoeder van gemberwortel dat gebruikt wordt tegen misselijkheid en gewrichtspijn. Het wordt gezien als een natuurlijk supplement.",
      imagePath: 'assets/images/minigame1/gember.png',
      category: 'Alt',
      explanationCorrect: "Gember is een natuurproduct. In de vorm van supplementen valt het onder de alternatieve middelen omdat de medische werking niet officieel is vastgesteld.",
      explanationWrongBio: "Dit is simpelweg een plantenextract, geen complex eiwit uit een lab.",
      explanationWrongChem: "Dit is een onbewerkt natuurproduct, geen synthetisch medicijn.",
      explanationWrongAlt: "Correct!",
    ),
    Medicine(
      name: "Sulfasalazine",
      description: "Een tablet (molecuul) die al lang wordt gebruikt bij darmontstekingen en in de darm uiteenvalt in twee werkzame stoffen.",
      imagePath: 'assets/images/minigame1/sulfas.png',
      category: 'Chem',
      explanationCorrect: "Sulfasalazine is een traditioneel chemisch medicijn, opgebouwd uit synthetische moleculen.",
      explanationWrongBio: "Dit is een relatief eenvoudig molecuul dat chemisch wordt gemaakt, niet via biotechnologie.",
      explanationWrongChem: "Correct!",
      explanationWrongAlt: "Dit is een officieel geregistreerd medicijn met een bewezen werking bij chronische ziektes.",
    ),
    Medicine(
      name: "Etanercept",
      description: "Dit medicijn tegen rugontstekingen is zo gevoelig dat de moleculen hun vorm verliezen en onbruikbaar worden als ze niet ijskoud worden bewaard.",
      imagePath: 'assets/images/minigame1/recept.png',
      category: 'Bio',
      explanationCorrect: "Dit is een fusie-eiwit. Eiwitten hebben een zeer specifieke 3D-bouw die cruciaal is voor hun werking; bij warmte gaan ze denatureren (kapot). Alleen levende cellen kunnen zulke ingewikkelde vormen 'vouwen'.",
      explanationWrongBio: "Correct!",
      explanationWrongChem: "Dit middel is niet door levende cellen gemaakt en is ook geen onbewezen natuurproduct. Het is in een laboratorium ontworpen en de werking is wetenschappelijk aangetoond.",
      explanationWrongAlt: "Jammer! Hoewel het uit de natuur komt, is het geen officieel geregistreerd medicijn. Er is geen hard wetenschappelijk bewijs dat dit middel de ziekte echt geneest of remt.",
    ),
    Medicine(
      name: "Rituximab",
      description: "Dit medicijn valt heel specifiek de B-cellen van je afweersysteem aan om de ziekte te stoppen. Het wordt geproduceerd met biotechnologie.",
      imagePath: 'assets/images/minigame1/rituximab.png',
      category: 'Bio',
      explanationCorrect: "Rituximab is een monoklonaal antilichaam. Dit zijn complexe biologische medicijnen die heel gericht bepaalde cellen in het lichaam kunnen uitschakelen.",
      explanationWrongBio: "Correct!",
      explanationWrongChem: "Dit is een antilichaam (een eiwit), wat altijd een biologisch medicijn is. Een chemische fabriek kan dit niet maken.",
      explanationWrongAlt: "Dit is een zwaar medicijn dat in het ziekenhuis wordt gegeven, geen onschuldig natuurmiddel.",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _leaderboardService = widget.leaderboardService ?? LeaderboardService();
    _roomService = widget.roomService ?? RoomService();

    // Selecteer medicijnen op basis van moeilijkheidsgraad
    if (widget.difficulty == "Gemiddeld") {
      medicines = List.from(_mediumMedicines);
    } else {
      medicines = List.from(_easyMedicines);
    }

    medicines.shuffle();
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
      await _leaderboardService.saveHighScore(score, game: "Medicijn Match");
    }
  }

  void _finishRoomGame() async {
    if (widget.roomId != null && score > 0) {
      int completedLevel = widget.difficulty == "Makkelijk" ? 1 : 2;
      await _roomService.updateScore(widget.roomId!, score, gameId: 1, level: completedLevel);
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
        _finishRoomGame();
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

  void _goBackToLobby() {
    if (widget.roomId != null) {
      // Navigeer echt terug naar de lobby door de stack op te schonen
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
    if (isFinished) return _buildFinishScreen();

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: secondaryColor,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Image.asset(
          'assets/images/header_logo.png',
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
                                child: _buildMedicineImage(opacity: 1.0),
                              ),
                              childWhenDragging: _buildMedicineImage(opacity: 0.3),
                              child: _buildMedicineImage(opacity: 1.0),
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

  Widget _buildMedicineImage({double opacity = 1.0}) {
    return Opacity(
      opacity: opacity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (currentMedicine.framePath != null)
            Image.asset(currentMedicine.framePath!, height: 120),
          Image.asset(currentMedicine.imagePath, height: 120),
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
                onPressed: _goBackToLobby,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D49A6), // Blue button
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                child: Text(
                  widget.roomId != null ? "Terug naar lobby" : "Terug naar minigames",
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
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
              onPressed: _goBackToLobby,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: Text(
                widget.roomId != null ? "Terug naar lobby" : "Terug naar de minigames",
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
