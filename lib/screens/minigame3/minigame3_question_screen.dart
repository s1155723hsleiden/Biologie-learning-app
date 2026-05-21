import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'dart:ui';
import '../../const.dart';
import '../../services/leaderboard_service.dart';
import '../../services/room_service.dart';
import '../lobby_screen.dart';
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
  final String? roomId;
  
  const Minigame3QuestionScreen({
    super.key, 
    this.initialQuestionIndex = 0,
    this.currentScore = 0,
    this.difficulty = "Makkelijk",
    this.roomId,
  });

  @override
  State<Minigame3QuestionScreen> createState() => _Minigame3QuestionScreenState();
}

class _Minigame3QuestionScreenState extends State<Minigame3QuestionScreen> {
  late int _currentQuestionIndex;
  late int _score;
  bool _showFeedback = false;
  bool _isFinished = false;
  bool _isPaused = false;
  AnswerData? _selectedAnswer;
  final Stopwatch _stopwatch = Stopwatch();
  late List<QuestionData> _activeQuestions;
  final LeaderboardService _leaderboardService = LeaderboardService();
  final RoomService _roomService = RoomService();

  @override
  void initState() {
    super.initState();
    _currentQuestionIndex = widget.initialQuestionIndex;
    _score = widget.currentScore;

    final sourceQuestions = widget.difficulty == "Gemiddeld" ? _questionsLevel2 : _questionsLevel1;
    _activeQuestions = sourceQuestions.map((q) {
      return QuestionData(
        question: q.question,
        answers: List<AnswerData>.from(q.answers)..shuffle(),
      );
    }).toList();
    
    _stopwatch.start();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _stopwatch.stop();
      } else {
        _stopwatch.start();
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

  final List<QuestionData> _questionsLevel1 = [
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
          feedbackSub: "Dat duurt nog even...",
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
      question: "Welke manier van het toedienen van medicatie werkt het snelst?",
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
    QuestionData(
      question: "Hoe wordt een medicijn in het lichaam vervoerd?",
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
      question: "Komt elk medicijn overal in het lichaam?",
      answers: [
        AnswerData(
          text: "Ja",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Sommige delen van het lichaam hebben lichamelijke barrières die medicijnen tegenhouden.",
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
          feedbackBody: "Niet elk medicijn kan overal komen. Sommige plekken worden beschermd door lichamelijke barrières.",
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
          feedbackBody: "Hoofdpijn ontstaat in het brein, dus het medicijn moet daar terechtkomen om effect te hebben.",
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
      question: "Wat gebeurt er met een medicijn als het in het lichaam is?",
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
      question: "Waarom is afbraak van een medicijn belangrijk?",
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
          text: "Maakt medicijn onwerkbaar en makkelijker uit te scheiden",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Afbraak deactiveert het medicijn en zorgt dat het lichaam het makkelijker kwijt kan.",
          feedbackSub: "Het lichaam houdt controle...",
        ),
      ],
    ),
    QuestionData(
      question: "Hoe verlaat een medicijn meestal het lichaam?",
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
          feedbackBody: "Via de luchtwegen verlaten vooral gasvormige stoffen zoals narcosegas het lichaam. Het medicijn wordt hier niet afgevoerd...",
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
          feedbackBody: "Er zijn meerdere antwoorden mogelijk. Je hebt namelijk meerdere manieren om medicatie uit te scheiden.",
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
          feedbackBody: "Die maag is er om het medicijn op te nemen, niet om het uit te scheiden.",
          feedbackSub: "",
        ),
      ],
    ),
  ];

  final List<QuestionData> _questionsLevel2 = [
    QuestionData(
      question: "Waarom wordt een medicijn vooral in de dunne darm opgenomen?",
      answers: [
        AnswerData(
          text: "Omdat het hier warm is",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Temperatuur heeft weinig invloed op opname. Het gaat om hoe makkelijk stoffen door een wand kunnen bewegen. Het medicijn kan hier moeilijk doorheen...",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Omdat hier veel oppervlak en bloedvaten zijn",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De dunne darm heeft darmvlokken en een goede doorbloeding. Hierdoor kan het medicijn snel in het bloed worden opgenomen.",
          feedbackSub: "Het medicijn stroomt de bloedbaan in...",
        ),
        AnswerData(
          text: "Omdat het direct naar de lever gaat",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever speelt pas later een rol bij afbraak. Eerst moet het medicijn in het bloed komen.",
          feedbackSub: "Je bent te ver in het proces...",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom moet een medicijn in het lichaam eerst oplossen?",
      answers: [
        AnswerData(
          text: "Anders kan het niet door de darmwand",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Alleen opgeloste stoffen kunnen door de darmwand diffunderen.",
          feedbackSub: "Het medicijn lost op en kan verder...",
        ),
        AnswerData(
          text: "Anders kan het niet worden vervoerd",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Transport gebeurt pas nadat het medicijn in het bloed zit.",
          feedbackSub: "Dit is niet de eerste stap...",
        ),
        AnswerData(
          text: "Anders gaat het direct naar de lever",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever komt pas na opname in beeld.",
          feedbackSub: "Nu kan het worden opgenomen!",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom werkt een injectie sneller dan bijvoorbeeld een pil?",
      answers: [
        AnswerData(
          text: "Omdat het direct in de bloedbaan komt",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het medicijn hoeft niet eerst opgenomen te worden en kan meteen werken.",
          feedbackSub: "Het medicijn schiet direct door het lichaam...",
        ),
        AnswerData(
          text: "Omdat het groter is",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Grootte bepaalt niet hoe snel een medicijn werkt.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Omdat het via de lever gaat",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever speelt geen rol in snelheid van opname.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom kan een medicijn het hele lichaam bereiken?",
      answers: [
        AnswerData(
          text: "Omdat het alleen naar de hersenen gaat",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn gaat naar meerdere plekken in het lichaam.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Omdat het bloed door het lichaam stroomt",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het bloed transporteert het medicijn naar organen en weefsels.",
          feedbackSub: "Het medicijn beweegt door de bloedvaten...",
        ),
        AnswerData(
          text: "Omdat zenuwen het vervoeren",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Zenuwen sturen signalen, geen stoffen.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom komt een medicijn niet overal?",
      answers: [
        AnswerData(
          text: "Omdat het te langzaam beweegt",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Snelheid is niet de belangrijkste factor.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Omdat sommige delen beschermd zijn door lichamelijke barrières",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De bloed-hersenbarrière houdt veel stoffen tegen.",
          feedbackSub: "Het medicijn wordt tegengehouden...",
        ),
        AnswerData(
          text: "Omdat het in de maag blijft",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn zit al in het bloed.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Wat bepaalt waar een medicijn terechtkomt?",
      answers: [
        AnswerData(
          text: "De kleur van het medicijn",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De kleur van het medicijn heeft geen invloed op waar het terechtkomt.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "De eigenschappen van het medicijn en het lichaam",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Dingen zoals oplosbaarheid bepalen waar het medicijn heen kan.",
          feedbackSub: "Het medicijn kiest de juiste route...",
        ),
        AnswerData(
          text: "De grootte van de maag",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De grootte van de maag speelt alleen een rol bij opname.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Wat doet de lever met een medicijn?",
      answers: [
        AnswerData(
          text: "Het slaat het op",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het opslaan van het medicijn is niet de belangrijkste functie van de lever.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Het breekt het af en verandert het",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "De lever gebruikt enzymen om het medicijn om te zetten.",
          feedbackSub: "Het medicijn wordt verwerkt...",
        ),
        AnswerData(
          text: "Het vervoert zuurstof",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever vervoert geen zuurstof. Dit doet het bloed.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Waarom beïnvloedt alcohol medicijnen?",
      answers: [
        AnswerData(
          text: "Omdat het medicijn sneller werkt",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Dat het medicijn sneller werkt is niet altijd het geval.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Omdat dezelfde enzymen worden gebruikt",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Alcohol en medicijnen gebruiken dezelfde afbraaksystemen.",
          feedbackSub: "De verwerking verandert...",
        ),
        AnswerData(
          text: "Omdat het via de nieren gaat",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Dat hoort bij uitscheiding.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Wat gebeurt er bij snelle afbraak van het medicijn?",
      answers: [
        AnswerData(
          text: "Het medicijn werkt langer",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn werkt niet langer. Het tegenovergestelde gebeurt.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Het medicijn werkt minder goed",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het medicijn blijft minder lang actief.",
          feedbackSub: "De werking neemt af...",
        ),
        AnswerData(
          text: "Het medicijn wordt sterker",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn wordt niet sterker.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Wat gebeurt er bij een langzame afbraak van een medicijn?",
      answers: [
        AnswerData(
          text: "Het medicijn verdwijnt sneller",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn verdwijnt niet sneller.",
          feedbackSub: "Langzaam is het tegenovergestelde van snel.",
        ),
        AnswerData(
          text: "Het medicijn stapelt zich op",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het medicijn wordt minder snel afgebroken, waardoor het zich kan ophopen en schadelijk kan worden.",
          feedbackSub: "Het lichaam raakt uit balans...",
        ),
        AnswerData(
          text: "Het medicijn werkt niet meer",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Het medicijn blijft juist langer actief doordat de afbraak langzaam verloopt.",
          feedbackSub: "",
        ),
      ],
    ),
    QuestionData(
      question: "Hoe kan een medicijn het lichaam verlaten?",
      answers: [
        AnswerData(
          text: "Alleen via urine",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "Er zijn meerdere antwoorden mogelijk. Je hebt namelijk meerdere manieren om medicatie uit te scheiden.",
          feedbackSub: "",
        ),
        AnswerData(
          text: "Via meerdere routes zoals urine, zweet en adem",
          isCorrect: true,
          feedbackTitle: "Correct!",
          feedbackBody: "Het lichaam kan stoffen op verschillende manieren kwijt.",
          feedbackSub: "Het medicijn verlaat het lichaam volledig...",
        ),
        AnswerData(
          text: "Alleen via de ontlasting",
          isCorrect: false,
          feedbackTitle: "Helaas...",
          feedbackBody: "De lever breekt het medicijn af, maar scheidt dit niet uit.",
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
        int speedBonus = (400 - (timeTaken / 25).clamp(0, 400)).toInt();
        _score += 250 + speedBonus;
      } else {
        _score = (_score - 125).clamp(0, 999999);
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
                roomId: widget.roomId,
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
                roomId: widget.roomId,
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
                roomId: widget.roomId,
              ),
            ),
          );
        } else if (_currentQuestionIndex < _activeQuestions.length - 1) {
          _currentQuestionIndex++;
        } else {
          _isFinished = true;
          _saveFinalScore();
        }
      }
    });
  }

  void _saveFinalScore() async {
    if (_score > 0) {
      await _leaderboardService.saveHighScore(_score, game: "Route");
      if (widget.roomId != null) {
        int completedLevel = widget.difficulty == "Makkelijk" ? 1 : 2;
        await _roomService.updateScore(widget.roomId!, _score, gameId: 3, level: completedLevel);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isFinished) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: _buildEndScreen(),
        ),
      );
    }

    final currentQuestion = _activeQuestions[_currentQuestionIndex];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: Scaffold(
          backgroundColor: const Color(0xFFE32626),
          appBar: AppBar(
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
          ),
          body: Stack(
            children: [
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 180),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF600000),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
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
                  ),
                  Expanded(
                    child: LayoutBuilder(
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
                          clipBehavior: Clip.none,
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
                              left: pos2.dx - 20, // Moved slightly more to the left
                              child: _buildOptionButton(currentQuestion.answers[1].text, 220, btnH, () => _handleAnswer(currentQuestion.answers[1])),
                            ),

                            Positioned(
                              top: pos3.dy,
                              left: pos3.dx,
                              child: _buildOptionButton(currentQuestion.answers[2].text, 220, btnH, () => _handleAnswer(currentQuestion.answers[2])),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
              if (_showFeedback) _buildFeedbackOverlay(),
              if (_isPaused) _buildPauseMenu(),
            ],
          ),
        ),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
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
            child: SingleChildScrollView(
              child: Container(
                width: 320,
                margin: const EdgeInsets.symmetric(vertical: 20),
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
