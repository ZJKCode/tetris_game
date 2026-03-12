import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/game_state.dart';
import '../models/tetromino.dart';

final gameProvider = StateNotifierProvider<GameNotifier, GameState>((ref) {
  return GameNotifier();
});


class GameNotifier extends StateNotifier<GameState> {
  Timer? _gameTimer;

  GameNotifier() : super(GameState.initial());

  // 开始游戏
  void startGame() {
    _gameTimer?.cancel();
    state = GameState.initial().copyWith(isPlaying: true);
    _startGameLoop();
  }

  // 游戏循环
  void _startGameLoop() {
    final dropInterval = Duration(milliseconds: max(1000, 100 - (state.level - 1) * 100));
    
    _gameTimer = Timer.periodic(dropInterval, (_) {
      if (!state.isPaused && !state.isGameOver) {
        moveDown();
      }
    });
  }

  // 暂停/继续
  void togglePause() {
    if (state.isPlaying && !state.isGameOver) {
      state = state.copyWith(isPaused: !state.isPaused);
    }
  }

  // 重置游戏
  void resetGame() {
    _gameTimer?.cancel();
    state = GameState.initial();
  }

  // 左移
  void moveLeft() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;
    
    final newX = state.currentX - 1;
    if (!state.checkCollision(state.currentPiece, newX, state.currentY)) {
      state = state.copyWith(currentX: newX);
    }
  }

  // 右移
  void moveRight() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;
    
    final newX = state.currentX + 1;
    if (!state.checkCollision(state.currentPiece, newX, state.currentY)) {
      state = state.copyWith(currentX: newX);
    }
  }

  // 下移
  void moveDown() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;
    
    final newY = state.currentY + 1;
    if (!state.checkCollision(state.currentPiece, state.currentX, newY)) {
      state = state.copyWith(currentY: newY);
    } else {
      _lockPieceAndSpawnNew();
    }
  }

  // 快速下落（硬降）
  void hardDrop() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;
    
    int dropDistance = 0;
    while (!state.checkCollision(state.currentPiece, state.currentX, state.currentY + dropDistance + 1)) {
      dropDistance++;
    }
    
    state = state.copyWith(currentY: state.currentY + dropDistance);
    _lockPieceAndSpawnNew();
  }

  // 旋转
  void rotate() {
    if (!state.isPlaying || state.isPaused || state.isGameOver) return;
    
    final rotatedPiece = Tetromino(
      type: state.currentPiece.type,
      shape: state.currentPiece.rotated,
      color: state.currentPiece.color,
    );
    
    // 尝试旋转，如果碰撞则尝试墙踢
    if (!state.checkCollision(rotatedPiece, state.currentX, state.currentY)) {
      state = state.copyWith(currentPiece: rotatedPiece);
    } else if (!state.checkCollision(rotatedPiece, state.currentX - 1, state.currentY)) {
      state = state.copyWith(currentPiece: rotatedPiece, currentX: state.currentX - 1);
    } else if (!state.checkCollision(rotatedPiece, state.currentX + 1, state.currentY)) {
      state = state.copyWith(currentPiece: rotatedPiece, currentX: state.currentX + 1);
    }
  }

  // 锁定当前方块并生成新方块
  void _lockPieceAndSpawnNew() {
    var newBoard = state.lockPiece();
    
    // 消除行
    final (clearedBoard, linesCleared) = state.clearLines(newBoard);
    newBoard = clearedBoard;
    
    // 更新分数和等级
    final newLines = state.lines + linesCleared;
    final newLevel = (newLines ~/ 10) + 1;
    final newScore = state.score + state.calculateScore(linesCleared);
    
    // 生成新方块
    final newPiece = state.nextPiece;
    
    // 检查游戏结束
    if (state.checkCollision(newPiece, 3, 0)) {
      state = state.copyWith(
        board: newBoard,
        isGameOver: true,
        score: newScore,
        lines: newLines,
        level: newLevel,
      );
      _gameTimer?.cancel();
      return;
    }
    
    state = state.copyWith(
      board: newBoard,
      currentPiece: newPiece,
      nextPiece: Tetromino.random(),
      currentX: 3,
      currentY: 0,
      score: newScore,
      lines: newLines,
      level: newLevel,
    );
    
    // 更新游戏速度
    _gameTimer?.cancel();
    _startGameLoop();
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    super.dispose();
  }
}

int max(int a, int b) => a > b ? a : b;