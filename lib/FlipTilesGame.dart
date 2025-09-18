import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:video_player/video_player.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

// Main application
void main() {
  runApp(GameHubApp());
}

class GameHubApp extends StatelessWidget {
  const GameHubApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Game Hub',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontFamily: 'Roboto', color: Colors.black87),
          bodyMedium: TextStyle(fontFamily: 'Roboto', color: Colors.black87),
          headlineSmall: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.bold),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
      home: const LevelSelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// Data model for game times
class GameTimeData {
  final String date;
  final Map<String, Map<String, int>> gameTimes; // game -> difficulty -> time
  final int totalSeconds;

  GameTimeData({
    required this.date,
    required this.gameTimes,
    required this.totalSeconds,
  });

  Map<String, dynamic> toJson() => {
    'date': date,
    'gameTimes': gameTimes.map((game, times) => MapEntry(
        game,
        times.map((difficulty, time) => MapEntry(difficulty, time)))),
    'totalSeconds': totalSeconds,
  };

  factory GameTimeData.fromJson(Map<String, dynamic> json) => GameTimeData(
    date: json['date'],
    gameTimes: Map<String, Map<String, int>>.from(json['gameTimes'].map(
            (game, times) => MapEntry(
            game, Map<String, int>.from(times)))),
    totalSeconds: json['totalSeconds'],
  );
}

// Level Selection Screen
class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo[300]!, Colors.indigo[800]!],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'Game Hub',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [Shadow(blurRadius: 10, color: Colors.black45)],
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Select Difficulty Level',
                style: TextStyle(fontSize: 24, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              _buildLevelButton(context, 'Easy', 2, 10, 300),
              const SizedBox(height: 16),
              _buildLevelButton(context, 'Medium', 3, 8, 180),
              const SizedBox(height: 16),
              _buildLevelButton(context, 'Hard', 5, 6, 90),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GameReportScreen(),
                    ),
                  );
                },
                child: const Text('View Game Reports'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLevelButton(
      BuildContext context, String level, int patternCount, int revealTime, int gameDuration) {
    return ElevatedButton(
      onPressed: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              initialPatternCount: patternCount,
              initialRevealTime: revealTime,
              selectedDifficulty: level,
              gameDuration: gameDuration,
            ),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        elevation: 5,
      ),
      child: Text(level, style: const TextStyle(fontSize: 20)),
    );
  }
}



class AnimationScreen extends StatefulWidget {
  final String animationPath;
  final VoidCallback onAnimationComplete;

  const AnimationScreen({
    required this.animationPath,
    required this.onAnimationComplete,
    Key? key,
  }) : super(key: key);

  @override
  _AnimationScreenState createState() => _AnimationScreenState();
}

class _AnimationScreenState extends State<AnimationScreen> {
  Timer? _timer;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Start a timer to simulate the animation duration (e.g., 5 seconds)
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        widget.onAnimationComplete();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: _errorMessage != null
            ? Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.red, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: widget.onAnimationComplete,
              child: const Text('Skip Animation'),
            ),
          ],
        )
            : Image.asset(
          widget.animationPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            // Schedule setState after the build phase
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                setState(() {
                  _errorMessage = 'Failed to load GIF: $error';
                });
              }
            });
            return Container(); // Return a placeholder during the build
          },
        ),
      ),
    );
  }
}

// Game Report Screen
class GameReportScreen extends StatefulWidget {
  @override
  _GameReportScreenState createState() => _GameReportScreenState();
}

class _GameReportScreenState extends State<GameReportScreen> {
  List<GameTimeData> _gameReports = [];

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    final prefs = await SharedPreferences.getInstance();
    final reportsJson = prefs.getString('game_reports') ?? '[]';
    final List<dynamic> reportsList = jsonDecode(reportsJson);
    setState(() {
      _gameReports =
          reportsList.map((json) => GameTimeData.fromJson(json)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Performance Reports'),
        backgroundColor: Colors.indigo,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo[300]!, Colors.indigo[800]!],
          ),
        ),
        child: _gameReports.isEmpty
            ? const Center(
          child: Text(
            'No reports available yet',
            style: TextStyle(fontSize: 20, color: Colors.white),
          ),
        )
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _gameReports.length,
          itemBuilder: (context, index) {
            final report = _gameReports[index];
            final totalMinutes = report.totalSeconds ~/ 60;
            final totalSeconds = report.totalSeconds % 60;
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Date: ${report.date}',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo),
                    ),
                    const SizedBox(height: 10),
                    Table(
                      border: TableBorder.all(color: Colors.grey),
                      columnWidths: const {
                        0: FlexColumnWidth(2),
                        1: FlexColumnWidth(1),
                        2: FlexColumnWidth(1),
                        3: FlexColumnWidth(1),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: Colors.grey[200]),
                          children: const [
                            TableCell(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('Game',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)))),
                            TableCell(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('Easy',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)))),
                            TableCell(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('Medium',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)))),
                            TableCell(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('Hard',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)))),
                          ],
                        ),
                        ...[
                          'Flip Tiles',
                          'Sports Matching',
                          'Respiratory Match',
                          'Drawing',
                          'Color Drawing'
                        ].asMap().entries.map((entry) {
                          final gameIndex = entry.key;
                          final gameName = entry.value;
                          final gameKey = 'game${gameIndex + 1}';
                          final times = report.gameTimes[gameKey] ?? {};
                          return TableRow(
                            children: [
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(gameName))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(
                                          times['Easy'] != null
                                              ? '${times['Easy']}s'
                                              : '-'))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(
                                          times['Medium'] != null
                                              ? '${times['Medium']}s'
                                              : '-'))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(
                                          times['Hard'] != null
                                              ? '${times['Hard']}s'
                                              : '-'))),
                            ],
                          );
                        }),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Total Time: $totalMinutes min $totalSeconds sec',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// HomeScreen with animation transitions
class HomeScreen extends StatefulWidget {
  final int initialPatternCount;
  final int initialRevealTime;
  final String selectedDifficulty;
  final int gameDuration;

  const HomeScreen({
    required this.initialPatternCount,
    required this.initialRevealTime,
    required this.selectedDifficulty,
    required this.gameDuration,
    Key? key,
  }) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentGameIndex = 0;
  bool _gameWon = false;
  Map<String, List<int>> _gameTimes = {
    'game1': [],
    'game2': [],
    'game3': [],
    'game4': [],
    'game5': [],
  };
  int _currentGameStartTime = 0;

  final List<Map<String, dynamic>> _games = [
    {
      'title': 'Flip Tiles Game',
      'widget': (dynamic Function(int) onGameWon, int patternCount, int revealTime,
          String difficulty, int duration, int startTime) =>
          FlipTilesGame(
            onGameWon: onGameWon,
            initialPatternCount: patternCount,
            initialRevealTime: revealTime,
            gameDuration: duration,
            gameStartTime: startTime,
          ),
      'animation': null,
    },
    {
      'title': 'Sports Matching Game',
      'widget': (dynamic Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          SportsMatchingGame(
            onGameWon: onGameWon,
            difficulty: difficulty,
            gameDuration: duration,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation1.gif',
    },
    {
      'title': 'Respiratory Symbol Match',
      'widget': (dynamic Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          RespiratoryGame(
            onGameWon: onGameWon,
            gameDuration: duration,
            difficulty: difficulty,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation2.gif',
    },
    {
      'title': 'Drawing Game',
      'widget': (dynamic Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          ElephantGame(
            onGameWon: onGameWon,
            difficulty: difficulty,
            gameDuration: duration,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation3.gif',
    },
    {
      'title': 'Color Drawing Game',
      'widget': (dynamic Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          ColorDrawingGame(
            onGameWon: onGameWon,
            gameDuration: duration,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation4.gif',
    },
  ];

  void _onGameWon(int timeTaken) {
    setState(() {
      _gameWon = true;
      _gameTimes['game${_currentGameIndex + 1}']!.add(timeTaken);
    });
  }

  void _nextGame() {
    final nextIndex = _currentGameIndex + 1;
    if (nextIndex >= _games.length) {
      _saveGameReport();
      _showCompletionScreen();
      return;
    }

    final animationPath = _games[nextIndex]['animation'];
    if (animationPath != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnimationScreen(
            animationPath: animationPath,
            onAnimationComplete: () {
              Navigator.pop(context);
              setState(() {
                _currentGameIndex = nextIndex;
                _gameWon = false;
                _currentGameStartTime =
                    DateTime.now().millisecondsSinceEpoch ~/ 1000;
              });
            },
          ),
        ),
      );
    } else {
      setState(() {
        _currentGameIndex = nextIndex;
        _gameWon = false;
        _currentGameStartTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      });
    }
  }

  Future<void> _saveGameReport() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final totalSeconds = _gameTimes.values.fold<int>(
        0, (sum, times) => sum + (times.isNotEmpty ? times.last : 0));

    // Create game times map with difficulty
    final gameTimesForReport = <String, Map<String, int>>{};
    _gameTimes.forEach((game, times) {
      if (times.isNotEmpty) {
        gameTimesForReport[game] = {
          widget.selectedDifficulty: times.last,
        };
      }
    });

    final report = GameTimeData(
      date: date,
      gameTimes: gameTimesForReport,
      totalSeconds: totalSeconds,
    );

    // Load existing reports
    final reportsJson = prefs.getString('game_reports') ?? '[]';
    final List<dynamic> reportsList = jsonDecode(reportsJson);
    List<GameTimeData> reports =
    reportsList.map((json) => GameTimeData.fromJson(json)).toList();

    // Check if report for this date exists
    final existingReportIndex =
    reports.indexWhere((r) => r.date == date);
    if (existingReportIndex != -1) {
      // Update existing report
      final existingReport = reports[existingReportIndex];
      final updatedGameTimes = Map<String, Map<String, int>>.from(existingReport.gameTimes);
      gameTimesForReport.forEach((game, times) {
        if (updatedGameTimes.containsKey(game)) {
          updatedGameTimes[game] = {
            ...updatedGameTimes[game]!,
            ...times,
          };
        } else {
          updatedGameTimes[game] = times;
        }
      });
      reports[existingReportIndex] = GameTimeData(
        date: date,
        gameTimes: updatedGameTimes,
        totalSeconds: existingReport.totalSeconds + totalSeconds,
      );
    } else {
      // Add new report
      reports.add(report);
    }

    await prefs.setString(
        'game_reports', jsonEncode(reports.map((r) => r.toJson()).toList()));
  }

  void _showCompletionScreen() {
    if (widget.selectedDifficulty == 'Hard') {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => CongratulationsScreen(gameTimes: _gameTimes)),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => CompletionScreen(
            difficulty: widget.selectedDifficulty,
            onSelectLevel: _navigateToLevelSelection,
            gameTimes: _gameTimes,
          ),
        ),
      );
    }
  }

  void _navigateToLevelSelection(
      String newDifficulty, int patternCount, int revealTime, int gameDuration) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomeScreen(
          initialPatternCount: patternCount,
          initialRevealTime: revealTime,
          selectedDifficulty: newDifficulty,
          gameDuration: gameDuration,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_currentGameIndex >= _games.length) {
      return Container();
    }

    final currentGame = _games[_currentGameIndex];
    return Scaffold(
      appBar: AppBar(
        title: Text(currentGame['title'], style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
        elevation: 0,
      ),
      body: Stack(
        children: [
          currentGame['widget'](
                (timeTaken) => _onGameWon(timeTaken),
            widget.initialPatternCount,
            widget.initialRevealTime,
            widget.selectedDifficulty,
            widget.gameDuration,
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ),
          if (_gameWon)
            Center(
              child: AnimatedOpacity(
                opacity: _gameWon ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: ElevatedButton(
                  onPressed: _nextGame,
                  child: const Text('Next Game'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Completion Screen for non-Hard difficulties
class CompletionScreen extends StatelessWidget {
  final String difficulty;
  final Function(String, int, int, int) onSelectLevel;
  final Map<String, List<int>> gameTimes;

  const CompletionScreen({
    required this.difficulty,
    required this.onSelectLevel,
    required this.gameTimes,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final totalSeconds = gameTimes.values.fold<int>(
        0, (sum, times) => sum + (times.isNotEmpty ? times.last : 0));
    final totalMinutes = totalSeconds ~/ 60;
    final remainingSeconds = totalSeconds % 60;

    return Scaffold(
      appBar: AppBar(title: const Text('Game Hub')),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo[300]!, Colors.indigo[800]!],
          ),
        ),
        child: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Congratulations! You completed $difficulty!',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Game Times:',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Table(
                      border: TableBorder.all(color: Colors.grey),
                      columnWidths: const {
                        0: FlexColumnWidth(2),
                        1: FlexColumnWidth(1),
                        2: FlexColumnWidth(1),
                        3: FlexColumnWidth(1),
                        4: FlexColumnWidth(1),
                        5: FlexColumnWidth(1),
                      },
                      children: [
                        TableRow(
                          decoration: BoxDecoration(color: Colors.grey[200]),
                          children: [
                            const TableCell(
                                child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Text('Game',
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold)))),
                            ...List.generate(
                                5,
                                    (i) => TableCell(
                                    child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text('Run ${i + 1}',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold))))),
                          ],
                        ),
                        ...[
                          'Flip Tiles',
                          'Sports Matching',
                          'Respiratory Match',
                          'Drawing',
                          'Color Drawing'
                        ].asMap().entries.map((entry) {
                          final gameIndex = entry.key;
                          final gameName = entry.value;
                          return TableRow(
                            children: [
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text(gameName))),
                              ...List.generate(5, (i) {
                                final times =
                                    gameTimes['game${gameIndex + 1}'] ?? [];
                                return TableCell(
                                    child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                            times.length > i
                                                ? '${times[i]}s'
                                                : '-')));
                              }),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Total Time: $totalMinutes min $remainingSeconds sec',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),
                if (difficulty != 'Easy') ...[
                  if (difficulty == 'Medium')
                    _buildLevelButton(context, 'Hard', 5, 6, 90),
                  const SizedBox(height: 20),
                ],
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const LevelSelectionScreen()),
                    );
                  },
                  child: const Text('Back to Level Selection'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelButton(
      BuildContext context, String level, int patternCount, int revealTime, int gameDuration) {
    return ElevatedButton(
      onPressed: () {
        onSelectLevel(level, patternCount, revealTime, gameDuration);
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        elevation: 5,
      ),
      child: Text('Try $level', style: const TextStyle(fontSize: 20)),
    );
  }
}

// Congratulations Screen
class CongratulationsScreen extends StatefulWidget {
  final Map<String, List<int>> gameTimes;

  const CongratulationsScreen({required this.gameTimes, Key? key}) : super(key: key);

  @override
  _CongratulationsScreenState createState() => _CongratulationsScreenState();
}

class _CongratulationsScreenState extends State<CongratulationsScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 10));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalSeconds = widget.gameTimes.values.fold<int>(
        0, (sum, times) => sum + (times.isNotEmpty ? times.last : 0));
    final totalMinutes = totalSeconds ~/ 60;
    final remainingSeconds = totalSeconds % 60;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.indigo[300]!, Colors.indigo[800]!],
              ),
            ),
            child: SingleChildScrollView(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    const Text(
                      'Congratulations!',
                      style: TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black45)],
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'You’ve mastered all games on Hard difficulty!',
                      style: TextStyle(fontSize: 24, color: Colors.white70),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Game Times:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Table(
                          border: TableBorder.all(color: Colors.grey),
                          columnWidths: const {
                            0: FlexColumnWidth(2),
                            1: FlexColumnWidth(1),
                            2: FlexColumnWidth(1),
                            3: FlexColumnWidth(1),
                            4: FlexColumnWidth(1),
                            5: FlexColumnWidth(1),
                          },
                          children: [
                            TableRow(
                              decoration: BoxDecoration(color: Colors.grey[200]),
                              children: [
                                const TableCell(
                                    child: Padding(
                                        padding: EdgeInsets.all(8),
                                        child: Text('Game',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)))),
                                ...List.generate(
                                    5,
                                        (i) => TableCell(
                                        child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text('Run ${i + 1}',
                                                style: const TextStyle(
                                                    fontWeight:
                                                    FontWeight.bold))))),
                              ],
                            ),
                            ...[
                              'Flip Tiles',
                              'Sports Matching',
                              'Respiratory Match',
                              'Drawing',
                              'Color Drawing'
                            ].asMap().entries.map((entry) {
                              final gameIndex = entry.key;
                              final gameName = entry.value;
                              return TableRow(
                                children: [
                                  TableCell(
                                      child: Padding(
                                          padding: const EdgeInsets.all(8),
                                          child: Text(gameName))),
                                  ...List.generate(5, (i) {
                                    final times =
                                        widget.gameTimes['game${gameIndex + 1}'] ?? [];
                                    return TableCell(
                                        child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text(
                                                times.length > i
                                                    ? '${times[i]}s'
                                                    : '-')));
                                  }),
                                ],
                              );
                            }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Total Time: $totalMinutes min $remainingSeconds sec',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LevelSelectionScreen()),
                        );
                      },
                      child: const Text('Play Again'),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 50,
              gravity: 0.05,
              colors: const [
                Colors.red,
                Colors.blue,
                Colors.yellow,
                Colors.green,
                Colors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Game 1: Flip Tiles Game
class FlipTilesGame extends StatelessWidget {
  final Function(int) onGameWon;
  final int initialPatternCount;
  final int initialRevealTime;
  final int gameDuration;
  final int gameStartTime;

  const FlipTilesGame({
    required this.onGameWon,
    required this.initialPatternCount,
    required this.initialRevealTime,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GameScreen(
      onGameWon: onGameWon,
      initialPatternCount: initialPatternCount,
      initialRevealTime: initialRevealTime,
      gameDuration: gameDuration,
      gameStartTime: gameStartTime,
    );
  }
}

class GameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final int initialPatternCount;
  final int initialRevealTime;
  final int gameDuration;
  final int gameStartTime;

  const GameScreen({
    required this.onGameWon,
    required this.initialPatternCount,
    required this.initialRevealTime,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with TickerProviderStateMixin {
  late int _patternCount;
  late int _revealTime;
  late List<int> _patterns;
  late List<bool> _isFlipped;
  late List<bool> _isMatched;
  int? _firstFlippedIndex;
  bool _showPatterns = true;
  bool _gameCompleted = false;
  bool _isBusy = false;
  late int _revealTimeRemaining;
  late int _gameTimeRemaining;
  Timer? _countdownTimer;
  Timer? _gameTimer;
  late AnimationController _timerController;

  @override
  void initState() {
    super.initState();
    _patternCount = widget.initialPatternCount;
    _revealTime = widget.initialRevealTime;
    _revealTimeRemaining = _revealTime;
    _gameTimeRemaining = widget.gameDuration;
    _initializeGame();
    _timerController = AnimationController(
      duration: Duration(seconds: _revealTime),
      vsync: this,
    )..forward();
    _startInitialReveal();
    _startGameTimer();
  }

  void _initializeGame() {
    int tileCount = _patternCount * 2;
    _isFlipped = List.generate(tileCount, (_) => false);
    _isMatched = List.generate(tileCount, (_) => false);
    _patterns = [];
    for (int i = 0; i < _patternCount; i++) {
      _patterns.addAll([i, i]);
    }
    _patterns.shuffle();
    _firstFlippedIndex = null;
    _gameCompleted = false;
    _revealTimeRemaining = _revealTime;
  }

  void _startInitialReveal() {
    setState(() {
      _showPatterns = true;
      _isFlipped = List.generate(_patterns.length, (_) => true);
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _revealTimeRemaining--;
        if (_revealTimeRemaining <= 0) {
          _showPatterns = false;
          _isFlipped = List.generate(_patterns.length, (_) => false);
          _timerController.stop();
          timer.cancel();
        }
      });
    });
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0 && !_gameCompleted) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
          );
        }
      });
    });
  }

  void _onTileTap(int index) {
    if (_isMatched[index] ||
        _isFlipped[index] ||
        _showPatterns ||
        _isBusy ||
        _gameCompleted) return;

    setState(() {
      _isFlipped[index] = true;
    });

    if (_firstFlippedIndex == null) {
      _firstFlippedIndex = index;
    } else {
      int secondFlippedIndex = index;
      _isBusy = true;

      if (_patterns[_firstFlippedIndex!] == _patterns[secondFlippedIndex]) {
        setState(() {
          _isMatched[_firstFlippedIndex!] = true;
          _isMatched[secondFlippedIndex] = true;
          _firstFlippedIndex = null;
          _isBusy = false;
          if (_isMatched.every((matched) => matched)) {
            _gameCompleted = true;
            _gameTimer?.cancel();
            final timeTaken =
                (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
            widget.onGameWon(timeTaken);
          }
        });
      } else {
        Future.delayed(const Duration(milliseconds: 600), () {
          setState(() {
            _isFlipped[_firstFlippedIndex!] = false;
            _isFlipped[secondFlippedIndex] = false;
            _firstFlippedIndex = null;
            _isBusy = false;
          });
        });
      }
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _gameTimer?.cancel();
    _timerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Time Remaining: $timeDisplay',
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              const SizedBox(height: 16),
              if (_showPatterns)
                AnimatedBuilder(
                  animation: _timerController,
                  builder: (context, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        const SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            backgroundColor: Colors.grey,
                            color: Colors.indigo,
                            strokeWidth: 6,
                          ),
                        ),
                        Text(
                          '$_revealTimeRemaining',
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _patternCount == 5 ? 4 : 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1,
              ),
              itemCount: _patterns.length,
              itemBuilder: (context, index) {
                return FlipTile(
                  isFlipped: _isFlipped[index] || _isMatched[index],
                  patternId: _patterns[index],
                  onTap: () => _onTileTap(index),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class FlipTile extends StatelessWidget {
  final bool isFlipped;
  final int patternId;
  final VoidCallback onTap;

  const FlipTile(
      {required this.isFlipped, required this.patternId, required this.onTap, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (Widget child, Animation<double> animation) {
          final rotate = Tween(begin: 0.0, end: 1.0).animate(animation);
          return AnimatedBuilder(
            animation: rotate,
            child: child,
            builder: (context, child) {
              final isFront = rotate.value < 0.5;
              final angle = isFront ? rotate.value * 3.14 : (1 - rotate.value) * 3.14;
              return Transform(
                transform: Matrix4.rotationY(angle)..rotateY(isFront ? 0 : 3.14),
                alignment: Alignment.center,
                child: child,
              );
            },
          );
        },
        child: isFlipped
            ? Container(
          key: const ValueKey(true),
          decoration: BoxDecoration(
            color: Colors.indigo[400],
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(2, 2)),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(50, 50),
              painter: PatternPainter(patternId: patternId),
            ),
          ),
        )
            : Container(
          key: const ValueKey(false),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(2, 2)),
            ],
          ),
        ),
      ),
    );
  }
}

class PatternPainter extends CustomPainter {
  final int patternId;

  const PatternPainter({required this.patternId});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    switch (patternId % 5) {
      case 0: // Star
        Path starPath = Path();
        for (int i = 0; i < 5; i++) {
          double angle = (i * 72) * 3.14159 / 180;
          double nextAngle = ((i + 2) % 5 * 72) * 3.14159 / 180;
          double x1 = center.dx + radius * cos(angle);
          double y1 = center.dy + radius * sin(angle);
          double x2 = center.dx + radius * cos(nextAngle);
          double y2 = center.dy + radius * sin(nextAngle);
          if (i == 0) starPath.moveTo(x1, y1);
          starPath.lineTo(x2, y2);
        }
        starPath.close();
        canvas.drawPath(starPath, paint);
        break;
      case 1: // Circle
        canvas.drawCircle(center, radius, paint);
        break;
      case 2: // Square
        canvas.drawRect(
          Rect.fromCenter(center: center, width: radius * 1.5, height: radius * 1.5),
          paint,
        );
        break;
      case 3: // Diagonal Line 1
        canvas.drawLine(
          Offset(center.dx - radius, center.dy - radius),
          Offset(center.dx + radius, center.dy + radius),
          paint,
        );
        break;
      case 4: // Diagonal Line 2
        canvas.drawLine(
          Offset(center.dx + radius, center.dy - radius),
          Offset(center.dx - radius, center.dy + radius),
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}



// Game 2: Sports Matching Game
class SportsMatchingGame extends StatelessWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const SportsMatchingGame({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SportsGameScreen(
      onGameWon: onGameWon,
      difficulty: difficulty,
      gameDuration: gameDuration,
      gameStartTime: gameStartTime,
    );
  }
}

class SportsGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const SportsGameScreen({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _SportsGameScreenState createState() => _SportsGameScreenState();
}

class _SportsGameScreenState extends State<SportsGameScreen> {
  late List<Map<String, dynamic>> items;
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  bool _gameCompleted = false; // Flag to prevent multiple onGameWon calls
  final Map<String, GlobalKey> _dropBoxKeys = {}; // Track DropBox positions
  final Map<String, Offset> _dropBoxPositions = {};

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _initializeItems();
    _startGameTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateDropBoxPositions());
  }

  void _initializeItems() {
    items = [];
    if (widget.difficulty == 'Easy') {
      items = [
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
      ];
    } else if (widget.difficulty == 'Medium') {
      items = [
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'apple', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'leaf', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'grapes', 'matched': false, 'originalPosition': Offset.zero},
      ];
    } else if (widget.difficulty == 'Hard') {
      items = [
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'bat', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'ball', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'apple', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'leaf', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'grapes', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'orange', 'matched': false, 'originalPosition': Offset.zero},
        {'name': 'pear', 'matched': false, 'originalPosition': Offset.zero},
      ];
    }
    // Initialize GlobalKeys for DropBoxes
    for (var name in items.map((item) => item['name']).toSet()) {
      _dropBoxKeys[name] = GlobalKey();
    }
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0 && !_gameCompleted) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
          );
        }
      });
    });
  }

  void _updateDropBoxPositions() {
    _dropBoxPositions.clear();
    _dropBoxKeys.forEach((name, key) {
      final renderBox = key.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final position = renderBox.localToGlobal(Offset.zero);
        final size = renderBox.size;
        // Use center of DropBox for distance calculation
        _dropBoxPositions[name] = position + Offset(size.width / 2, size.height / 2);
      }
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Time Remaining: $timeDisplay',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1,
              children: items.asMap().entries.map((entry) {
                int index = entry.key;
                var item = entry.value;
                return item['matched'] == false
                    ? DraggableItem(
                  name: item['name'],
                  onDragEnd: (accepted, dropPosition) {
                    if (!accepted) {
                      setState(() {}); // Trigger rebuild to reset position
                    }
                    _handleDrop(item['name'], index, dropPosition);
                  },
                  index: index,
                  totalItems: items.length,
                )
                    : const SizedBox.shrink();
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.count(
            crossAxisCount: 4,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(), // Non-scrollable
            children: items
                .map((item) => item['name'])
                .toSet()
                .map((name) => DropBox(
              key: _dropBoxKeys[name],
              name: name,
              onAccept: (itemName, index) {
                // Update positions after each drop
                WidgetsBinding.instance.addPostFrameCallback((_) => _updateDropBoxPositions());
              },
            ))
                .toList(),
          ),
        ),
        if (items.every((item) => item['matched']) && !_gameCompleted)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Game Completed!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ),
      ],
    );
  }

  void _handleDrop(String itemName, int index, Offset dropPosition) {
    // Find the nearest DropBox with matching name
    String? nearestBoxName;
    double minDistance = double.infinity;

    _dropBoxPositions.forEach((boxName, position) {
      if (boxName == itemName) {
        final distance = (position - dropPosition).distance;
        if (distance < minDistance) {
          minDistance = distance;
          nearestBoxName = boxName;
        }
      }
    });

    if (nearestBoxName != null && minDistance < 100) { // Threshold for "near" drop
      setState(() {
        final item = items[index];
        item['matched'] = true;
        if (items.every((i) => i['matched']) && !_gameCompleted) {
          _gameCompleted = true;
          _gameTimer?.cancel();
          final timeTaken =
              (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
          widget.onGameWon(timeTaken);
        }
      });
    }
  }
}

class DraggableItem extends StatefulWidget {
  final String name;
  final Function(bool, Offset) onDragEnd;
  final int index;
  final int totalItems;

  const DraggableItem({
    required this.name,
    required this.onDragEnd,
    required this.index,
    required this.totalItems,
    Key? key,
  }) : super(key: key);

  @override
  _DraggableItemState createState() => _DraggableItemState();
}

class _DraggableItemState extends State<DraggableItem> with SingleTickerProviderStateMixin {
  Offset _position = Offset.zero;
  late AnimationController _controller;
  Animation<Offset>? _animation;
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _resetPosition() {
    if (_position != Offset.zero) {
      setState(() {
        _animation = Tween<Offset>(
          begin: _position,
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
        _controller.forward(from: 0).then((_) {
          setState(() {
            _position = Offset.zero;
            _animation = null;
          });
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gridWidth = constraints.maxWidth;
        final gridHeight = constraints.maxHeight;
        final rowCount = (widget.totalItems / 3).ceil();
        final initialPosition = Offset(
          (widget.index % 3) * (gridWidth / 3) + (gridWidth / 6) - 40,
          (widget.index ~/ 3) * (gridHeight / rowCount) + (gridHeight / rowCount / 2) - 40,
        );

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            Offset currentPosition = _animation?.value ?? (_isDragging ? _position : Offset.zero);
            return Transform.translate(
              offset: currentPosition,
              child: child,
            );
          },
          child: Draggable<String>(
            data: '${widget.name}-${widget.index}',
            feedback: Material(
              elevation: 4,
              borderRadius: BorderRadius.circular(12),
              child: _buildItem(widget.name, opacity: 0.7),
            ),
            childWhenDragging: Container(),
            child: _buildItem(widget.name),
            onDragStarted: () {
              setState(() {
                _isDragging = true;
              });
            },
            onDragEnd: (details) {
              setState(() {
                _isDragging = false;
                _position = details.offset - initialPosition;
                widget.onDragEnd(details.wasAccepted, details.offset);
                if (!details.wasAccepted) {
                  _resetPosition();
                }
              });
            },
          ),
        );
      },
    );
  }

  Widget _buildItem(String name, {double opacity = 1.0}) {
    return Opacity(
      opacity: opacity,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.indigo[100],
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _getIcon(name),
            const SizedBox(height: 5),
            Text(name, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Icon _getIcon(String name) {
    switch (name) {
      case 'bat':
        return const Icon(Icons.sports_cricket, size: 30, color: Colors.indigo);
      case 'ball':
        return const Icon(Icons.sports_baseball, size: 30, color: Colors.indigo);
      case 'apple':
        return const Icon(Icons.apple, size: 30, color: Colors.indigo);
      case 'leaf':
        return const Icon(Icons.eco, size: 30, color: Colors.indigo);
      case 'grapes':
        return const Icon(Icons.wine_bar, size: 30, color: Colors.indigo);
      case 'orange':
        return const Icon(Icons.local_dining, size: 30, color: Colors.indigo);
      case 'pear':
        return const Icon(Icons.emoji_food_beverage, size: 30, color: Colors.indigo);
      default:
        return const Icon(Icons.help, size: 30, color: Colors.indigo);
    }
  }
}

class DropBox extends StatelessWidget {
  final String name;
  final Function(String, int) onAccept;

  const DropBox({required this.name, required this.onAccept, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAccept: (data) => true, // Accept all drops to capture position
      onAccept: (data) {
        final parts = data!.split('-');
        final itemName = parts[0];
        final index = int.parse(parts[1]);
        onAccept(itemName, index);
      },
      builder: (context, candidateData, rejectedData) {
        Color borderColor = Colors.black26;
        if (candidateData.isNotEmpty) {
          final parts = candidateData.first!.split('-');
          final itemName = parts[0];
          borderColor = itemName == name ? Colors.green : Colors.red;
        }
        return Container(
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty && candidateData.first!.split('-')[0] == name
                ? Colors.green[100]
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _getSmallIcon(name),
              const SizedBox(height: 5),
              Text(name, style: const TextStyle(fontSize: 12)),
            ],
          ),
        );
      },
    );
  }

  Icon _getSmallIcon(String name) {
    switch (name) {
      case 'bat':
        return const Icon(Icons.sports_cricket, size: 20, color: Colors.indigo);
      case 'ball':
        return const Icon(Icons.sports_baseball, size: 20, color: Colors.indigo);
      case 'apple':
        return const Icon(Icons.apple, size: 20, color: Colors.indigo);
      case 'leaf':
        return const Icon(Icons.eco, size: 20, color: Colors.indigo);
      case 'grapes':
        return const Icon(Icons.wine_bar, size: 20, color: Colors.indigo);
      case 'orange':
        return const Icon(Icons.local_dining, size: 20, color: Colors.indigo);
      case 'pear':
        return const Icon(Icons.emoji_food_beverage, size: 20, color: Colors.indigo);
      default:
        return const Icon(Icons.help, size: 20, color: Colors.indigo);
    }
  }
}

// Game 3: Respiratory Symbol Match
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
    '★', '●', '▲', '■', '◆', '○', '△', '□', '◇', '✦',
    '✧', '♠', '♣', '♥', '♦', '♤', '♧', '♡', '♢', '☀',
    '☁', '☂', '☃', '☄', '⚡', '⚑'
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
            MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        return ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: constraints.maxHeight,
          ),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Time Remaining: $timeDisplay',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Match the respiratory symbols to their letters',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      5,
                          (index) => SymbolBox(symbol: challengePatterns[index]['symbol']),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      5,
                          (index) => InputBox(
                        controller: controllers[index],
                        focusNode: focusNodes[index],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: _checkAnswers,
                    child: const Text('Check Answers'),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Symbol Reference Guide',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: GridView.count(
                      crossAxisCount: 5,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: 1.2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: symbolMap.entries
                          .map((entry) => Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(8),
                          color: Colors.white,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(entry.value, style: const TextStyle(fontSize: 16)),
                            Text(entry.key, style: const TextStyle(fontSize: 9)),
                          ],
                        ),
                      ))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

// Game 4: Drawing Game
class ElephantGame extends StatelessWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const ElephantGame({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ElephantGameScreen(
      onGameWon: onGameWon,
      difficulty: difficulty,
      gameDuration: gameDuration,
      gameStartTime: gameStartTime,
    );
  }
}

class ElephantGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const ElephantGameScreen({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _ElephantGameScreenState createState() => _ElephantGameScreenState();
}

class _ElephantGameScreenState extends State<ElephantGameScreen> {
  final List<Offset> _drawnPoints = [];
  final double _threshold = 11.0;
  bool _completed = false;
  late int _gameTimeRemaining;
  Timer? _gameTimer;

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _startGameTimer();
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0 && !_completed) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
          );
        }
      });
    });
  }

  List<Offset> getOutline(Size size) {
    final List<Offset> outline = [];
    final cx = size.width / 2;
    final cy = size.height / 2;

    if (widget.difficulty == 'Easy') {
      outline.addAll(_arc(cx, cy, 100, 70, pi, 2 * pi)); // Body
      outline.addAll(_line(cx + 100, cy, cx + 110, cy + 40)); // Trunk start
      outline.addAll(_line(cx + 110, cy + 40, cx + 80, cy + 60)); // Trunk curve
      outline.addAll(_line(cx + 80, cy + 60, cx + 60, cy + 80)); // Trunk end
      outline.addAll(_line(cx + 60, cy + 80, cx + 60, cy + 120)); // Front leg
      outline.addAll(_line(cx + 60, cy + 120, cx + 40, cy + 120)); // Foot
      outline.addAll(_line(cx + 40, cy + 120, cx + 40, cy + 80)); // Leg up
      outline.addAll(_line(cx + 40, cy + 80, cx - 40, cy + 80)); // Back
      outline.addAll(_line(cx - 40, cy + 80, cx - 40, cy + 120)); // Back leg
      outline.addAll(_line(cx - 40, cy + 120, cx - 60, cy + 120)); // Foot
      outline.addAll(_line(cx - 60, cy + 120, cx - 60, cy + 80)); // Leg up
      outline.addAll(_line(cx - 60, cy + 80, cx - 100, cy + 40)); // Tail
      outline.addAll(_arc(cx - 110, cy + 20, 20, 20, pi / 2, pi)); // Ear
      outline.addAll(_line(cx - 130, cy + 20, cx - 100, cy)); // Ear to head
      outline.addAll(_line(cx - 100, cy, cx - 90, cy - 30)); // Head
      outline.addAll(_line(cx - 90, cy - 30, cx - 70, cy - 40)); // Forehead
      outline.addAll(_line(cx - 70, cy - 40, cx - 40, cy - 30)); // Head curve
      outline.addAll(_line(cx - 40, cy - 30, cx, cy)); // Back to body
    } else if (widget.difficulty == 'Medium') {
      outline.addAll(_line(cx - 100, cy + 100, cx + 100, cy + 100)); // Base
      outline.addAll(_line(cx + 100, cy + 100, cx + 100, cy - 50)); // Right wall
      outline.addAll(_line(cx + 100, cy - 50, cx, cy - 100)); // Right roof
      outline.addAll(_line(cx, cy - 100, cx - 100, cy - 50)); // Left roof
      outline.addAll(_line(cx - 100, cy - 50, cx - 100, cy + 100)); // Left wall
      outline.addAll(_line(cx - 50, cy + 100, cx - 50, cy + 50)); // Door left
      outline.addAll(_line(cx - 50, cy + 50, cx - 20, cy + 50)); // Door top
      outline.addAll(_line(cx - 20, cy + 50, cx - 20, cy + 100)); // Door right
      outline.addAll(_line(cx + 60, cy - 50, cx + 60, cy - 20)); // Chimney left
      outline.addAll(_line(cx + 60, cy - 20, cx + 80, cy - 20)); // Chimney top
      outline.addAll(_line(cx + 80, cy - 20, cx + 80, cy - 50)); // Chimney right
    } else if (widget.difficulty == 'Hard') {
      const radiusOuter = 100.0;
      const radiusInner = 40.0;
      for (int i = 0; i < 5; i++) {
        double angleOuter = (i * 72) * pi / 180;
        double angleInner = ((i * 72) + 36) * pi / 180;
        outline.add(Offset(
          cx + radiusOuter * cos(angleOuter),
          cy + radiusOuter * sin(angleOuter),
        ));
        outline.add(Offset(
          cx + radiusInner * cos(angleInner),
          cy + radiusInner * sin(angleInner),
        ));
      }
    }

    return outline;
  }

  List<Offset> _line(double x1, double y1, double x2, double y2, {int steps = 20}) {
    List<Offset> points = [];
    for (int i = 0; i <= steps; i++) {
      double t = i / steps;
      points.add(Offset(
        ui.lerpDouble(x1, x2, t)!,
        ui.lerpDouble(y1, y2, t)!,
      ));
    }
    return points;
  }

  List<Offset> _arc(double cx, double cy, double rx, double ry, double startAngle,
      double endAngle,
      {int steps = 30}) {
    List<Offset> points = [];
    for (int i = 0; i <= steps; i++) {
      double t = i / steps;
      double angle = ui.lerpDouble(startAngle, endAngle, t)!;
      points.add(Offset(
        cx + cos(angle) * rx,
        cy + sin(angle) * ry,
      ));
    }
    return points;
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (_completed) return;

    final touch = details.localPosition;
    final outline = getOutline(size);

    bool pointAdded = false;
    for (final point in outline) {
      if ((point - touch).distance < _threshold) {
        if (!_drawnPoints.contains(point)) {
          _drawnPoints.add(point);
          pointAdded = true;
        }
      }
    }

    if (pointAdded) {
      const completionThreshold = 1.0;
      if (_drawnPoints.length >= outline.length * completionThreshold) {
        setState(() {
          _completed = true;
          _gameTimer?.cancel();
          final timeTaken =
              (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
          widget.onGameWon(timeTaken);
        });
      }
      setState(() {});
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    String shapeName =
    widget.difficulty == 'Easy' ? 'elephant' : widget.difficulty == 'Medium' ? 'house' : 'star';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Time Remaining: $timeDisplay',
                style:
                const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              const SizedBox(height: 16),
              Text(
                'Trace the outline for object',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              if (_completed)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Completed!',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(builder: (_, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return Stack(
              children: [
                GestureDetector(
                  onPanUpdate: _completed ? null : (details) => _handlePanUpdate(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: ElephantPainter(
                      outline: getOutline(size),
                      drawnPoints: _drawnPoints,
                    ),
                  ),
                ),
              ],
            );
          }),
        ),
      ],
    );
  }
}

class ElephantPainter extends CustomPainter {
  final List<Offset> outline;
  final List<Offset> drawnPoints;

  const ElephantPainter({required this.outline, required this.drawnPoints});

  @override
  void paint(Canvas canvas, Size size) {
    final paintGrey = Paint()
      ..color = Colors.grey
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    final paintIndigo = Paint()
      ..color = Colors.indigo
      ..strokeWidth = 4.0
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < outline.length - 1; i++) {
      if (!drawnPoints.contains(outline[i]) || !drawnPoints.contains(outline[i + 1])) {
        canvas.drawLine(outline[i], outline[i + 1], paintGrey);
      }
    }

    List<Offset> drawnSegment = [];
    for (int i = 0; i < outline.length - 1; i++) {
      if (drawnPoints.contains(outline[i]) && drawnPoints.contains(outline[i + 1])) {
        drawnSegment.add(outline[i]);
        drawnSegment.add(outline[i + 1]);
      } else {
        if (drawnSegment.isNotEmpty) {
          for (int j = 0; j < drawnSegment.length - 1; j++) {
            canvas.drawLine(drawnSegment[j], drawnSegment[j + 1], paintIndigo);
          }
          drawnSegment.clear();
        }
      }
    }
    if (drawnSegment.isNotEmpty) {
      for (int j = 0; j < drawnSegment.length - 1; j++) {
        canvas.drawLine(drawnSegment[j], drawnSegment[j + 1], paintIndigo);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}



// Game 5: Color Drawing Game
class ColorDrawingGame extends StatelessWidget {
  final Function(int) onGameWon;
  final int gameDuration;
  final int gameStartTime;

  const ColorDrawingGame({
    required this.onGameWon,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ColorDrawingGameScreen(
      onGameWon: onGameWon,
      gameDuration: gameDuration,
      gameStartTime: gameStartTime,
    );
  }
}

class ColorDrawingGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final int gameDuration;
  final int gameStartTime;

  const ColorDrawingGameScreen({
    required this.onGameWon,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _ColorDrawingGameScreenState createState() => _ColorDrawingGameScreenState();
}

class _ColorDrawingGameScreenState extends State<ColorDrawingGameScreen> {
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  bool _completed = false;
  Map<String, Color?> _sectionColors = {
    'roof': null,
    'walls': null,
    'door': null,
  };
  Color? _selectedColor;
  List<Color> _availableColors = [
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.yellow,
    Colors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _startGameTimer();
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0 && !_completed) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => const Scaffold(
                body: Center(child: Text('Time Up! Game Over')),
              ),
            ),
          );
        }
      });
    });
  }

  void _handleColorDrop(String section, Color color) {
    setState(() {
      _sectionColors[section] = color;
      _checkCompletion();
    });
  }

  void _checkCompletion() {
    if (_sectionColors.values.every((color) => color != null)) {
      setState(() {
        _completed = true;
        _gameTimer?.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final timeTaken =
              (DateTime.now().millisecondsSinceEpoch ~/ 1000) -
                  widget.gameStartTime;
          widget.onGameWon(timeTaken);
        });
      });
    }
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Time Remaining: $timeDisplay',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Drag colors to fill the house sections',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight * 0.6);
              return Column(
                children: [
                  SizedBox(
                    height: size.height,
                    child: CustomPaint(
                      size: size,
                      painter: HousePainter(
                        roofColor: _sectionColors['roof'],
                        wallsColor: _sectionColors['walls'],
                        doorColor: _sectionColors['door'],
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: size.height * 0.1,
                            left: size.width * 0.4,
                            child: DropTargetSection(
                              section: 'roof',
                              onAccept: (color) => _handleColorDrop('roof', color),
                              width: size.width * 0.2,
                              height: size.height * 0.2,
                            ),
                          ),
                          Positioned(
                            top: size.height * 0.3,
                            left: size.width * 0.3,
                            child: DropTargetSection(
                              section: 'walls',
                              onAccept: (color) => _handleColorDrop('walls', color),
                              width: size.width * 0.4,
                              height: size.height * 0.4,
                            ),
                          ),
                          Positioned(
                            top: size.height * 0.7,
                            left: size.width * 0.45,
                            child: DropTargetSection(
                              section: 'door',
                              onAccept: (color) => _handleColorDrop('door', color),
                              width: size.width * 0.1,
                              height: size.height * 0.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: _availableColors
                        .map((color) => DraggableColor(
                      color: color,
                      onSelect: (c) => setState(() => _selectedColor = c),
                    ))
                        .toList(),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class HousePainter extends CustomPainter {
  final Color? roofColor;
  final Color? wallsColor;
  final Color? doorColor;

  const HousePainter({
    this.roofColor,
    this.wallsColor,
    this.doorColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Roof
    final roofPath = Path()
      ..moveTo(cx - 100, cy - 50)
      ..lineTo(cx, cy - 150)
      ..lineTo(cx + 100, cy - 50)
      ..close();
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = roofColor ?? Colors.grey[300]!
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      roofPath,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Walls
    final wallsPath = Path()
      ..moveTo(cx - 100, cy - 50)
      ..lineTo(cx - 100, cy + 150)
      ..lineTo(cx + 100, cy + 150)
      ..lineTo(cx + 100, cy - 50)
      ..close();
    canvas.drawPath(
      wallsPath,
      Paint()
        ..color = wallsColor ?? Colors.grey[300]!
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      wallsPath,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Door
    final doorPath = Path()
      ..moveTo(cx - 20, cy + 50)
      ..lineTo(cx - 20, cy + 150)
      ..lineTo(cx + 20, cy + 150)
      ..lineTo(cx + 20, cy + 50)
      ..close();
    canvas.drawPath(
      doorPath,
      Paint()
        ..color = doorColor ?? Colors.grey[300]!
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      doorPath,
      Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DraggableColor extends StatelessWidget {
  final Color color;
  final Function(Color) onSelect;

  const DraggableColor({
    required this.color,
    required this.onSelect,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Draggable<Color>(
      data: color,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black),
          ),
        ),
      ),
      childWhenDragging: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black),
        ),
      ),
      child: GestureDetector(
        onTap: () => onSelect(color),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.black),
          ),
        ),
      ),
    );
  }
}

class DropTargetSection extends StatelessWidget {
  final String section;
  final Function(Color) onAccept;
  final double width;
  final double height;

  const DropTargetSection({
    required this.section,
    required this.onAccept,
    required this.width,
    required this.height,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DragTarget<Color>(
      onAccept: (color) => onAccept(color),
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty
                ? Colors.green[100]
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              section,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }
}