import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../models/game_state.dart';

class GameBoard extends ConsumerWidget {
  const GameBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gameState = ref.watch(gameProvider);

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24, width: 2),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF0f0f23),
      ),
      child: AspectRatio(
        aspectRatio: GameState.boardWidth / GameState.boardHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final cellSize = constraints.maxWidth / GameState.boardWidth;
            
            return Stack(
              children: [
                // 绘制已固定的方块
                ..._buildBoard(gameState, cellSize),
                // 绘制当前方块
                ..._buildCurrentPiece(gameState, cellSize),
                // 绘制幽灵方块（预览落点）
                ..._buildGhostPiece(gameState, cellSize),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildBoard(GameState state, double cellSize) {
    final widgets = <Widget>[];
    
    for (int r = 0; r < GameState.boardHeight; r++) {
      for (int c = 0; c < GameState.boardWidth; c++) {
        final color = state.board[r][c];
        if (color != null) {
          widgets.add(
            Positioned(
              left: c * cellSize,
              top: r * cellSize,
              child: _Cell(color: color, size: cellSize),
            ),
          );
        }
      }
    }
    return widgets;
  }

  List<Widget> _buildCurrentPiece(GameState state, double cellSize) {
    final widgets = <Widget>[];
    final piece = state.currentPiece;
    
    for (int r = 0; r < piece.shape.length; r++) {
      for (int c = 0; c < piece.shape[r].length; c++) {
        if (piece.shape[r][c] == 1) {
          widgets.add(
            Positioned(
              left: (state.currentX + c) * cellSize,
              top: (state.currentY + r) * cellSize,
              child: _Cell(color: piece.color, size: cellSize),
            ),
          );
        }
      }
    }
    return widgets;
  }

  List<Widget> _buildGhostPiece(GameState state, double cellSize) {
    final widgets = <Widget>[];
    int dropDistance = 0;
    
    while (!state.checkCollision(state.currentPiece, state.currentX, state.currentY + dropDistance + 1)) {
      dropDistance++;
    }
    
    if (dropDistance == 0) return widgets;
    
    final piece = state.currentPiece;
    for (int r = 0; r < piece.shape.length; r++) {
      for (int c = 0; c < piece.shape[r].length; c++) {
        if (piece.shape[r][c] == 1) {
          widgets.add(
            Positioned(
              left: (state.currentX + c) * cellSize,
              top: (state.currentY + r + dropDistance) * cellSize,
              child: _Cell(
                color: piece.color.withOpacity(0.2),
                size: cellSize,
              ),
            ),
          );
        }
      }
    }
    return widgets;
  }
}

class _Cell extends StatelessWidget {
  final Color color;
  final double size;

  const _Cell({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size - 1,
      height: size - 1,
      margin: const EdgeInsets.all(0.5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 0.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.5),
            blurRadius: 2,
            spreadRadius: 0.5,
          ),
        ],
      ),
    );
  }
}
