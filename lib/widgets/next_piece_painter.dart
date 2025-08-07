
import 'package:flutter/material.dart';
import 'package:game/game/piece.dart';

class NextPiecePainter extends CustomPainter {
  final Piece piece;
  final Paint _pixelOnPaint = Paint()..color = const Color(0xFF3E3B39);
  final Paint _pixelOffPaint = Paint()..color = const Color(0xFFC4C0B3);
  final Paint _backgroundPaint = Paint()..color = const Color(0xFFD3CDBF);

  NextPiecePainter({required this.piece});

  @override
  void paint(Canvas canvas, Size size) {
    final double cellWidth = size.width / 4;
    final double cellHeight = size.height / 4;

    // Dessine le fond
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _backgroundPaint);

    // Dessine les cellules vides
    for (int row = 0; row < 4; row++) {
      for (int col = 0; col < 4; col++) {
        canvas.drawRect(
          Rect.fromLTWH(col * cellWidth, row * cellHeight, cellWidth - 1, cellHeight - 1),
          _pixelOffPaint,
        );
      }
    }

    // Dessine la pièce
    for (int i = 0; i < piece.shape.length; i++) {
      for (int j = 0; j < piece.shape[i].length; j++) {
        if (piece.shape[i][j] == 1) {
          final row = i;
          final col = j;
          canvas.drawRect(
            Rect.fromLTWH(col * cellWidth, row * cellHeight, cellWidth - 1, cellHeight - 1),
            _pixelOnPaint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant NextPiecePainter oldDelegate) {
    // Redessine uniquement si la pièce a changé
    return oldDelegate.piece != piece;
  }
}
