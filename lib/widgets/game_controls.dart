import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';

class GameControls extends ConsumerWidget {
  const GameControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);
    final gameNotifier = ref.read(gameProvider.notifier);

    return Column(
      children: [
        // 开始/暂停/重置按钮
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (!gameState.isPlaying)
              ElevatedButton.icon(
                onPressed: gameNotifier.startGame,
                icon: const Icon(Icons.play_arrow),
                label: const Text('开始游戏'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              )
            else ...[
              ElevatedButton.icon(
                onPressed: gameNotifier.togglePause,
                icon: Icon(gameState.isPaused ? Icons.play_arrow : Icons.pause),
                label: Text(gameState.isPaused ? '继续' : '暂停'),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: gameNotifier.resetGame,
                icon: const Icon(Icons.refresh),
                label: const Text('重置'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 20),
        // 方向控制
        if (gameState.isPlaying && !gameState.isPaused)
          Column(
            children: [
              // 上 - 旋转
              _ControlButton(
                icon: Icons.rotate_right,
                onPressed: gameNotifier.rotate,
                color: Colors.purple,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 左
                  _ControlButton(
                    icon: Icons.arrow_left,
                    onPressed: gameNotifier.moveLeft,
                  ),
                  const SizedBox(width: 8),
                  // 下 - 快速下降
                  _ControlButton(
                    icon: Icons.arrow_drop_down,
                    onPressed: gameNotifier.moveDown,
                    color: Colors.orange,
                  ),
                  const SizedBox(width: 8),
                  // 右
                  _ControlButton(
                    icon: Icons.arrow_right,
                    onPressed: gameNotifier.moveRight,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // 硬降
              ElevatedButton.icon(
                onPressed: gameNotifier.hardDrop,
                icon: const Icon(Icons.keyboard_double_arrow_down),
                label: const Text('快速下落'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ControlButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color? color;

  const _ControlButton({
    required this.icon,
    required this.onPressed,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color ?? Colors.grey.shade800,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Icon(icon, size: 32, color: Colors.white),
        ),
      ),
    );
  }
}
