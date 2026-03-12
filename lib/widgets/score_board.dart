import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';

class ScoreBoard extends ConsumerWidget {
  const ScoreBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24, width: 2),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF0f0f23),
      ),
      child: Column(
        children: [
          _ScoreItem(
            label: '分数',
            value: gameState.score.toString(),
            color: Colors.yellow,
          ),
          const Divider(color: Colors.white24, height: 16),
          _ScoreItem(
            label: '等级',
            value: gameState.level.toString(),
            color: Colors.green,
          ),
          const Divider(color: Colors.white24, height: 16),
          _ScoreItem(
            label: '消除行数',
            value: gameState.lines.toString(),
            color: Colors.cyan,
          ),
        ],
      ),
    );
  }
}

class _ScoreItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScoreItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}