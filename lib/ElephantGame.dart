// import 'package:flutter/material.dart';
// import 'dart:async';
// import 'dart:math';
// import 'dart:ui' as ui;
//
// class BalloonGame extends StatelessWidget {
//   final Function(int) onGameWon;
//   final String difficulty;
//   final int gameDuration;
//   final int gameStartTime;
//
//   const BalloonGame({
//     required this.onGameWon,
//     required this.difficulty,
//     required this.gameDuration,
//     required this.gameStartTime,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return BalloonGameScreen(
//       onGameWon: onGameWon,
//       difficulty: difficulty,
//       gameDuration: gameDuration,
//       gameStartTime: gameStartTime,
//     );
//   }
// }
//
// class BalloonGameScreen extends StatefulWidget {
//   final Function(int) onGameWon;
//   final String difficulty;
//   final int gameDuration;
//   final int gameStartTime;
//
//   const BalloonGameScreen({
//     required this.onGameWon,
//     required this.difficulty,
//     required this.gameDuration,
//     required this.gameStartTime,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   _BalloonGameScreenState createState() => _BalloonGameScreenState();
// }
//
// class _BalloonGameScreenState extends State<BalloonGameScreen> {
//   final List<Offset> _drawnPoints = [];
//   final double _threshold = 10.0;
//   bool _completed = false;
//   late int _gameTimeRemaining;
//   Timer? _gameTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _gameTimeRemaining = widget.gameDuration;
//     _startGameTimer();
//   }
//
//   void _startGameTimer() {
//     _gameTimer?.cancel();
//     _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       setState(() {
//         _gameTimeRemaining--;
//         if (_gameTimeRemaining <= 0 && !_completed) {
//           timer.cancel();
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const Scaffold()),
//           );
//         }
//       });
//     });
//   }
//
//   List<Offset> getOutline(Size size) {
//     final List<Offset> outline = [];
//     final cx = size.width / 2;
//     final cy = size.height / 2;
//
//     if (widget.difficulty == 'Easy') {
//       // One balloon: large oval with a string
//       outline.addAll(_arc(cx, cy - 50, 60, 80, 0, 2 * pi)); // Balloon body
//       outline.addAll(_line(cx, cy + 30, cx, cy + 100)); // String
//     } else if (widget.difficulty == 'Medium') {
//       // Two balloons: medium ovals with strings
//       outline.addAll(_arc(cx - 80, cy - 50, 50, 70, 0, 2 * pi)); // Left balloon
//       outline.addAll(_line(cx - 80, cy + 20, cx - 80, cy + 80)); // Left string
//       outline.addAll(_arc(cx + 80, cy - 50, 50, 70, 0, 2 * pi)); // Right balloon
//       outline.addAll(_line(cx + 80, cy + 20, cx + 80, cy + 80)); // Right string
//     } else if (widget.difficulty == 'Hard') {
//       // Three balloons: smaller ovals with strings
//       outline.addAll(_arc(cx - 100, cy - 60, 40, 60, 0, 2 * pi)); // Left balloon
//       outline.addAll(_line(cx - 100, cy, cx - 100, cy + 60)); // Left string
//       outline.addAll(_arc(cx, cy - 80, 40, 60, 0, 2 * pi)); // Center balloon
//       outline.addAll(_line(cx, cy - 20, cx, cy + 60)); // Center string
//       outline.addAll(_arc(cx + 100, cy - 60, 40, 60, 0, 2 * pi)); // Right balloon
//       outline.addAll(_line(cx + 100, cy, cx + 100, cy + 60)); // Right string
//     }
//
//     return outline;
//   }
//
//   List<Offset> _line(double x1, double y1, double x2, double y2, {int steps = 20}) {
//     List<Offset> points = [];
//     for (int i = 0; i <= steps; i++) {
//       double t = i / steps;
//       points.add(Offset(
//         ui.lerpDouble(x1, x2, t)!,
//         ui.lerpDouble(y1, y2, t)!,
//       ));
//     }
//     return points;
//   }
//
//   List<Offset> _arc(double cx, double cy, double rx, double ry, double startAngle,
//       double endAngle,
//       {int steps = 30}) {
//     List<Offset> points = [];
//     for (int i = 0; i <= steps; i++) {
//       double t = i / steps;
//       double angle = ui.lerpDouble(startAngle, endAngle, t)!;
//       points.add(Offset(
//         cx + cos(angle) * rx,
//         cy + sin(angle) * ry,
//       ));
//     }
//     return points;
//   }
//
//   void _handlePanUpdate(DragUpdateDetails details, Size size) {
//     if (_completed) return;
//
//     final touch = details.localPosition;
//     final outline = getOutline(size);
//
//     bool pointAdded = false;
//     for (final point in outline) {
//       if ((point - touch).distance < _threshold) {
//         if (!_drawnPoints.contains(point)) {
//           _drawnPoints.add(point);
//           pointAdded = true;
//         }
//       }
//     }
//
//     if (pointAdded) {
//       double completionThreshold = widget.difficulty == 'Hard' ? 0.85 : 0.95;
//       if (_drawnPoints.length >= outline.length * completionThreshold) {
//         setState(() {
//           _completed = true;
//           _gameTimer?.cancel();
//           WidgetsBinding.instance.addPostFrameCallback((_) {
//             final timeTaken =
//                 (DateTime.now().millisecondsSinceEpoch ~/ 1000) - widget.gameStartTime;
//             widget.onGameWon(timeTaken);
//           });
//         });
//       }
//       setState(() {});
//     }
//   }
//
//   @override
//   void dispose() {
//     _gameTimer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     String timeDisplay =
//         '${(_gameTimeRemaining ~/ 60).toString().padLeft(2, '0')}:${(_gameTimeRemaining % 60).toString().padLeft(2, '0')}';
//     String shapeName = 'balloon${widget.difficulty == 'Easy' ? '' : 's'}';
//     return Column(
//       children: [
//         Padding(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             children: [
//               Text(
//                 'Time Remaining: $timeDisplay',
//                 style: const TextStyle(
//                     fontSize: 20, fontWeight: FontWeight.bold, color: Colors.indigo),
//               ),
//               const SizedBox(height: 16),
//               Text(
//                 'Trace the outline of the $shapeName',
//                 style: const TextStyle(
//                     fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo),
//               ),
//               if (_completed)
//                 const Padding(
//                   padding: EdgeInsets.only(top: 8),
//                   child: Text(
//                     'Completed!',
//                     style: TextStyle(
//                         fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
//                   ),
//                 ),
//             ],
//           ),
//         ),
//         Expanded(
//           child: LayoutBuilder(builder: (_, constraints) {
//             final size = Size(constraints.maxWidth, constraints.maxHeight);
//             return Stack(
//               children: [
//                 GestureDetector(
//                   onPanUpdate: _completed
//                       ? null
//                       : (details) => _handlePanUpdate(details, size),
//                   child: CustomPaint(
//                     size: size,
//                     painter: BalloonPainter(
//                       outline: getOutline(size),
//                       drawnPoints: _drawnPoints,
//                     ),
//                   ),
//                 ),
//               ],
//             );
//           }),
//         ),
//       ],
//     );
//   }
// }
//
// class BalloonPainter extends CustomPainter {
//   final List<Offset> outline;
//   final List<Offset> drawnPoints;
//
//   const BalloonPainter({required this.outline, required this.drawnPoints});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paintGrey = Paint()
//       ..color = Colors.grey
//       ..strokeWidth = 4.0
//       ..style = PaintingStyle.stroke;
//
//     final paintIndigo = Paint()
//       ..color = Colors.indigo
//       ..strokeWidth = 4.0
//       ..style = PaintingStyle.stroke;
//
//     // Draw undrawn outline segments as dotted lines
//     for (int i = 0; i < outline.length - 1; i++) {
//       if (!drawnPoints.contains(outline[i]) || !drawnPoints.contains(outline[i + 1])) {
//         _drawDashedLine(canvas, outline[i], outline[i + 1], paintGrey);
//       }
//     }
//
//     // Draw drawn segments as solid lines
//     List<Offset> drawnSegment = [];
//     for (int i = 0; i < outline.length - 1; i++) {
//       if (drawnPoints.contains(outline[i]) && drawnPoints.contains(outline[i + 1])) {
//         drawnSegment.add(outline[i]);
//         drawnSegment.add(outline[i + 1]);
//       } else {
//         if (drawnSegment.isNotEmpty) {
//           for (int j = 0; j < drawnSegment.length - 1; j++) {
//             canvas.drawLine(drawnSegment[j], drawnSegment[j + 1], paintIndigo);
//           }
//           drawnSegment.clear();
//         }
//       }
//     }
//     if (drawnSegment.isNotEmpty) {
//       for (int j = 0; j < drawnSegment.length - 1; j++) {
//         canvas.drawLine(drawnSegment[j], drawnSegment[j + 1], paintIndigo);
//       }
//     }
//   }
//
//   void _drawDashedLine(Canvas canvas, Offset p1, Offset p2, Paint paint) {
//     const dashLength = 5.0;
//     const gapLength = 5.0;
//     final distance = (p2 - p1).distance;
//     final direction = (p2 - p1) / distance;
//     double traveled = 0.0;
//
//     while (traveled < distance) {
//       final start = p1 + direction * traveled;
//       final end = p1 + direction * min(traveled + dashLength, distance);
//       canvas.drawLine(start, end, paint);
//       traveled += dashLength + gapLength;
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }