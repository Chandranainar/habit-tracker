import 'package:flutter/material.dart';

class ScoreRing extends StatelessWidget {
  const ScoreRing({required this.score, super.key});

  final int score;

  Color _color(BuildContext context) {
    if (score >= 80) {
      return const Color(0xFF1B8A5A);
    }
    if (score >= 55) {
      return const Color(0xFFD98E04);
    }
    return Theme.of(context).colorScheme.error;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color(context);
    return SizedBox(
      width: 132,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 12,
              backgroundColor: const Color(0xFFE2E7DF),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$score',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Health score',
                style: Theme.of(context).textTheme.labelMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
