import 'package:flutter/material.dart';

enum TetrominoType { I, O, T, S, Z, J, L }

class Tetromino {
  final TetrominoType type;
  final List<List<int>> shape;
  final Color color;

  Tetromino({
    required this.type,
    required this.shape,
    required this.color,
  });

  // 获取旋转后的形状
  List<List<int>> get rotated {
    final rows = shape.length;
    final cols = shape[0].length;
    final rotated = List.generate(cols, (i) => List.filled(rows, 0));
    
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        rotated[c][rows - 1 - r] = shape[r][c];
      }
    }
    return rotated;
  }

  // 工厂方法：创建各种方块
  static Tetromino create(TetrominoType type) {
    switch (type) {
      case TetrominoType.I:
        return Tetromino(
          type: type,
          shape: [
            [1, 1, 1, 1],
          ],
          color: Colors.cyan,
        );
      case TetrominoType.O:
        return Tetromino(
          type: type,
          shape: [
            [1, 1],
            [1, 1],
          ],
          color: Colors.yellow,
        );
      case TetrominoType.T:
        return Tetromino(
          type: type,
          shape: [
            [0, 1, 0],
            [1, 1, 1],
          ],
          color: Colors.purple,
        );
      case TetrominoType.S:
        return Tetromino(
          type: type,
          shape: [
            [0, 1, 1],
            [1, 1, 0],
          ],
          color: Colors.green,
        );
      case TetrominoType.Z:
        return Tetromino(
          type: type,
          shape: [
            [1, 1, 0],
            [0, 1, 1],
          ],
          color: Colors.red,
        );
      case TetrominoType.J:
        return Tetromino(
          type: type,
          shape: [
            [1, 0, 0],
            [1, 1, 1],
          ],
          color: Colors.blue,
        );
      case TetrominoType.L:
        return Tetromino(
          type: type,
          shape: [
            [0, 0, 1],
            [1, 1, 1],
          ],
          color: Colors.orange,
        );
    }
  }

  static Tetromino random() {
    final types = TetrominoType.values;
    return create(types[DateTime.now().millisecond % types.length]);
  }
}
