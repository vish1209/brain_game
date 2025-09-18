import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:ui' as ui;

class ColorDrawingGame extends StatelessWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const ColorDrawingGame({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ColorDrawingGameScreen(
      onGameWon: onGameWon,
      difficulty: difficulty,
      gameDuration: gameDuration,
      gameStartTime: gameStartTime,
    );
  }
}

class ColorDrawingGameScreen extends StatefulWidget {
  final Function(int) onGameWon;
  final String difficulty;
  final int gameDuration;
  final int gameStartTime;

  const ColorDrawingGameScreen({
    required this.onGameWon,
    required this.difficulty,
    required this.gameDuration,
    required this.gameStartTime,
    Key? key,
  }) : super(key: key);

  @override
  _ColorDrawingGameScreenState createState() => _ColorDrawingGameScreenState();
}

class _ColorDrawingGameScreenState extends State<ColorDrawingGameScreen> {
  late List<Map<String, dynamic>> _sections;
  late List<Map<String, dynamic>> _colors;
  late int _gameTimeRemaining;
  Timer? _gameTimer;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _initializeGame();
    _startGameTimer();
  }

  void _initializeGame() {
    _sections = [];
    _colors = [];
    if (widget.difficulty == 'Easy') {
      _sections = [
        {'name': 'roof', 'color': null, 'path': Path()},
        {'name': 'walls', 'color': null, 'path': Path()},
        {'name': 'door', 'color': null, 'path': Path()},
      ];
      _colors = [
        {'name': 'red', 'color': Colors.red, 'isDropped': false},
        {'name': 'blue', 'color': Colors.blue, 'isDropped': false},
        {'name': 'green', 'color': Colors.green, 'isDropped': false},
      ];
    } else if (widget.difficulty == 'Medium') {
      _sections = [
        {'name': 'roof', 'color': null, 'path': Path()},
        {'name': 'walls', 'color': null, 'path': Path()},
        {'name': 'door', 'color': null, 'path': Path()},
        {'name': 'chimney', 'color': null, 'path': Path()},
        {'name': 'window', 'color': null, 'path': Path()},
      ];
      _colors = [
        {'name': 'red', 'color': Colors.red, 'isDropped': false},
        {'name': 'blue', 'color': Colors.blue, 'isDropped': false},
        {'name': 'green', 'color': Colors.green, 'isDropped': false},
        {'name': 'yellow', 'color': Colors.yellow, 'isDropped': false},
        {'name': 'purple', 'color': Colors.purple, 'isDropped': false},
      ];
    } else if (widget.difficulty == 'Hard') {
      _sections = [
        {'name': 'roof', 'color': null, 'path': Path()},
        {'name': 'walls', 'color': null, 'path': Path()},
        {'name': 'door', 'color': null, 'path': Path()},
        {'name': 'chimney', 'color': null, 'path': Path()},
        {'name': 'window1', 'color': null, 'path': Path()},
        {'name': 'window2', 'color': null, 'path': Path()},
        {'name': 'roof_window', 'color': null, 'path': Path()},
      ];
      _colors = [
        {'name': 'red', 'color': Colors.red, 'isDropped': false},
        {'name': 'blue', 'color': Colors.blue, 'isDropped': false},
        {'name': 'green', 'color': Colors.green, 'isDropped': false},
        {'name': 'yellow', 'color': Colors.yellow, 'isDropped': false},
        {'name': 'purple', 'color': Colors.purple, 'isDropped': false},
        {'name': 'orange', 'color': Colors.orange, 'isDropped': false},
        {'name': 'brown', 'color': Colors.brown, 'isDropped': false},
      ];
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
            MaterialPageRoute(builder: (context) => const Scaffold()),
          );
        }
      });
    });
  }

  void _handleColorDrop(String sectionName, Color color, String colorName) {
    setState(() {
      final section = _sections.firstWhere((s) => s['name'] == sectionName);
      section['color'] = color;
      final colorItem = _colors.firstWhere((c) => c['name'] == colorName);
      colorItem['isDropped'] = true;

      if (_sections.every((s) => s['color'] != null)) {
        _completed = true;
        _gameTimer?.cancel();
        final timeTaken =
            (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
        widget.onGameWon(timeTaken);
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
    return ColorDrawingGameScreenInherited(
      colors: _colors,
      child: Column(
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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    CustomPaint(
                      size: Size(constraints.maxWidth, constraints.maxHeight),
                      painter: HousePainter(
                        sections: _sections,
                        difficulty: widget.difficulty,
                      ),
                    ),
                    ..._sections.map((section) {
                      return Positioned.fill(
                        child: DropTargetSection(
                          sectionName: section['name'],
                          onColorDropped: (color, colorName) =>
                              _handleColorDrop(section['name'], color, colorName),
                        ),
                      );
                    }).toList(),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: _colors.map((colorItem) {
                return colorItem['isDropped']
                    ? const SizedBox.shrink()
                    : DraggableColor(
                  color: colorItem['color'],
                  colorName: colorItem['name'],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class HousePainter extends CustomPainter {
  final List<Map<String, dynamic>> sections;
  final String difficulty;

  HousePainter({required this.sections, required this.difficulty});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Define paths for each section
    Path? wallsPath;
    Path? doorPath;
    Path? windowPath;
    Path? window2Path;

    for (var section in sections) {
      final path = section['path'] as Path;
      path.reset();

      if (section['name'] == 'roof') {
        path.moveTo(cx - 100, cy - 50);
        path.lineTo(cx, cy - 100);
        path.lineTo(cx + 100, cy - 50);
        path.close();
      } else if (section['name'] == 'walls') {
        final baseWallsPath = Path()
          ..moveTo(cx - 100, cy - 50)
          ..lineTo(cx - 100, cy + 100)
          ..lineTo(cx + 100, cy + 100)
          ..lineTo(cx + 100, cy - 50)
          ..close();
        wallsPath = baseWallsPath;
      } else if (section['name'] == 'door') {
        path.moveTo(cx - 50, cy + 50);
        path.lineTo(cx - 50, cy + 100);
        path.lineTo(cx - 20, cy + 100);
        path.lineTo(cx - 20, cy + 50);
        path.close();
        doorPath = Path()..addPath(path, Offset.zero);
      } else if (section['name'] == 'chimney' && (difficulty == 'Medium' || difficulty == 'Hard')) {
        path.moveTo(cx + 60, cy - 50);
        path.lineTo(cx + 60, cy - 20);
        path.lineTo(cx + 80, cy - 20);
        path.lineTo(cx + 80, cy - 50);
        path.close();
      } else if (section['name'] == 'window' && (difficulty == 'Medium' || difficulty == 'Hard')) {
        path.moveTo(cx + 30, cy - 10);
        path.lineTo(cx + 30, cy + 20);
        path.lineTo(cx + 60, cy + 20);
        path.lineTo(cx + 60, cy - 10);
        path.close();
        windowPath = Path()..addPath(path, Offset.zero);
      } else if (section['name'] == 'window1' && difficulty == 'Hard') {
        path.moveTo(cx + 30, cy - 10);
        path.lineTo(cx + 30, cy + 20);
        path.lineTo(cx + 60, cy + 20);
        path.lineTo(cx + 60, cy - 10);
        path.close();
      } else if (section['name'] == 'window2' && difficulty == 'Hard') {
        path.moveTo(cx - 80, cy - 10);
        path.lineTo(cx - 80, cy + 20);
        path.lineTo(cx - 50, cy + 20);
        path.lineTo(cx - 50, cy - 10);
        path.close();
        window2Path = Path()..addPath(path, Offset.zero);
      } else if (section['name'] == 'roof_window' && difficulty == 'Hard') {
        path.moveTo(cx - 20, cy - 80);
        path.lineTo(cx - 20, cy - 60);
        path.lineTo(cx, cy - 60);
        path.lineTo(cx, cy - 80);
        path.close();
      }

      // Handle walls path with subtractions
      if (section['name'] == 'walls' && wallsPath != null) {
        Path combinedPath = Path()..addPath(wallsPath, Offset.zero);
        if (doorPath != null) {
          combinedPath = Path.combine(PathOperation.difference, combinedPath, doorPath);
        }
        if (windowPath != null && (difficulty == 'Medium' || difficulty == 'Hard')) {
          combinedPath = Path.combine(PathOperation.difference, combinedPath, windowPath);
        }
        if (window2Path != null && difficulty == 'Hard') {
          combinedPath = Path.combine(PathOperation.difference, combinedPath, window2Path);
        }
        path.addPath(combinedPath, Offset.zero);
      }

      final paint = Paint()
        ..color = section['color'] ?? Colors.grey.withOpacity(0.5)
        ..style = PaintingStyle.fill;

      canvas.drawPath(path, paint);

      final borderPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class DraggableColor extends StatelessWidget {
  final Color color;
  final String colorName;

  const DraggableColor({
    required this.color,
    required this.colorName,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Draggable<String>(
      data: colorName,
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
            ],
          ),
        ),
      ),
      childWhenDragging: Container(),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(2, 2)),
          ],
        ),
      ),
    );
  }
}

class DropTargetSection extends StatelessWidget {
  final String sectionName;
  final Function(Color, String) onColorDropped;

  const DropTargetSection({
    required this.sectionName,
    required this.onColorDropped,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onAccept: (colorName) {
        final colorItem = (context
            .dependOnInheritedWidgetOfExactType<ColorDrawingGameScreenInherited>()
        as ColorDrawingGameScreenInherited)
            ._colors
            .firstWhere((c) => c['name'] == colorName);
        onColorDropped(colorItem['color'], colorName);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          color: Colors.transparent,
        );
      },
    );
  }
}

class ColorDrawingGameScreenInherited extends InheritedWidget {
  final List<Map<String, dynamic>> _colors;

  const ColorDrawingGameScreenInherited({
    required Widget child,
    required List<Map<String, dynamic>> colors,
    Key? key,
  })  : _colors = colors,
        super(child: child, key: key);

  @override
  bool updateShouldNotify(covariant InheritedWidget oldWidget) => true;

  static ColorDrawingGameScreenInherited? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ColorDrawingGameScreenInherited>();
  }
}