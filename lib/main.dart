import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:confetti/confetti.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:vector_math/vector_math_64.dart' show Vector4, Matrix4;

// Main application entry point
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final bool isFirstTime = prefs.getBool('isFirstTime') ?? true;
  runApp(GameHubApp(isFirstTime: isFirstTime));
}

class GameHubApp extends StatelessWidget {
  final bool isFirstTime;

  const GameHubApp({required this.isFirstTime, Key? key}) : super(key: key);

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
      home: isFirstTime ? const OnboardingScreen() : const LevelSelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// OnboardingScreen
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String? _selectedGender;
  String? _errorMessage;

  final List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _submitDetails() async {
    if (_nameController.text.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your name';
      });
      return;
    }
    final ageText = _ageController.text.trim();
    if (ageText.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your age';
      });
      return;
    }
    final age = int.tryParse(ageText);
    if (age == null || age < 3 || age > 10) {
      setState(() {
        _errorMessage = 'Please enter an age between 3 and 10';
      });
      return;
    }
    if (_selectedGender == null) {
      setState(() {
        _errorMessage = 'Please select your gender';
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isFirstTime', false);
    await prefs.setString('name', _nameController.text.trim());
    await prefs.setString('age', ageText);
    await prefs.setString('gender', _selectedGender!);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.indigo[300]!, Colors.indigo[800]!],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Welcome to Game Hub!',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 40),
                            TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: 'Name',
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                errorText: _errorMessage != null && _nameController.text.trim().isEmpty
                                    ? _errorMessage
                                    : null,
                              ),
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.name,
                              textCapitalization: TextCapitalization.words,
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _ageController,
                              decoration: InputDecoration(
                                labelText: 'Age (3-10 years)',
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                errorText: _errorMessage != null &&
                                    (_ageController.text.trim().isEmpty ||
                                        int.tryParse(_ageController.text.trim()) == null ||
                                        int.parse(_ageController.text.trim()) < 3 ||
                                        int.parse(_ageController.text.trim()) > 10)
                                    ? _errorMessage
                                    : null,
                              ),
                              style: const TextStyle(color: Colors.white),
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(2),
                              ],
                            ),
                            const SizedBox(height: 20),
                            DropdownButtonFormField<String>(
                              value: _selectedGender,
                              decoration: InputDecoration(
                                labelText: 'Gender',
                                labelStyle: const TextStyle(color: Colors.white70),
                                filled: true,
                                fillColor: Colors.white.withOpacity(0.2),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                errorText: _errorMessage != null && _selectedGender == null
                                    ? _errorMessage
                                    : null,
                              ),
                              dropdownColor: Colors.indigo[600],
                              style: const TextStyle(color: Colors.white),
                              items: _genders.map((gender) {
                                return DropdownMenuItem(
                                  value: gender,
                                  child: Text(gender),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedGender = value;
                                  _errorMessage = null;
                                });
                              },
                            ),
                            const SizedBox(height: 20),
                            if (_errorMessage != null &&
                                !(_nameController.text.trim().isEmpty ||
                                    _ageController.text.trim().isEmpty ||
                                    (int.tryParse(_ageController.text.trim()) == null ||
                                        int.parse(_ageController.text.trim()) < 3 ||
                                        int.parse(_ageController.text.trim()) > 10) ||
                                    _selectedGender == null))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: Colors.red, fontSize: 16),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            const SizedBox(height: 20),
                            ElevatedButton(
                              onPressed: _submitDetails,
                              child: const Text('Submit'),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

// ProfileScreen
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  Future<Map<String, String>> _loadUserDetails() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'name': prefs.getString('name') ?? 'Unknown',
      'age': prefs.getString('age') ?? 'Unknown',
      'gender': prefs.getString('gender') ?? 'Unknown',
    };
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          backgroundColor: Colors.indigo[200],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.indigo[200]!, Colors.indigo[400]!],
            ),
          ),
          child: FutureBuilder<Map<String, String>>(
            future: _loadUserDetails(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final userDetails = snapshot.data ?? {};
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Your Profile',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 40),
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Name: ${userDetails['name']}',
                              style: const TextStyle(fontSize: 20, color: Colors.indigo),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Age: ${userDetails['age']}',
                              style: const TextStyle(fontSize: 20, color: Colors.indigo),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Gender: ${userDetails['gender']}',
                              style: const TextStyle(fontSize: 20, color: Colors.indigo),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text('Back'),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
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
    date: json['date'] as String,
    gameTimes: (json['gameTimes'] as Map<String, dynamic>).map(
          (game, times) => MapEntry(
        game,
        (times as Map<String, dynamic>).map(
              (difficulty, time) => MapEntry(difficulty, time as int),
        ),
      ),
    ),
    totalSeconds: json['totalSeconds'] as int,
  );
}

// Level Selection Screen
class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Game Hub'),
        backgroundColor: Colors.indigo[200],
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            tooltip: 'View Profile',
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.indigo[200]!, Colors.indigo[400]!],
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
                    MaterialPageRoute(builder: (context) => GameReportScreen()),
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

  Widget _buildLevelButton(BuildContext context, String level, int patternCount,
      int revealTime, int gameDuration) {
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

// AnimationScreen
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
    print('Starting AnimationScreen with path: ${widget.animationPath}');
    _timer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        print('Animation complete, calling onAnimationComplete');
        widget.onAnimationComplete();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    print('Disposing AnimationScreen');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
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
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  setState(() {
                    _errorMessage = 'Failed to load GIF: $error';
                  });
                }
              });
              return Container();
            },
          ),
        ),
      ),
    );
  }
}

class GameReportScreen extends StatefulWidget {
  const GameReportScreen({Key? key}) : super(key: key);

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
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Game Performance Reports', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.blue[200],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue[100]!, Colors.purple[100]!],
            ),
          ),
          child: _gameReports.isEmpty
              ? const Center(
            child: Text(
              'No reports available yet',
              style: TextStyle(fontSize: 20, color: Colors.grey),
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
                color: Colors.white,
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Date: ${report.date}',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple[300]),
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
                            decoration: BoxDecoration(color: Colors.grey[100]),
                            children: [
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text('Game',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple[300])))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text('Easy',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple[300])))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text('Medium',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple[300])))),
                              TableCell(
                                  child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Text('Hard',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple[300])))),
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
                                        child: Text(gameName,
                                            style: TextStyle(
                                                color: Colors.purple[300])))),
                                TableCell(
                                    child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                            times['Easy'] != null && times['Easy']! > 0
                                                ? '${times['Easy']}s'
                                                : '-',
                                            style: TextStyle(
                                                color: Colors.grey[800])))),
                                TableCell(
                                    child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                            times['Medium'] != null && times['Medium']! > 0
                                                ? '${times['Medium']}s'
                                                : '-',
                                            style: TextStyle(
                                                color: Colors.grey[800])))),
                                TableCell(
                                    child: Padding(
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                            times['Hard'] != null && times['Hard']! > 0
                                                ? '${times['Hard']}s'
                                                : '-',
                                            style: TextStyle(
                                                color: Colors.grey[800])))),
                              ],
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Total Time: $totalMinutes min $totalSeconds sec',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.purple[300]),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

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
      'widget': (Function(int) onGameWon, int patternCount, int revealTime,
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
      'widget': (Function(int) onGameWon, int _, int __, String difficulty,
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
      'widget': (Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          RespiratoryGameScreen(
            onGameWon: onGameWon,
            gameDuration: duration,
            difficulty: difficulty,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation2.gif',
    },
    {
      'title': 'Drawing Game',
      'widget': (Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          ElephantGameScreen(
            onGameWon: onGameWon,
            difficulty: difficulty,
            gameDuration: duration,
            gameStartTime: startTime,
          ),
      'animation': 'assets/animations/animation3.gif',
    },
    {
      'title': 'Color Matching Game',
      'widget': (Function(int) onGameWon, int _, int __, String difficulty,
          int duration, int startTime) =>
          ColorDrawingGameScreen(
            onGameWon: onGameWon,
            gameDuration: duration,
            gameStartTime: startTime,
            difficulty: difficulty,
          ),
      'animation': 'assets/animations/animation4.gif',
    },
  ];

  void _onGameWon(int timeTaken) {
    print('Game ${_currentGameIndex + 1} won! Time taken: $timeTaken seconds, Setting _gameWon to true');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _gameWon = true;
        _gameTimes['game${_currentGameIndex + 1}']!.add(timeTaken);
      });
      print('Post-frame: _gameWon set to $_gameWon for Game ${_currentGameIndex + 1}');
      _saveGameReport(); // Save immediately after game win
    });
  }

  Future<void> _saveGameReport() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final date = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

    // Initialize game times with all difficulties set to 0
    Map<String, Map<String, int>> gameTimes = {
      'game1': {'Easy': 0, 'Medium': 0, 'Hard': 0},
      'game2': {'Easy': 0, 'Medium': 0, 'Hard': 0},
      'game3': {'Easy': 0, 'Medium': 0, 'Hard': 0},
      'game4': {'Easy': 0, 'Medium': 0, 'Hard': 0},
      'game5': {'Easy': 0, 'Medium': 0, 'Hard': 0},
    };

    // Update game times for the current difficulty
    _gameTimes.forEach((game, times) {
      if (times.isNotEmpty) {
        gameTimes[game]![widget.selectedDifficulty] = times.last;
      }
    });

    // Calculate total seconds for the current session
    int totalSeconds = _gameTimes.values.fold<int>(
        0, (sum, times) => sum + (times.isNotEmpty ? times.last : 0));

    // Load existing reports
    final reportsJson = prefs.getString('game_reports') ?? '[]';
    final List<dynamic> reportsList = jsonDecode(reportsJson);
    List<GameTimeData> reports =
    reportsList.map((json) => GameTimeData.fromJson(json)).toList();

    // Check if a report exists for the current date
    int existingReportIndex = reports.indexWhere((report) => report.date == date);

    if (existingReportIndex != -1) {
      // Update existing report
      GameTimeData existingReport = reports[existingReportIndex];
      Map<String, Map<String, int>> updatedGameTimes = existingReport.gameTimes;

      // Update the specific game's time for the current difficulty
      _gameTimes.forEach((game, times) {
        if (times.isNotEmpty) {
          updatedGameTimes[game]![widget.selectedDifficulty] = times.last;
        }
      });

      // Recalculate total seconds based on all non-zero times in updatedGameTimes
      int updatedTotalSeconds = updatedGameTimes.values.fold<int>(
          0,
              (sum, times) =>
          sum +
              times.values.fold<int>(0, (innerSum, time) => innerSum + time));

      // Create updated report
      final updatedReport = GameTimeData(
        date: date,
        gameTimes: updatedGameTimes,
        totalSeconds: updatedTotalSeconds,
      );

      // Replace the existing report
      reports[existingReportIndex] = updatedReport;
    } else {
      // Create a new report
      final gameReport = GameTimeData(
        date: date,
        gameTimes: gameTimes,
        totalSeconds: totalSeconds,
      );
      reports.add(gameReport);
    }

    // Save updated reports
    await prefs.setString(
        'game_reports', jsonEncode(reports.map((r) => r.toJson()).toList()));
    print(
        'Game report ${existingReportIndex != -1 ? 'updated' : 'saved'} for ${widget.selectedDifficulty} on $date: ${jsonEncode(reports.last.toJson())}');
  }

  void _onSelectLevel(String level, int patternCount, int revealTime, int gameDuration) {
    print('Selected level: $level');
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
  }

  void _showCompletionScreen() {
    print('Navigating to CompletionScreen');
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => CompletionScreen(
          difficulty: widget.selectedDifficulty,
          gameTimes: _gameTimes,
          onSelectLevel: _onSelectLevel,
        ),
      ),
    );
  }

  void _nextGame() {
    print('Next game triggered, current index: $_currentGameIndex');
    final nextIndex = _currentGameIndex + 1;
    if (nextIndex >= _games.length) {
      print('All games completed, showing completion screen');
      _showCompletionScreen();
      return;
    }

    final animationPath = _games[nextIndex]['animation'];
    if (animationPath != null) {
      print('Pushing AnimationScreen with path: $animationPath');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnimationScreen(
            animationPath: animationPath,
            onAnimationComplete: () {
              print('Animation complete, moving to game ${nextIndex + 1}');
              Navigator.pop(context);
              setState(() {
                _currentGameIndex = nextIndex;
                _gameWon = false;
                _currentGameStartTime =
                    DateTime.now().millisecondsSinceEpoch ~/ 1000;
              });
              print('After animation: _gameWon reset to $_gameWon, index: $_currentGameIndex');
            },
          ),
        ),
      );
    } else {
      print('No animation, moving directly to game ${nextIndex + 1}');
      setState(() {
        _currentGameIndex = nextIndex;
        _gameWon = false;
        _currentGameStartTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      });
      print('Direct transition: _gameWon reset to $_gameWon, index: $_currentGameIndex');
    }
  }

  // void _navigateToLevelSelection() {
  //   Navigator.pushReplacement(
  //     context,
  //     MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    if (_currentGameIndex >= _games.length) {
      return Container();
    }

    final currentGame = _games[_currentGameIndex];
    final gameWidget = currentGame['widget'](
      _onGameWon,
      widget.initialPatternCount,
      widget.initialRevealTime,
      widget.selectedDifficulty,
      widget.gameDuration,
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );

    print('Building HomeScreen, Game: ${currentGame['title']}, _gameWon: $_gameWon');

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            currentGame['title'],
            style: const TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.blue[200],
          elevation: 2,
          actions: [
            IconButton(
              icon: Icon(
                Icons.assessment,
                color: Colors.purple[300],
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) =>  GameReportScreen()),
                );
              },
              tooltip: 'View Game Reports',
            ),
          ],
        ),
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.blue[100]!,
                    Colors.purple[100]!,
                  ],
                ),
              ),
              child: gameWidget,
            ),
            if (_gameWon)
              Center(
                child: AnimatedOpacity(
                  opacity: _gameWon ? 1.0 : 0.0,
                  duration: const Duration(milliseconds: 500),
                  child: ElevatedButton(
                    onPressed: _nextGame,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 20),
                      textStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    child: const Text('Next Game'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// CompletionScreen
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
    final screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.transparent, // Transparent Scaffold
        appBar: AppBar(
          title: const Text('Game Hub', style: TextStyle(color: Colors.white)),
          backgroundColor: Colors.blue[200],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.blue[100]!, Colors.purple[100]!],
            ),
          ),
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: screenHeight - kToolbarHeight - MediaQuery.of(context).padding.top,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Congratulations! You completed $difficulty!',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Game Times:',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: screenHeight * 0.4, // Limit table height
                      ),
                      child: Card(
                        color: Colors.white,
                        child: SingleChildScrollView(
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
                                  decoration: BoxDecoration(color: Colors.grey[100]),
                                  children: [
                                    TableCell(
                                        child: Padding(
                                            padding: EdgeInsets.all(8),
                                            child: Text('Game',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.purple[300])))),
                                    ...List.generate(
                                        5,
                                            (i) => TableCell(
                                          child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text('Run ${i + 1}',
                                                  style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.purple[300]))),
                                        )),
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
                                              child: Text(gameName,
                                                  style: TextStyle(
                                                      color: Colors.purple[300])))),
                                      ...List.generate(5, (i) {
                                        final times =
                                            gameTimes['game${gameIndex + 1}'] ?? [];
                                        return TableCell(
                                            child: Padding(
                                                padding: const EdgeInsets.all(8),
                                                child: Text(
                                                    times.length > i ? '${times[i]}s' : '-',
                                                    style: TextStyle(
                                                        color: Colors.grey[800]))));
                                      }),
                                    ],
                                  );
                                }),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Total Time: $totalMinutes min $remainingSeconds sec',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.purple[300],
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (difficulty == 'Easy') // Button for Easy completion
                      _buildLevelButton(context, 'Medium', 3, 8, 180),
                    if (difficulty == 'Medium') // Button for Medium completion
                      _buildLevelButton(context, 'Hard', 5, 6, 90),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const LevelSelectionScreen()),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple[200],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                        textStyle: const TextStyle(fontSize: 18),
                      ),
                      child: const Text('Back to Level Selection'),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelButton(BuildContext context, String level, int patternCount,
      int revealTime, int gameDuration) {
    return ElevatedButton(
      onPressed: () {
        onSelectLevel(level, patternCount, revealTime, gameDuration);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.purple[200],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
        textStyle: const TextStyle(fontSize: 18),
      ),
      child: Text('Try $level'),
    );
  }
}

// CongratulationsScreen
class CongratulationsScreen extends StatefulWidget {
  final Map<String, List<int>> gameTimes;

  const CongratulationsScreen({required this.gameTimes, Key? key})
      : super(key: key);

  @override
  _CongratulationsScreenState createState() => _CongratulationsScreenState();
}

class _CongratulationsScreenState extends State<CongratulationsScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 10));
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

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LevelSelectionScreen()),
        );
        return false;
      },
      child: Scaffold(
        body: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue[100]!, Colors.purple[100]!],
                ),
              ),
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Text(
                        'Congratulations!',
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(blurRadius: 10, color: Colors.grey)
                          ],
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
                        color: Colors.white,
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
                                decoration: BoxDecoration(color: Colors.grey[100]),
                                children: [
                                  TableCell(
                                      child: Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Text('Game',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.purple[300])))),
                                  ...List.generate(
                                      5,
                                          (i) => TableCell(
                                        child: Padding(
                                            padding: const EdgeInsets.all(8),
                                            child: Text('Run ${i + 1}',
                                                style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.purple[300]))),
                                      )),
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
                                            child: Text(gameName,
                                                style: TextStyle(
                                                    color: Colors.purple[300])))),
                                    ...List.generate(5, (i) {
                                      final times =
                                          widget.gameTimes['game${gameIndex + 1}'] ??
                                              [];
                                      return TableCell(
                                          child: Padding(
                                              padding: const EdgeInsets.all(8),
                                              child: Text(
                                                  times.length > i
                                                      ? '${times[i]}s'
                                                      : '-',
                                                  style: TextStyle(
                                                      color: Colors.grey[800]))));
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
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple[300],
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
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple[200],
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                          textStyle: const TextStyle(fontSize: 20),
                        ),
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
                  Colors.blue,
                  Colors.purple,
                  Colors.pink,
                  Colors.yellow,
                  Colors.green,
                ],
              ),
            ),
          ],
        ),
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
                (DateTime.now().millisecondsSinceEpoch ~/ 1000) -
                    widget.gameStartTime;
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

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.4,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const Text(
                  'Flip Tiles Game',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo,
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    'Time Remaining: $timeDisplay',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.indigo,
                    ),
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FlipTile extends StatelessWidget {
  final bool isFlipped;
  final int patternId;
  final VoidCallback onTap;

  const FlipTile({
    required this.isFlipped,
    required this.patternId,
    required this.onTap,
    Key? key,
  }) : super(key: key);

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
          width: 60,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.indigo[400],
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(2, 2),
              ),
            ],
          ),
          child: Center(
            child: CustomPaint(
              size: const Size(30, 30),
              painter: PatternPainter(patternId: patternId),
            ),
          ),
        )
            : Container(
          key: const ValueKey(false),
          width: 60,
          height: 70,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 4,
                offset: Offset(2, 2),
              ),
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
          Rect.fromCenter(
              center: center, width: radius * 1.5, height: radius * 1.5),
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
  bool _gameCompleted = false;
  final Map<String, GlobalKey> _dropBoxKeys = {};
  final Map<String, Offset> _dropBoxPositions = {};
  late int _numDropBoxes;
  late List<String> _itemTypes;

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
    Random rand = Random();

    if (widget.difficulty == 'Easy') {
      _numDropBoxes = 2;
      _itemTypes = ['bat', 'ball'];
      List<String> itemNames =
          List.generate(3, (_) => 'ball') + List.generate(2, (_) => 'bat');
      itemNames.shuffle(rand);
      items = itemNames
          .map((name) => {
        'name': name,
        'matched': false,
        'originalPosition': Offset.zero
      })
          .toList();
    } else if (widget.difficulty == 'Medium') {
      _numDropBoxes = 3;
      _itemTypes = ['bat', 'ball', 'apple'];
      List<String> itemNames = List.generate(3, (_) => 'ball') +
          List.generate(2, (_) => 'bat') +
          List.generate(2, (_) => 'apple');
      itemNames.shuffle(rand);
      items = itemNames
          .map((name) => {
        'name': name,
        'matched': false,
        'originalPosition': Offset.zero
      })
          .toList();
    } else if (widget.difficulty == 'Hard') {
      _numDropBoxes = 4;
      _itemTypes = ['bat', 'ball', 'apple', 'leaf'];
      List<String> itemNames = List.generate(3, (_) => 'ball') +
          List.generate(3, (_) => 'bat') +
          List.generate(2, (_) => 'apple') +
          List.generate(2, (_) => 'leaf');
      itemNames.shuffle(rand);
      items = itemNames
          .map((name) => {
        'name': name,
        'matched': false,
        'originalPosition': Offset.zero
      })
          .toList();
    }

    for (var name in _itemTypes) {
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
        _dropBoxPositions[name] =
            position + Offset(size.width / 2, size.height / 2);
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
            style: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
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
                      setState(() {});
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
            crossAxisCount: _numDropBoxes,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: _itemTypes
                .map((name) => DropBox(
              key: _dropBoxKeys[name],
              name: name,
              onAccept: (itemName, index) {
                WidgetsBinding.instance
                    .addPostFrameCallback((_) => _updateDropBoxPositions());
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
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ),
      ],
    );
  }

  void _handleDrop(String itemName, int index, Offset dropPosition) {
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

    if (nearestBoxName != null && minDistance < 100) {
      setState(() {
        final item = items[index];
        item['matched'] = true;
        if (items.every((i) => i['matched']) && !_gameCompleted) {
          _gameCompleted = true;
          _gameTimer?.cancel();
          final timeTaken =
              (DateTime.now().millisecondsSinceEpoch ~/ 1000) -
                  widget.gameStartTime;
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

class _DraggableItemState extends State<DraggableItem>
    with SingleTickerProviderStateMixin {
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
          (widget.index ~/ 3) * (gridHeight / rowCount) +
              (gridHeight / rowCount / 2) -
              40,
        );

        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            Offset currentPosition =
                _animation?.value ?? (_isDragging ? _position : Offset.zero);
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
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
          ],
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
      default:
        return const Icon(Icons.help, size: 30, color: Colors.indigo);
    }
  }
}

class DropBox extends StatelessWidget {
  final String name;
  final Function(String, int) onAccept;

  const DropBox({required this.name, required this.onAccept, Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onWillAccept: (data) => true,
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
            color: candidateData.isNotEmpty &&
                candidateData.first!.split('-')[0] == name
                ? Colors.green[100]
                : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))
            ],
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
      default:
        return const Icon(Icons.help, size: 20, color: Colors.indigo);
    }
  }
}

// Game 3: Respiratory Symbol Match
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
  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;
  Map<String, String> symbolMap = {};
  final List<String> symbolPool = [
    '★', '●', '▲', '■', '◆', '○', '△', '□', '◇', '✦',
    '✧', '♠', '♣', '♥', '♦', '♤', '♧', '♡', '♢', '☀',
    '☁', '☂', '☃', '☄', '⚡', '⚑'
  ];
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  late int _wordLength;
  late String _selectedWord;
  final List<String> fourLetterWords = [
    'deer', 'cake', 'fish', 'bird', 'tree', 'moon', 'star', 'book',
    'rose', 'wind', 'fire', 'snow', 'lake', 'hill'
  ];
  final List<String> fiveLetterWords = [
    'apple', 'tiger', 'lemon', 'zebra', 'grape', 'mango', 'shark', 'peach',
    'horse', 'berry', 'snake', 'olive', 'eagle', 'cherry'
  ];
  final List<String> sevenLetterWords = [
    'rainbow', 'giraffe', 'dolphin', 'penguin', 'butterfly', 'volcano',
    'glacier', 'sunrise', 'tornado', 'compass', 'lantern', 'pyramid',
    'diamond', 'horizon'
  ];

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _setWordLength();
    controllers = List.generate(_wordLength, (_) => TextEditingController());
    focusNodes = List.generate(_wordLength, (_) => FocusNode());
    _selectWord();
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

  void _setWordLength() {
    switch (widget.difficulty) {
      case 'Easy':
        _wordLength = 4;
        break;
      case 'Medium':
        _wordLength = 5;
        break;
      case 'Hard':
        _wordLength = 7;
        break;
      default:
        _wordLength = 5;
    }
  }

  void _selectWord() {
    Random rand = Random();
    switch (widget.difficulty) {
      case 'Easy':
        _selectedWord = fourLetterWords.isNotEmpty
            ? fourLetterWords[rand.nextInt(fourLetterWords.length)]
            : 'deer';
        break;
      case 'Medium':
        _selectedWord = fiveLetterWords.isNotEmpty
            ? fiveLetterWords[rand.nextInt(fiveLetterWords.length)]
            : 'apple';
        break;
      case 'Hard':
        _selectedWord = sevenLetterWords.isNotEmpty
            ? sevenLetterWords[rand.nextInt(sevenLetterWords.length)]
            : 'rainbow';
        break;
      default:
        _selectedWord = 'apple';
    }
  }

  void _generateSymbols() {
    List<String> shuffledSymbols = List.from(symbolPool)..shuffle();
    symbolMap.clear();
    List<String> allLetters = 'abcdefghijklmnopqrstuvwxyz'.split('');
    for (int i = 0; i < allLetters.length; i++) {
      symbolMap[allLetters[i]] = shuffledSymbols[i];
    }
  }

  void _generateChallenge() {
    List<String> wordLetters = _selectedWord.split('');
    challengePatterns = List.generate(_wordLength, (index) => {
      'letter': wordLetters[index],
      'symbol': symbolMap[wordLetters[index]] ?? '★',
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
    // Validate that all inputs have exactly one alphabetic character
    for (int i = 0; i < controllers.length; i++) {
      String input = controllers[i].text.trim();
      if (input.length != 1 || !RegExp(r'^[a-zA-Z]$').hasMatch(input)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please enter one letter in each of the $_wordLength boxes to form a $_wordLength-letter word!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    bool allCorrect = true;
    List<String> wordLetters = _selectedWord.split('');
    for (int i = 0; i < _wordLength; i++) {
      if (controllers[i].text.toLowerCase() != wordLetters[i]) {
        allCorrect = false;
        break;
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(allCorrect ? 'Correct! The word is $_selectedWord!' : 'Try Again!'),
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
        // Calculate dynamic input box width
        final availableWidth = constraints.maxWidth - 32; // Account for 16px padding on each side
        const minBoxWidth = 40.0; // Minimum width for usability
        const maxBoxWidth = 60.0; // Maximum width to match original design
        const spacing = 8.0; // Fixed spacing between boxes
        final totalSpacing = spacing * (_wordLength - 1);
        final maxTotalBoxWidth = availableWidth - totalSpacing;
        final boxWidth = (maxTotalBoxWidth / _wordLength).clamp(minBoxWidth, maxBoxWidth);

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
                  Text(
                    'Match the symbols to form a $_wordLength-letter word',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _wordLength,
                          (index) => Padding(
                        padding: EdgeInsets.only(right: index < _wordLength - 1 ? spacing : 0),
                        child: SymbolBox(
                          symbol: challengePatterns[index]['symbol'],
                          width: boxWidth, // Pass dynamic width
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _wordLength,
                          (index) => Padding(
                        padding: EdgeInsets.only(right: index < _wordLength - 1 ? spacing : 0),
                        child: InputBox(
                          controller: controllers[index],
                          focusNode: focusNodes[index],
                          width: boxWidth, // Pass dynamic width
                        ),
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
  final double width; // Add width parameter

  const SymbolBox({this.symbol, required this.width, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width, // Keep square shape
      decoration: BoxDecoration(
        color: Colors.indigo[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.indigo),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2))],
      ),
      child: Center(
        child: Text(
          symbol ?? '',
          style: TextStyle(fontSize: width * 0.4), // Scale font size with width
        ),
      ),
    );
  }
}

class InputBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final double width; // Add width parameter

  const InputBox({
    required this.controller,
    required this.focusNode,
    required this.width,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: width, // Keep square shape
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        maxLength: 1,
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: width * 0.33, color: Colors.indigo), // Scale font size
        keyboardType: TextInputType.text,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z]')), // Only letters
          LengthLimitingTextInputFormatter(1), // Enforce single character
        ],
        textCapitalization: TextCapitalization.none,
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

  List<List<Offset>> getOutlines(Size size) {
    final List<List<Offset>> outlines = [];
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Scale based on difficulty
    double scale = widget.difficulty == 'Easy' ? 1.0 : widget.difficulty == 'Medium' ? 0.9 : 0.8;

    // Balloon 1 (center for Easy, left for Medium/Hard)
    double rx1 = 40 * scale;
    double ry1 = 60 * scale;
    if (widget.difficulty == 'Easy') {
      outlines.add(_arc(cx, cy - 50, rx1, ry1, 0, 2 * math.pi)); // balloon body
      outlines.add(_line(cx, cy + ry1 - 50, cx, cy + ry1 + 50)); // string
    } else {
      outlines.add(_arc(cx - 80, cy - 50, rx1, ry1, 0, 2 * math.pi)); // balloon body
      outlines.add(_line(cx - 80, cy + ry1 - 50, cx - 80, cy + ry1 + 50)); // string
    }

    // Balloon 2 (center for Medium/Hard)
    if (widget.difficulty == 'Medium' || widget.difficulty == 'Hard') {
      double rx2 = 45 * scale;
      double ry2 = 55 * scale;
      outlines.add(_arc(cx, cy - 70, rx2, ry2, 0, 2 * math.pi)); // balloon body
      outlines.add(_line(cx, cy + ry2 - 70, cx, cy + ry2 + 30)); // string
    }

    // Balloon 3 (right for Hard)
    if (widget.difficulty == 'Hard') {
      double rx3 = 35 * scale;
      double ry3 = 50 * scale;
      outlines.add(_arc(cx + 80, cy - 50, rx3, ry3, 0, 2 * math.pi)); // balloon body
      outlines.add(_line(cx + 80, cy + ry3 - 50, cx + 80, cy + ry3 + 70)); // string
    }

    return outlines;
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
        cx + math.cos(angle) * rx,
        cy + math.sin(angle) * ry,
      ));
    }
    return points;
  }

  void _handlePanUpdate(DragUpdateDetails details, Size size) {
    if (_completed) return;

    final touch = details.localPosition;
    final outlines = getOutlines(size);

    bool pointAdded = false;
    for (final outline in outlines) {
      for (final point in outline) {
        if ((point - touch).distance < _threshold) {
          if (!_drawnPoints.contains(point)) {
            _drawnPoints.add(point);
            pointAdded = true;
          }
        }
      }
    }

    if (pointAdded) {
      const completionThreshold = 0.95;
      List<bool> allCompleted = outlines.map((outline) =>
      _drawnPoints.where((p) => outline.contains(p)).length >= outline.length * completionThreshold).toList();
      if (allCompleted.every((completed) => completed)) {
        print('Balloon Game completed! Calling onGameWon with timeTaken');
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
    String shapeName = 'balloons';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Time Remaining: $timeDisplay',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              const SizedBox(height: 16),
              Text(
                'Trace the outline for $shapeName',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
              ),
              if (_completed)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Completed!',
                    style: TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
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
                  onPanUpdate: _completed
                      ? null
                      : (details) => _handlePanUpdate(details, size),
                  child: CustomPaint(
                    size: size,
                    painter: ElephantPainter(
                      outlines: getOutlines(size),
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
  final List<List<Offset>> outlines;
  final List<Offset> drawnPoints;

  const ElephantPainter({required this.outlines, required this.drawnPoints});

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

    for (final outline in outlines) {
      for (int i = 0; i < outline.length - 1; i++) {
        if (!drawnPoints.contains(outline[i]) || !drawnPoints.contains(outline[i + 1])) {
          _drawDashedLine(canvas, outline[i], outline[i + 1], paintGrey);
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
  }

  void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    const dashLength = 5.0;
    const gapLength = 5.0;
    final distance = (p2 - p1).distance;
    final direction = (p2 - p1) / distance;
    double traveled = 0.0;

    while (traveled < distance) {
      final start = p1 + direction * traveled;
      final end = p1 + direction * math.min(traveled + dashLength, distance);
      canvas.drawLine(start, end, paint);
      traveled += dashLength + gapLength;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Game 5 : Color drawing with Balloons in Easy level

// Game 5 : Color drawing with Balloons

class ColorDrawingGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final int gameDuration;
  final int gameStartTime;
  final String difficulty;

  const ColorDrawingGameScreen({
    required this.onGameWon,
    required this.gameDuration,
    required this.gameStartTime,
    required this.difficulty,
    Key? key,
  }) : super(key: key);

  @override
  _ColorDrawingGameScreenState createState() => _ColorDrawingGameScreenState();
}

class _ColorDrawingGameScreenState extends State<ColorDrawingGameScreen> {
  Color selectedColor = Colors.blue;
  bool _completed = false;
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  Map<String, Color?> coloredParts = {};
  Map<String, Path> objectPaths = {};
  List<Color> colorOptions = [];

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _initializeGame();
    _startGameTimer();
  }

  void _initializeGame() {
    _createObjectPaths();
    switch (widget.difficulty) {
      case 'Easy': // 1 balloon
        coloredParts = {
          'balloon1': null,
        };
        colorOptions = [Colors.red, Colors.blue, Colors.yellow, Colors.green];
        break;
      case 'Medium': // 2 balloons
        coloredParts = {
          'balloon1': null,
          'balloon2': null,
        };
        colorOptions = [Colors.red, Colors.blue, Colors.yellow, Colors.green];
        break;
      case 'Hard': // 3 balloons
        coloredParts = {
          'balloon1': null,
          'balloon2': null,
          'balloon3': null,
        };
        colorOptions = [
          Colors.red,
          Colors.blue,
          Colors.yellow,
          Colors.green,
          Colors.purple,
        ];
        break;
    }
  }

  void _createObjectPaths() {
    objectPaths = {};

    if (widget.difficulty == 'Easy') {
      // 1 balloon (center)
      objectPaths = {
        'balloon1': Path()
          ..addOval(Rect.fromCircle(center: const Offset(0.0, -0.05), radius: 0.15)),
      };
    } else if (widget.difficulty == 'Medium') {
      // 2 balloons (left + right)
      objectPaths = {
        'balloon1': Path()
          ..addOval(Rect.fromCircle(center: const Offset(-0.25, -0.05), radius: 0.15)),
        'balloon2': Path()
          ..addOval(Rect.fromCircle(center: const Offset(0.25, -0.05), radius: 0.15)),
      };
    } else if (widget.difficulty == 'Hard') {
      // 3 balloons (left, top, right)
      objectPaths = {
        'balloon1': Path()
          ..addOval(Rect.fromCircle(center: const Offset(-0.4, -0.05), radius: 0.15)),
        'balloon2': Path()
          ..addOval(Rect.fromCircle(center: const Offset(0.0, -0.25), radius: 0.15)),
        'balloon3': Path()
          ..addOval(Rect.fromCircle(center: const Offset(0.4, -0.05), radius: 0.15)),
      };
    }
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

  void _paintPart(Offset point, Matrix4 transform) {
    if (_completed) return;

    final inverse = transform.clone()..invert();
    final transformedPoint = inverse.transformPoint(point);

    String? partToPaint;
    for (final entry in objectPaths.entries) {
      if (coloredParts.containsKey(entry.key) &&
          entry.value.contains(transformedPoint)) {
        partToPaint = entry.key;
        break;
      }
    }
    if (partToPaint != null) {
      setState(() {
        coloredParts[partToPaint!] = selectedColor;
        if (!coloredParts.values.contains(null)) {
          _completed = true;
          _gameTimer?.cancel();
          final timeTaken = (DateTime.now().millisecondsSinceEpoch ~/ 1000) -
              widget.gameStartTime;
          print('Color Drawing Game completed! All balloons colored');
          widget.onGameWon(timeTaken);
        }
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
                'Color the balloons',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              if (_completed)
                const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Completed!',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final canvasWidth = constraints.maxWidth;
              final canvasHeight = constraints.maxHeight * 0.8;
              final size = Size(canvasWidth, canvasHeight);
              final scale = min(size.width, size.height) * 0.8;
              return GestureDetector(
                onTapDown: (details) {
                  final tapPosition = details.localPosition;
                  final transform = Matrix4.identity()
                    ..translate(size.width / 2, size.height / 2)
                    ..scale(scale, scale);
                  _paintPart(tapPosition, transform);
                },
                child: CustomPaint(
                  size: size,
                  painter: BalloonPainter(
                    coloredParts: coloredParts,
                    objectPaths: objectPaths,
                    scale: scale,
                    translateX: size.width / 2,
                    translateY: size.height / 2,
                  ),
                ),
              );
            },
          ),
        ),
        Container(
          height: 80,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: colorOptions.map((color) {
              return GestureDetector(
                onTap: () => setState(() => selectedColor = color),
                child: Container(
                  margin: const EdgeInsets.all(8),
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: selectedColor == color ? 3 : 1,
                      color: Colors.black,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class BalloonPainter extends CustomPainter {
  final Map<String, Color?> coloredParts;
  final Map<String, Path> objectPaths;
  final double scale;
  final double translateX;
  final double translateY;

  BalloonPainter({
    required this.coloredParts,
    required this.objectPaths,
    required this.scale,
    required this.translateX,
    required this.translateY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final transform = Matrix4.identity()
      ..translate(translateX, translateY)
      ..scale(scale, scale);

    canvas.save();
    canvas.transform(transform.storage);

    // Draw balloons (color fill + outline + string)
    for (final entry in objectPaths.entries) {
      final part = entry.key;
      final path = entry.value;

      // Fill if colored
      if (coloredParts[part] != null) {
        final fillPaint = Paint()
          ..color = coloredParts[part]!
          ..style = PaintingStyle.fill;
        canvas.drawPath(path, fillPaint);
      }

      // Outline
      final outlinePaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.01;
      canvas.drawPath(path, outlinePaint);

      // === Draw string dynamically from bottom center ===
      final bounds = path.getBounds();
      final balloonCenterX = bounds.center.dx;
      final balloonBottomY = bounds.bottom;

      canvas.drawLine(
        Offset(balloonCenterX, balloonBottomY),
        Offset(balloonCenterX, balloonBottomY + 0.2),
        outlinePaint,
      );
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Matrix helper
extension Matrix4Extension on Matrix4 {
  Offset transformPoint(Offset point) {
    final vector = Vector4(point.dx, point.dy, 0, 1);
    final transformed = this * vector;
    return Offset(transformed.x / transformed.w, transformed.y / transformed.w);
  }
}


