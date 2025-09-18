import 'package:flutter/material.dart';
import 'dart:async';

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

  @override
  void initState() {
    super.initState();
    _gameTimeRemaining = widget.gameDuration;
    _initializeItems();
    _startGameTimer();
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
  }

  void _startGameTimer() {
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _gameTimeRemaining--;
        if (_gameTimeRemaining <= 0 && !items.every((item) => item['matched'])) {
          timer.cancel();
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const Scaffold()),
          );
        }
      });
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (items.every((item) => item['matched']) && mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _gameTimer?.cancel();
        final timeTaken =
            (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
        widget.onGameWon(timeTaken);
      });
    }

    String timeDisplay =
        '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Time Remaining: $timeDisplay',
            style:
            const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: items.asMap().entries.map((entry) {
                int index = entry.key;
                var item = entry.value;
                return item['matched'] == false
                    ? DraggableItem(
                  name: item['name'],
                  onDragEnd: (details) {
                    setState(() {});
                  },
                  originalPosition: Offset.zero,
                  index: index,
                )
                    : const SizedBox.shrink();
              }).toList(),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 20,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: items
                .map((item) => item['name'])
                .toSet()
                .map((name) => DropBox(
              name: name,
              onAccept: _handleDrop,
            ))
                .toList(),
          ),
        ),
        if (items.every((item) => item['matched']))
          const Center(
            child: Text(
              'Game Completed!',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ),
      ],
    );
  }

  void _handleDrop(String itemName, String boxName, int index) {
    setState(() {
      final item = items[index];
      if (itemName == boxName) {
        item['matched'] = true;
        if (items.every((i) => i['matched'])) {
          _gameTimer?.cancel();
          final timeTaken =
              (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
          widget.onGameWon(timeTaken);
        }
      }
    });
  }
}

class DraggableItem extends StatelessWidget {
  final String name;
  final Function(DraggableDetails) onDragEnd;
  final Offset originalPosition;
  final int index;

  const DraggableItem({
    required this.name,
    required this.onDragEnd,
    required this.originalPosition,
    required this.index,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Draggable<String>(
      data: '$name-$index',
      feedback: Material(
        elevation: 4,
        borderRadius: BorderRadius.circular(12),
        child: _buildItem(name, opacity: 0.7),
      ),
      childWhenDragging: Container(),
      child: _buildItem(name),
      onDraggableCanceled: (velocity, offset) => onDragEnd(DraggableDetails(
        velocity: velocity,
        offset: offset,
      )),
    );
  }

  Widget _buildItem(String name, {double opacity = 1.0}) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 80,
        height: 80,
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
  final Function(String, String, int) onAccept;

  const DropBox({required this.name, required this.onAccept, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DragTarget<String>(
      onAccept: (data) {
        final parts = data!.split('-');
        final itemName = parts[0];
        final index = int.parse(parts[1]);
        onAccept(itemName, name, index);
      },
      builder: (context, candidateData, rejectedData) {
        return Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: candidateData.isNotEmpty ? Colors.green[100] : Colors.grey[200],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black26),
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