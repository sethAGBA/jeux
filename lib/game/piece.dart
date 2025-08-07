import 'package:flutter/material.dart';

enum Tetromino { L, J, I, O, S, Z, T }

// A simple Point class
class Point<T extends num> {
  final T x;
  final T y;

  const Point(this.x, this.y);
}

class Piece {
  final Tetromino type;
  Point<int> position;
  int _rotationState = 0;

  // All rotation states for each piece
  static final Map<Tetromino, List<List<List<int>>>> _allShapes = {
    Tetromino.L: [
      [ [0, 1, 0], [0, 1, 0], [0, 1, 1] ],
      [ [0, 0, 0], [1, 1, 1], [1, 0, 0] ],
      [ [1, 1, 0], [0, 1, 0], [0, 1, 0] ],
      [ [0, 0, 1], [1, 1, 1], [0, 0, 0] ]
    ],
    Tetromino.J: [
      [ [0, 1, 0], [0, 1, 0], [1, 1, 0] ],
      [ [1, 0, 0], [1, 1, 1], [0, 0, 0] ],
      [ [0, 1, 1], [0, 1, 0], [0, 1, 0] ],
      [ [0, 0, 0], [1, 1, 1], [0, 0, 1] ]
    ],
    Tetromino.I: [
      [ [0, 0, 1, 0], [0, 0, 1, 0], [0, 0, 1, 0], [0, 0, 1, 0] ],
      [ [0, 0, 0, 0], [1, 1, 1, 1], [0, 0, 0, 0], [0, 0, 0, 0] ]
    ],
    Tetromino.O: [
      [ [1, 1], [1, 1] ]
    ],
    Tetromino.S: [
      [ [0, 1, 1], [1, 1, 0], [0, 0, 0] ],
      [ [0, 1, 0], [0, 1, 1], [0, 0, 1] ]
    ],
    Tetromino.Z: [
      [ [1, 1, 0], [0, 1, 1], [0, 0, 0] ],
      [ [0, 0, 1], [0, 1, 1], [0, 1, 0] ]
    ],
    Tetromino.T: [
      [ [0, 1, 0], [1, 1, 1], [0, 0, 0] ],
      [ [0, 1, 0], [0, 1, 1], [0, 1, 0] ],
      [ [0, 0, 0], [1, 1, 1], [0, 1, 0] ],
      [ [0, 1, 0], [1, 1, 0], [0, 1, 0] ]
    ]
  };

  late List<List<int>> shape;

  Piece({required this.type, this.position = const Point(0, 0)}) {
    shape = _allShapes[type]![0];
  }

  List<List<List<int>>> get _rotations => _allShapes[type]!;

  void rotate() {
    _rotationState = (_rotationState + 1) % _rotations.length;
    shape = _rotations[_rotationState];
  }

  void rotateBack() {
    _rotationState = (_rotationState - 1 + _rotations.length) % _rotations.length;
    shape = _rotations[_rotationState];
  }
}