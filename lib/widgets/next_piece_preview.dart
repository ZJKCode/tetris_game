import 'package:flutter/material.dart';
import '../models/tetromino.dart';

class NextPiecePreview extends StatelessWidget {
  final Tetromino? piece;
  final double size;

  const NextPiecePreview({
    super.key,
    this.piece,
    this.size = 80,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24, width: 2),
        borderRadius: BorderRadius.circular(8),
        color: const Color(0xFF0f0f23),
      ),
      child: piece == null
          ? const SizedBox()
          : Center(
              child: _buildPiece(piece!),
            ),
    );
  }

  Widget _buildPiece(Tetromino piece) {
    final cellSize = size / 5;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: piece.shape.map((row) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: row.map((cell) {
            return Container(
              width: cellSize - 2,
              height: cellSize - 2,
              margin: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                color: cell == 1 ? piece.color : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
                border: cell == 1
                    ? Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 0.5,
                      )
                    : null,
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }
}