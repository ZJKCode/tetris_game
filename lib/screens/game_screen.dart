import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../widgets/game_board.dart';
import '../widgets/next_piece_preview.dart';
import '../widgets/game_controls.dart';
import '../widgets/score_board.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final notifier = ref.read(gameProvider.notifier);
      
      switch (event.logicalKey) {
        case LogicalKeyboardKey.arrowLeft:
          notifier.moveLeft();
        case LogicalKeyboardKey.arrowRight:
          notifier.moveRight();
        case LogicalKeyboardKey.arrowDown:
          notifier.moveDown();
        case LogicalKeyboardKey.arrowUp:
        case LogicalKeyboardKey.keyZ:
          notifier.rotate();
        case LogicalKeyboardKey.space:
          notifier.hardDrop();
        case LogicalKeyboardKey.keyP:
          notifier.togglePause();
        case LogicalKeyboardKey.keyR:
          notifier.resetGame();
        case LogicalKeyboardKey.enter:
          if (!ref.read(gameProvider).isPlaying) {
            notifier.startGame();
          }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);

    return Scaffold(
      body: KeyboardListener(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        autofocus: true,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    // 标题
                    const Text(
                      '俄罗斯方块',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 游戏区域
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 主游戏区
                          const Expanded(
                            flex: 3,
                            child: GameBoard(),
                          ),
                          const SizedBox(width: 16),
                          // 侧边栏
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                // 下一个方块
                                const Text(
                                  '下一个',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                NextPiecePreview(piece: gameState.nextPiece),
                                const SizedBox(height: 20),
                                // 分数板
                                const ScoreBoard(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    // 控制区
                    const GameControls(),
                    // 游戏结束遮罩
                    if (gameState.isGameOver)
                      Container(
                        margin: const EdgeInsets.only(top: 16),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.red.withAlpha(8),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          '游戏结束!',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    // 键盘提示
                    const Padding(
                      padding: EdgeInsets.only(top: 16),
                      child: Text(
                        '键盘: ←→移动  ↓下降  ↑旋转  空格硬降  P暂停  R重置',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
