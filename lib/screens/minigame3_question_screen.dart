import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../const.dart';
import 'minigame3_screen.dart';

class QuestionData {
  final String question;
  final List<AnswerData> answers;

  QuestionData({required this.question, required this.answers});
}

class AnswerData {
  final String text;
  final bool isCorrect;
  final String feedbackTitle;
  final String feedbackBody;
  final String feedbackSub;

  AnswerData({
    required this.text,
    required this.isCorrect,
    required this.feedbackTitle,
    required this.feedbackBody,
    required this.feedbackSub,
  });
}

class Minigame3QuestionScreen extends StatefulWidget {
  final int initialQuestionIndex;
  final int currentScore;
  final String difficulty;
  
  const Minigame3QuestionScreen({
    super.key, 
    this.initialQuestionIndex = 0,
    this.currentScore = 0,
    this.difficulty = "Makkelijk",
  });

  @override
  State<Minigame3QuestionScreen> createState() => _Minigame3QuestionScreenState();
}

class _Minigame3QuestionScreenState extends State<Minigame3QuestionScreen> {
  late int _currentQuestionIndex;
  late int _score;
  bool _showFeedback = false;
  bool _isFinished = false;
  AnswerData? _selectedAnswer;
  final Stopwatch _stopwatch = Stopwatch();
  late List<QuestionData> _activeQuestions;

  @override
  void initState() {
    super.initState();
    _currentQuestionIndex = widget.initialQuestionIndex;
    _score = widget.currentScore;
    _activeQuestions = widget.difficulty == "Gemiddeld" ? _questionsLevel2 : _questionsLevel1;
    _stopwatch.start();
  }

  final List<QuestionData> _questionsLevel1 = [
    // ABSORPTIE (0-2)
    QuestionData(
      question: "Waar wordt een medicijn meestal opgenomen in het bloed?",
      answers: [
        AnswerData(
          text: "Maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag breekt voedsel af, maar opname in het bloed gebeurt vooral in de dunne darm.",
          feedbackSub: "Het medicijn blijft hier hangen...",
        ),
        AnswerData(
          text: "Dunne darm",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De dunne darm heeft een groot oppervlak en neemt het medicijn op in het bloed.",
          feedbackSub: "Het medicijn stroomt het bloed in...",
        ),
        AnswerData(
          text: "Lever",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever breekt stoffen af, maar opname gebeurt eerder.",
          feedbackSub: "Je zit nog niet op de juiste plek...",
        ),
      ],
    ),
    QuestionData(
      question: "Wat moet eerst gebeuren voordat een medicijn wordt opgenomen?",
      answers: [
        AnswerData(
          text: "Naar hersenen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn kan pas naar de hersenen nadat het is opgenomen in het bloed.",
          feedbackSub: "That duurt nog even...",
        ),
        AnswerData(
          text: "Afbreken",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het afbreken van een medicijn gebeurt vaak pas in de lever, nadat het is opgenomen.",
          feedbackSub: "Dit is niet de eerste stap...",
        ),
        AnswerData(
          text: "Oplossen",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Een medicijn moet eerst volledig zijn opgelost voordat het door de darmwand kan.",
          feedbackSub: "Nu kan het worden opgenomen!",
        ),
      ],
    ),
    QuestionData(
      question: "Welke manier van toedienen werkt het snelst?",
      answers: [
        AnswerData(
          text: "Injectie",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Bij een injectie komt het medicijn direct in de bloedbaan, zonder eerst opgenomen te worden. Daardoor werkt het sneller.",
          feedbackSub: "Het medicijn schiet direct het lichaam in...",
        ),
        AnswerData(
          text: "Via de mond",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Een medicijn via de mond moet eerst oplossen en door de darmwand worden opgenomen, dit kost tijd.",
          feedbackSub: "Het medicijn volgt een langere route...",
        ),
        AnswerData(
          text: "Capsule",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Een capsule moet net als een pil eerst oplossen voordat opname kan plaatsvinden.",
          feedbackSub: "Het medicijn vertraagt...",
        ),
      ],
    ),
    // DISTRIBUTIE (3-5)
    QuestionData(
      question: "Hoe wordt een medicijn vervoerd?",
      answers: [
        AnswerData(
          text: "Bloed",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het bloed stroomt door het hele lichaam en vervoert het medicijn naar verschillende organen en weefsels.",
          feedbackSub: "Het medicijn beweegt door de bloedvaten...",
        ),
        AnswerData(
          text: "Zenuwen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Zenuwen sturen signalen, maar vervoeren geen stoffen zoals medicijnen.",
          feedbackSub: "Het medicijn kan hier niet verder...",
        ),
        AnswerData(
          text: "Spieren",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Spieren zorgen voor beweging van het lichaam, niet voor transport van stoffen.",
          feedbackSub: "Dit pad loopt dood...",
        ),
      ],
    ),
    QuestionData(
      question: "Komt elk medicijn overal?",
      answers: [
        AnswerData(
          text: "Ja",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Sommige delen van het lichaam hebben barrières die medicijnen tegenhouden.",
          feedbackSub: "Het medicijn wordt tegengehouden...",
        ),
        AnswerData(
          text: "Alleen maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn verlaat de maag na opname en gaat verder via het bloed.",
          feedbackSub: "Je zit nog in een eerdere fase...",
        ),
        AnswerData(
          text: "Nee",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Niet elk medicijn kan overal komen. Sommige plekken zijn moeilijk bereikbaar of afgesloten.",
          feedbackSub: "Je kiest de juiste route door het lichaam...",
        ),
      ],
    ),
    QuestionData(
      question: "Waar moet een medicijn tegen hoofdpijn werken?",
      answers: [
        AnswerData(
          text: "Nieren",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De nieren verwijderen het medicijn uit het lichaam, maar zorgen niet voor de werking.",
          feedbackSub: "Je bent te ver in het proces...",
        ),
        AnswerData(
          text: "Hersenen",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Hoofdpijn ontstaat in de hersenen, dus het medicijn moet daar terechtkomen om effect te hebben.",
          feedbackSub: "Het medicijn bereikt zijn doelwit...",
        ),
        AnswerData(
          text: "Maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag is alleen betrokken bij opname, niet bij de werking van het medicijn.",
          feedbackSub: "Het medicijn zit nog niet op de juiste plek...",
        ),
      ],
    ),
    // METABOLISME (6-8)
    QuestionData(
      question: "Waar wordt een medicijn afgebroken?",
      answers: [
        AnswerData(
          text: "Hart",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het hart pompt bloed rond, maar breekt geen stoffen af.",
          feedbackSub: "Het medicijn wordt hier niet verwerkt...",
        ),
        AnswerData(
          text: "Longen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Longen zorgen voor zuurstofopname en CO2-afgifte, niet voor afbraak van medicijnen.",
          feedbackSub: "Je zit in de verkeerde fase...",
        ),
        AnswerData(
          text: "Lever",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De lever bevat enzymen die het medicijn afbreken of omzetten.",
          feedbackSub: "Het medicijn wordt verwerkt in de lever...",
        ),
      ],
    ),
    QuestionData(
      question: "Wat gebeurt er met een medicijn?",
      answers: [
        AnswerData(
          text: "Het medicijn wordt sterker",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Meestal wordt een medicijn juist minder actief na afbraak.",
          feedbackSub: "De werking verandert...",
        ),
        AnswerData(
          text: "Hij wordt opgeslagen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever slaat het medicijn niet op als hoofdfunctie.",
          feedbackSub: "Het medicijn blijft niet hier...",
        ),
        AnswerData(
          text: "Hij wordt afgebroken",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Tijdens metabolisme wordt het medicijn veranderd of afgebroken door enzymen.",
          feedbackSub: "Het medicijn wordt aangepast...",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom is afbraak belangrijk?",
      answers: [
        AnswerData(
          text: "Daardoor gaat het medicijn sneller werken",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Afbraak zorgt niet voor een snellere werking, maar voor beëindiging van het effect.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Zonder afbraak worden de medicijnen groter",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Medicijnen worden niet groter in het lichaam.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Voorkomt ophoping in het lichaam",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Door afbraak wordt voorkomen dat het medicijn zich ophoopt en schadelijk wordt.",
          feedbackSub: "Het lichaam houdt controle...",
        ),
      ],
    ),
    // EXCRETIE (9-11)
    QuestionData(
      question: "Hoe verlaat een tablet meestal het lichaam?",
      answers: [
        AnswerData(
          text: "Via zweet",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Slechts een heel kleine hoeveelheid verlaat het lichaam via zweet. Het medicijn blijft nog even aanwezig...",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Via urine",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De meeste medicijnen worden door de nieren uit het bloed gefilterd en verlaten het lichaam via de urine.",
          feedbackSub: "Het medicijn wordt uitgeplast...",
        ),
        AnswerData(
          text: "Via de luchtwegen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Via de luchtwegen verlaat vooral gasvormige stoffen zoals narcosegas het lichaam. Het medicijn wordt hier niet afgevoerd...",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Via welke manieren kan een medicijn het lichaam verlaten?",
      answers: [
        AnswerData(
          text: "Alleen via urine",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Hoewel urine de belangrijkste weg is, zijn er ook andere manieren waarop restjes het lichaam verlaten.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Via urine, zweet en adem",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Medicijnen verlaten het lichaam voornamelijk via de urine, maar ook via zweet en zelfs de uitgeademde lucht.",
          feedbackSub: "Het medicijn is volledig uit het lichaam!",
        ),
        AnswerData(
          text: "Alleen via de maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag is er om het medicijn op te nemen, niet om het uit te scheiden.",
          feedbackSub: "",
        ),
      ],
    ),
  ];

  final List<QuestionData> _questionsLevel2 = [
    // ABSORPTIE (0-2)
    QuestionData(
      question: "Waar wordt een medicijn meestal opgenomen in het bloed?",
      answers: [
        AnswerData(
          text: "Maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag breekt voedsel af, maar opname in het bloed gebeurt vooral in de dunne darm.",
          feedbackSub: "Het medicijn blijft hier hangen...",
        ),
        AnswerData(
          text: "Dunne darm",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De dunne darm heeft een groot oppervlak en neemt het medicijn op in het bloed.",
          feedbackSub: "Het medicijn stroomt het bloed in...",
        ),
        AnswerData(
          text: "Lever",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever breekt stoffen af, maar opname gebeurt eerder.",
          feedbackSub: "Je zit nog niet op de juiste plek...",
        ),
      ],
    ),
    QuestionData(
      question: "Wat moet eerst gebeuren voordat een medicijn wordt opgenomen?",
      answers: [
        AnswerData(
          text: "Naar hersenen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn kan pas naar de hersenen nadat het is opgenomen in het bloed.",
          feedbackSub: "That duurt nog even...",
        ),
        AnswerData(
          text: "Afbreken",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het afbreken van een medicijn gebeurt vaak pas in de lever, nadat het is opgenomen.",
          feedbackSub: "Dit is niet de eerste stap...",
        ),
        AnswerData(
          text: "Oplossen",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Een medicijn moet eerst volledig zijn opgelost voordat het door de darmwand kan.",
          feedbackSub: "Nu kan het worden opgenomen!",
        ),
      ],
    ),
    QuestionData(
      question: "Welke manier van toedienen werkt het snelst?",
      answers: [
        AnswerData(
          text: "Injectie",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Bij een injectie komt het medicijn direct in de bloedbaan, zonder eerst opgenomen te worden. Daardoor werkt het sneller.",
          feedbackSub: "Het medicijn schiet direct het lichaam in...",
        ),
        AnswerData(
          text: "Via de mond",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Een medicijn via de mond moet eerst oplossen en door de darmwand worden opgenomen, dit kost tijd.",
          feedbackSub: "Het medicijn volgt een langere route...",
        ),
        AnswerData(
          text: "Capsule",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Een capsule moet net als een pil eerst oplossen voordat opname kan plaatsvinden.",
          feedbackSub: "Het medicijn vertraagt...",
        ),
      ],
    ),
    // DISTRIBUTIE (3-5)
    QuestionData(
      question: "Hoe wordt een medicijn vervoerd?",
      answers: [
        AnswerData(
          text: "Bloed",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het bloed stroomt door het hele lichaam en vervoert het medicijn naar verschillende organen en weefsels.",
          feedbackSub: "Het medicijn beweegt door de bloedvaten...",
        ),
        AnswerData(
          text: "Zenuwen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Zenuwen sturen signalen, maar vervoeren geen stoffen zoals medicijnen.",
          feedbackSub: "Het medicijn kan hier niet verder...",
        ),
        AnswerData(
          text: "Spieren",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Spieren zorgen voor beweging van het lichaam, niet voor transport van stoffen.",
          feedbackSub: "Dit pad loopt dood...",
        ),
      ],
    ),
    QuestionData(
      question: "Komt elk medicijn overal?",
      answers: [
        AnswerData(
          text: "Ja",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Sommige delen van het lichaam hebben barrières die medicijnen tegenhouden.",
          feedbackSub: "Het medicijn wordt tegengehouden...",
        ),
        AnswerData(
          text: "Alleen maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn verlaat de maag na opname en gaat verder via het bloed.",
          feedbackSub: "Je zit nog in een eerdere fase...",
        ),
        AnswerData(
          text: "Nee",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Niet elk medicijn kan overal komen. Sommige plekken zijn moeilijk bereikbaar of afgesloten.",
          feedbackSub: "Je kiest de juiste route door het lichaam...",
        ),
      ],
    ),
    QuestionData(
      question: "Waar moet een medicijn tegen hoofdpijn werken?",
      answers: [
        AnswerData(
          text: "Nieren",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De nieren verwijderen het medicijn uit het lichaam, maar zorgen niet voor de werking.",
          feedbackSub: "Je bent te ver in het proces...",
        ),
        AnswerData(
          text: "Hersenen",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Hoofdpijn ontstaat in de hersenen, dus het medicijn moet daar terechtkomen om effect te hebben.",
          feedbackSub: "Het medicijn bereikt zijn doelwit...",
        ),
        AnswerData(
          text: "Maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag is alleen betrokken bij opname, niet bij de werking van het medicijn.",
          feedbackSub: "Het medicijn zit nog niet op de juiste plek...",
        ),
      ],
    ),
    // METABOLISME (6-8)
    QuestionData(
      question: "Waar wordt een medicijn afgebroken?",
      answers: [
        AnswerData(
          text: "Hart",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het hart pompt bloed rond, maar breekt geen stoffen af.",
          feedbackSub: "Het medicijn wordt hier niet verwerkt...",
        ),
        AnswerData(
          text: "Longen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Longen zorgen voor zuurstofopname en CO2-afgifte, niet voor afbraak van medicijnen.",
          feedbackSub: "Je zit in de verkeerde fase...",
        ),
        AnswerData(
          text: "Lever",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De lever bevat enzymen die het medicijn afbreken of omzetten.",
          feedbackSub: "Het medicijn wordt verwerkt in de lever...",
        ),
      ],
    ),
    QuestionData(
      question: "Wat gebeurt er met een medicijn?",
      answers: [
        AnswerData(
          text: "Het medicijn wordt sterker",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Meestal wordt een medicijn juist minder actief na afbraak.",
          feedbackSub: "De werking verandert...",
        ),
        AnswerData(
          text: "Hij wordt opgeslagen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever slaat het medicijn niet op als hoofdfunctie.",
          feedbackSub: "Het medicijn blijft niet hier...",
        ),
        AnswerData(
          text: "Hij wordt afgebroken",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Tijdens metabolisme wordt het medicijn veranderd of afgebroken door enzymen.",
          feedbackSub: "Het medicijn wordt aangepast...",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom is afbraak belangrijk?",
      answers: [
        AnswerData(
          text: "Daardoor gaat het medicijn sneller werken",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Afbraak zorgt niet voor een snellere werking, maar voor beëindiging van het effect.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Zonder afbraak worden de medicijnen groter",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Medicijnen worden niet groter in het lichaam.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Voorkomt ophoping in het lichaam",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Door afbraak wordt voorkomen dat het medicijn zich ophoopt en schadelijk wordt.",
          feedbackSub: "Het lichaam houdt controle...",
        ),
      ],
    ),
    // EXCRETIE (9-11)
    QuestionData(
      question: "Hoe verlaat een tablet meestal het lichaam?",
      answers: [
        AnswerData(
          text: "Via zweet",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Slechts een heel kleine hoeveelheid verlaat het lichaam via zweet. Het medicijn blijft nog even aanwezig...",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Via urine",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De meeste medicijnen worden door de nieren uit het bloed gefilterd en verlaten het lichaam via de urine.",
          feedbackSub: "Het medicijn wordt uitgeplast...",
        ),
        AnswerData(
          text: "Via de luchtwegen",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Via de luchtwegen verlaat vooral gasvormige stoffen zoals narcosegas het lichaam. Het medicijn wordt hier niet afgevoerd...",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Via welke manieren kan een medicijn het lichaam verlaten?",
      answers: [
        AnswerData(
          text: "Alleen via urine",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Hoewel urine de belangrijkste weg is, zijn er ook andere manieren waarop restjes het lichaam verlaten.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Via urine, zweet en adem",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Medicijnen verlaten het lichaam voornamelijk via de urine, maar ook via zweet en zelfs de uitgeademde lucht.",
          feedbackSub: "Het medicijn is volledig uit het lichaam!",
        ),
        AnswerData(
          text: "Alleen via de maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De maag is er om het medicijn op te nemen, niet om het uit te scheiden.",
          feedbackSub: "",
        ),
      ],
    ),
  ];

  void _handleAnswer(AnswerData answer) {
    _stopwatch.stop();
    setState(() {
      _selectedAnswer = answer;
      _showFeedback = true;

      if (answer.isCorrect) {
        int timeTaken = _stopwatch.elapsedMilliseconds;
        int speedBonus = (1000 - (timeTaken / 10).clamp(0, 1000)).toInt();
        _score += 500 + speedBonus;
      } else {
        _score = (_score - 250).clamp(0, 999999);
      }
    });
  }

  void _nextStep() {
    setState(() {
      _showFeedback = false;
      _stopwatch.reset();
      _stopwatch.start();
      if (_selectedAnswer?.isCorrect ?? false) {
        if (_currentQuestionIndex == 2) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Minigame3Screen(
                difficulty: widget.difficulty,
                showDistributie: true,
                initialScore: _score,
              ),
            ),
          );
        } else if (_currentQuestionIndex == 5) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Minigame3Screen(
                difficulty: widget.difficulty,
                showMetabolisme: true,
                initialScore: _score,
              ),
            ),
          );
        } else if (_currentQuestionIndex == 8) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => Minigame3Screen(
                difficulty: widget.difficulty,
                showExcretie: true,
                initialScore: _score,
              ),
            ),
          );
        } else if (_currentQuestionIndex < _activeQuestions.length - 1) {
          _currentQuestionIndex++;
        } else {
          _isFinished = true;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return _buildEndScreen();
    }

    final currentQuestion = _activeQuestions[_currentQuestionIndex];

    return Scaffold(
      backgroundColor: const Color(0xFFE32626),
      appBar: AppBar(
        backgroundColor: const Color(0xFF600000),
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        toolbarHeight: 120,
        title: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            currentQuestion.question,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final h = constraints.maxHeight;
          final w = constraints.maxWidth;

          const double centerXFactor = -0.1;
          const double centerYFactor = 0.5;
          final double radius = w * 0.45;
          final double centerX = w * centerXFactor;
          final double centerY = h * centerYFactor;

          final double spokeLengthLong = w * 0.45;
          final double spokeLengthShort = w * 0.35;

          Offset getButtonPos(double angleDegrees, double length, double btnW, double btnH) {
            double angleRad = angleDegrees * math.pi / 180;
            double endDist = radius - 20 + length;
            double x = centerX + endDist * math.cos(angleRad);
            double y = centerY + endDist * math.sin(angleRad);
            return Offset(x - (btnW / 2), y - (btnH / 2));
          }

          const double btnH = 70;
          final pos1 = getButtonPos(-40, spokeLengthShort, 220, btnH);
          final pos2 = getButtonPos(0, spokeLengthLong, 220, btnH);
          final pos3 = getButtonPos(40, spokeLengthShort, 220, btnH);

          return Stack(
            children: [
              CustomPaint(
                size: Size(w, h),
                painter: ShapePainter(
                  centerXFactor: centerXFactor,
                  centerYFactor: centerYFactor,
                  radius: radius,
                  spokeLengthShort: spokeLengthShort,
                  spokeLengthLong: spokeLengthLong,
                ),
              ),

              Positioned(
                top: pos1.dy,
                left: pos1.dx,
                child: _buildOptionButton(currentQuestion.answers[0].text, 220, btnH, () => _handleAnswer(currentQuestion.answers[0])),
              ),

              Positioned(
                top: pos2.dy,
                left: pos2.dx,
                child: _buildOptionButton(currentQuestion.answers[1].text, 220, btnH, () => _handleAnswer(currentQuestion.answers[1])),
              ),

              Positioned(
                top: pos3.dy,
                left: pos3.dx,
                child: _buildOptionButton(currentQuestion.answers[2].text, 220, btnH, () => _handleAnswer(currentQuestion.answers[2])),
              ),

              if (_showFeedback) _buildFeedbackOverlay(),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEndScreen() {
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
              "Je hebt het level gehaald\nmet $_score punten!",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: headingColor),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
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

  Widget _buildOptionButton(String text, double width, double height, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF8B0000), Color(0xFF4B0000)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.white24, width: 1),
        ),
        child: Center(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeedbackOverlay() {
    if (_selectedAnswer == null) return const SizedBox.shrink();
    
    return Positioned.fill(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Container(
          color: Colors.black.withOpacity(0.3),
          child: Center(
            child: Container(
              width: 320,
              decoration: BoxDecoration(
                color: const Color(0xFFCCCCCC),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 15,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: _selectedAnswer!.isCorrect ? const Color(0xFF006400) : const Color(0xFF4A0000),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                      border: Border(
                        bottom: BorderSide(
                          color: _selectedAnswer!.isCorrect ? const Color(0xFF004400) : const Color(0xFF2A0000),
                          width: 8,
                        ),
                      ),
                    ),
                    child: Text(
                      _selectedAnswer!.feedbackTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(25, 30, 25, 10),
                    child: Text(
                      _selectedAnswer!.feedbackBody,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: Text(
                      _selectedAnswer!.feedbackSub,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: GestureDetector(
                      onTap: _nextStep,
                      child: Container(
                        width: 200,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _selectedAnswer!.isCorrect 
                              ? [const Color(0xFF00C800), const Color(0xFF006400)]
                              : [const Color(0xFF8B0000), const Color(0xFF4B0000)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 5,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Text(
                            "Volgende",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShapePainter extends CustomPainter {
  final double centerXFactor;
  final double centerYFactor;
  final double radius;
  final double spokeLengthShort;
  final double spokeLengthLong;

  ShapePainter({
    required this.centerXFactor,
    required this.centerYFactor,
    required this.radius,
    required this.spokeLengthShort,
    required this.spokeLengthLong,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final double centerX = size.width * centerXFactor;
    final double centerY = size.height * centerYFactor;

    canvas.drawCircle(Offset(centerX, centerY), radius, paint);

    void drawSpoke(double angleDegrees, double length, double height) {
      canvas.save();
      canvas.translate(centerX, centerY);
      canvas.rotate(angleDegrees * math.pi / 180);
      Rect spoke = Rect.fromLTWH(radius - 20, -height / 2, length, height);
      canvas.drawRect(spoke, paint);
      canvas.restore();
    }

    drawSpoke(-40, spokeLengthShort, 80); 
    drawSpoke(0, spokeLengthLong, 90);    
    drawSpoke(40, spokeLengthShort, 80);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
