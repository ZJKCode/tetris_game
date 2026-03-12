import 'tetromino.dart';
import 'package:flutter/material.dart';

class GameState {
  final List<List<Color?>> board; // 10列 x 20行
  final Tetromino currentPiece;
  final Tetromino nextPiece;
  final int currentX;
  final int currentY;
  final int score;
  final int level;
  final int lines;
  final bool isGameOver;
  final bool isPaused;
  final bool isPlaying;

  static const int boardWidth = 10;
  static const int boardHeight = 20;

  GameState({
    required this.board,
    required this.currentPiece,
    required this.nextPiece,
    this.currentX = 3,
    this.currentY = 0,
    this.score = 0,
    this.level = 1,
    this.lines = 0,
    this.isGameOver = false,
    this.isPaused = false,
    this.isPlaying = false,
  });

  // 创建空棋盘
  static List<List<Color?>> createEmptyBoard() {
    return List.generate(
      boardHeight,
      (_) => List.filled(boardWidth, null),
    );
  }

  // 初始状态
  factory GameState.initial() {
    return GameState(
      board: createEmptyBoard(),
      currentPiece: Tetromino.random(),
      nextPiece: Tetromino.random(),
    );
  }

  // 复制并修改
  GameState copyWith({
    List<List<Color?>>? board,
    Tetromino? currentPiece,
    Tetromino? nextPiece,
    int? currentX,
    int? currentY,
    int? score,
    int? level,
    int? lines,
    bool? isGameOver,
    bool? isPaused,
    bool? isPlaying,
  }) {
    return GameState(
      board: board ?? this.board,
      currentPiece: currentPiece ?? this.currentPiece,
      nextPiece: nextPiece ?? this.nextPiece,
      currentX: currentX ?? this.currentX,
      currentY: currentY ?? this.currentY,
      score: score ?? this.score,
      level: level ?? this.level,
      lines: lines ?? this.lines,
      isGameOver: isGameOver ?? this.isGameOver,
      isPaused: isPaused ?? this.isPaused,
      isPlaying: isPlaying ?? this.isPlaying,
    );
  }

  // 检查碰撞
  bool checkCollision(Tetromino piece, int x, int y) {
    for (int r = 0; r < piece.shape.length; r++) {
      for (int c = 0; c < piece.shape[r].length; c++) {
        if (piece.shape[r][c] == 1) {
          final newX = x + c;
          final newY = y + r;
          
          if (newX < 0 || newX >= boardWidth || newY >= boardHeight) {
            return true;
          }
          if (newY >= 0 && board[newY][newX] != null) {
            return true;
          }
        }
      }
    }
    return false;
  }

  // 锁定方块到棋盘
  List<List<Color?>> lockPiece() {
    final newBoard = board.map((row) => List<Color?>.from(row)).toList();
    
    for (int r = 0; r < currentPiece.shape.length; r++) {
      for (int c = 0; c < currentPiece.shape[r].length; c++) {
        if (currentPiece.shape[r][c] == 1) {
          final y = currentY + r;
          final x = currentX + c;
          if (y >= 0 && y < boardHeight && x >= 0 && x < boardWidth) {
            newBoard[y][x] = currentPiece.color;
          }
        }
      }
    }
    return newBoard;
  }

  // 消除完整行
  (List<List<Color?>>, int) clearLines(List<List<Color?>> board) {
    final newBoard = <List<Color?>>[];
    int linesCleared = 0;
    
    for (int r = 0; r < board.length; r++) {
      if (board[r].every((cell) => cell != null)) {
        linesCleared++;
      } else {
        newBoard.add(board[r]);
      }
    }
    
    // 添加空行到顶部
    while (newBoard.length < boardHeight) {
      newBoard.insert(0, List.filled(boardWidth, null));
    }
    
    return (newBoard, linesCleared);
  }

  // 计算分数
  int calculateScore(int linesCleared) {
    const lineScores = [0, 100, 300, 500, 800];
    return lineScores[linesCleared] * level;
  }
}
