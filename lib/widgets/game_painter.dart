
import 'package:flutter/material.dart';
import 'package:game/game/game_state.dart';
import 'package:game/game/piece.dart';

class GamePainter extends CustomPainter {
  final GameState gameState;

  // Cache des paints pour la performance
  final Map<Tetromino?, Paint> _paints = {};
  final Paint _ghostPaint = Paint()..color = const Color(0xFF3E3B39).withOpacity(0.3);
  final Paint _backgroundPaint = Paint()..color = const Color(0xFFD3CDBF);
  final Paint _pixelOffPaint = Paint()..color = const Color(0xFFC4C0B3);
  final Paint _pixelOnPaint = Paint()..color = const Color(0xFF3E3B39);

  GamePainter({required this.gameState}) {
    // Initialise les paints pour chaque type de Tetromino
    for (var type in Tetromino.values) {
      _paints[type] = Paint()..color = _pixelOnPaint.color;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double cellWidth = size.width / GameState.cols;
    final double cellHeight = size.height / GameState.rows;

    // Dessine le fond
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), _backgroundPaint);

    // Dessine la grille avec les pièces déjà posées
    for (int row = 0; row < GameState.rows; row++) {
      for (int col = 0; col < GameState.cols; col++) {
        final tetromino = gameState.grid[row][col];
        final paint = tetromino != null ? _paints[tetromino]! : _pixelOffPaint;
        canvas.drawRect(
          Rect.fromLTWH(col * cellWidth, row * cellHeight, cellWidth -1, cellHeight -1),
          paint,
        );
      }
    }

    // Dessine la pièce fantôme
    if (!gameState.gameOver && !gameState.isAnimatingLineClear) {
      _drawPiece(canvas, cellWidth, cellHeight, gameState.ghostPiecePosition, gameState.currentPiece, _ghostPaint);
    }

    // Dessine la pièce actuelle
    if (!gameState.gameOver && !gameState.isAnimatingLineClear) {
      _drawPiece(canvas, cellWidth, cellHeight, gameState.currentPiece.position, gameState.currentPiece, _pixelOnPaint);
    }
     // Gère l'animation de suppression de ligne
    if (gameState.isAnimatingLineClear) {
      // Simple effet de clignotement
      final bool isVisible = DateTime.now().millisecondsSinceEpoch % 500 > 250;
      if (isVisible) {
        for (var row in gameState.linesBeingCleared) {
          canvas.drawRect(
            Rect.fromLTWH(0, row * cellHeight, size.width, cellHeight),
            _pixelOnPaint,
          );
        }
      }
    }
  }

  void _drawPiece(Canvas canvas, double cellWidth, double cellHeight, Point<int> position, Piece piece, Paint paint) {
    for (int i = 0; i < piece.shape.length; i++) {
      for (int j = 0; j < piece.shape[i].length; j++) {
        if (piece.shape[i][j] == 1) {
          final row = position.y + i;
          final col = position.x + j;
          canvas.drawRect(
            Rect.fromLTWH(col * cellWidth, row * cellHeight, cellWidth - 1, cellHeight - 1),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) {
    // Redessine uniquement si l'état du jeu a changé
    return oldDelegate.gameState != gameState;
  }
}
