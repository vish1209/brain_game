import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class RespiratoryGame extends StatelessWidget {
  final Function(int) onGameWon;
  final int gameDuration;
  final String difficulty;
  final int gameStartTime;

  const RespiratoryGame({
    required this.onGameWon,
    required this.gameDuration,
    required this.difficulty,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return RespiratoryGameScreen(
      onGameWon: onGameWon,
      gameDuration: gameDuration,
      difficulty: difficulty,
      gameStartTime: gameStartTime,
    );
  }
}

class RespiratoryGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final int gameDuration;
  final String difficulty;
  final int gameStartTime;

  const RespiratoryGameScreen({
    required this.onGameWon,
    required this.gameDuration,
    required this.difficulty,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _RespiratoryGameScreenState createState() => _RespiratoryGameScreenState();
}

class _RespiratoryGameScreenState extends State<RespiratoryGameScreen> {
  late List<Map<String, dynamic>> challengePatterns;
  List<TextEditingController> controllers = List.generate(5, (_) => TextEditingController());
  List<FocusNode> focusNodes = List.generate(5, (_) => FocusNode());
  Map<String, String> symbolMap = {};
  final List<String> symbolPool = [
    '★',
    '●',
    '▲',
    '■',
    '◆',
    '○',
    '△',
    '□',
    '◇',
    '✦',
    '✧',
    '♠',
    '♣',
    '♥',
    '♦',
    '♤',
    '♧',
    '♡',
    '♢',
    '☀',
    '☁',
    '☂',
    '☃',
    '☄',
    '⚡',
    '⚑'
  ];
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  late int _symbolCount;

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _setSymbolCount();
    _generateSymbols();
    _generateChallenge();
    _startGameTimer();
    for (int i = 0; i < controllers.length - 1; i++) {
      controllers[i].addListener(() {
        if (controllers[i].text.length == 1) {
          FocusScope.of(context).requestFocus(focusNodes[i + 1]);
        }
      });
    }
  }

  void _setSymbolCount() {
    switch (widget.difficulty) {
      case 'Easy':
        _symbolCount = 10;
        break;
      case 'Medium':
        _symbolCount = 18;
        break;
      case 'Hard':
        _symbolCount = 26;
        break;
      default:
        _symbolCount = 26;
    }
  }

  void _generateSymbols() {
    List<String> shuffledSymbols = List.from(symbolPool)..shuffle();
    symbolMap.clear();
    for (int i = 0; i < _symbolCount; i++) {
      String letter = String.fromCharCode(97 + i);
      symbolMap[letter] = shuffledSymbols[i % symbolPool.length];
    }
  }

  void _generateChallenge() {
    Random rand = Random();
    List<String> availableLetters = symbolMap.keys.toList();
    challengePatterns = List.generate(5, (_) {
      String letter = availableLetters[rand.nextInt(availableLetters.length)];
      return {'letter': letter, 'symbol': symbolMap[letter]};
    });
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Scaffold()),
          );
        }
      });
    });
  }

  void _checkAnswers() {
    bool allCorrect = true;
    for (int i = 0; i < 5; i++) {
      if (controllers[i].text.toLowerCase() != challengePatterns[i]['letter']) {
        allCorrect = false;
        break;
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(allCorrect ? 'All Correct! Great Job!' : 'Try Again!'),
        backgroundColor: allCorrect ? Colors.green : Colors.red,
      ),
    );
    if (allCorrect) {
      _gameTimer?.cancel();
      final timeTaken =
          (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
      widget.onGameWon(timeTaken);
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    for (var controller in controllers) {
      controller.dispose();
    }
    for (var node in focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Time Remaining: $timeDisplay',
              style:
              const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 20),
            const Text(
              'Match the respiratory symbols to their letters',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                  5,
                      (index) => SymbolBox(
                    symbol: challengePatterns[index]['symbol'],
                  )),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(
                  5,
                      (index) => InputBox(
                    controller: controllers[index],
                    focusNode: focusNodes[index],
                  )),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkAnswers,
              child: const Text('Check Answers'),
            ),
            const SizedBox(height: 20),
            const Text(
              'Symbol Reference Guide',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: symbolMap.entries
                  .map((entry) => Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(entry.value, style: const TextStyle(fontSize: 20)),
                    Text(entry.key, style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class SymbolBox extends StatelessWidget {
  final String? symbol;

  const SymbolBox({this.symbol, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: Colors.indigo[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
      ),
      child: Center(
        child: Text(
          symbol ?? '',
          style: const TextStyle(fontSize: 24),
        ),
      ),
    );
  }
}

class InputBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;

  const InputBox({required this.controller, required this.focusNode, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      height: 60,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 1,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, color: Colors.indigo),
        decoration: InputDecoration(
          counterText: '',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.indigo),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.indigo),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.indigo, width: 2),
          ),
        ),
      ),
    );
  }
}