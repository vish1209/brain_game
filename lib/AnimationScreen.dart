import 'package:flutter/material.dart';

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
  @override
  void initState() {
    super.initState();
    // Automatically trigger the onAnimationComplete callback after a delay
    Future.delayed(const Duration(seconds: 3), () {
      widget.onAnimationComplete();
    });
  }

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
          child: Image.asset(
            widget.animationPath,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
      ),
    );
  }
}