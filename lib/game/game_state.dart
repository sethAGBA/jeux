import 'dart:async';
import 'dart:math';
import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:game/game/piece.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';

class GameState with ChangeNotifier {
  final AudioPlayer _soundEffectsPlayer = AudioPlayer();
  // Game state
  int _score = 0;
  int _highScore = 0;
  int _lines = 0;
  int _level = 1;
  bool _playing = false;
  bool _gameOver = false;
  bool _isAnimatingLineClear = false;
  List<int> _linesBeingCleared = [];
  VoidCallback? onGameOver;
  int _elapsedSeconds = 0;
  late Piece _currentPiece;
  late Piece _nextPiece;
  Point<int> _ghostPiecePosition = const Point(0, 0);
  Timer? _timer; // Make timer nullable
  Timer? _moveSoundDebounceTimer;

  // Game speed (milliseconds per tick)
  final List<int> levelSpeeds = [800, 720, 630, 550, 470, 380, 300, 220, 130, 100];

  // Game grid
  static const int rows = 20;
  static const int cols = 10;
  List<List<Tetromino?>> grid = List.generate(rows, (_) => List.filled(cols, null));

  // Audio state
  bool _soundOn = true;
  int _volume = 2;

  // Getters
  int get score => _score;
  int get lines => _lines;
  int get level => _level;
  bool get playing => _playing;
  bool get gameOver => _gameOver;
  bool get isAnimatingLineClear => _isAnimatingLineClear;
  List<int> get linesBeingCleared => _linesBeingCleared;
  Piece get currentPiece => _currentPiece;
  Piece get nextPiece => _nextPiece;
  bool get soundOn => _soundOn;
  int get volume => _volume;
  int get elapsedSeconds => _elapsedSeconds;
  int get highScore => _highScore;
  Point<int> get ghostPiecePosition => _ghostPiecePosition;

  GameState() {
    _currentPiece = _randomPiece();
    _nextPiece = _randomPiece();
    loadHighScore();
  }

  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    _highScore = prefs.getInt('highScore') ?? 0;
    notifyListeners();
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('highScore', _highScore);
  }

  void startGame() {
    _playing = true;
    _gameOver = false;
    _score = 0;
    _lines = 0;
    _level = 1;
    _elapsedSeconds = 0;
    grid = List.generate(rows, (_) => List.filled(cols, null));
    _newPiece();
    notifyListeners();
  }

  // This method will be called by the AnimationController
  void update() {
    if (!_playing || _gameOver || _isAnimatingLineClear) return;

    bool pieceLocked = false; // Flag to track if piece was locked
    if (canMove(dx: 0, dy: 1)) {
      _currentPiece.position = Point(_currentPiece.position.x, _currentPiece.position.y + 1);
      _calculateGhostPiecePosition();
    } else {
      _lockPiece();
      pieceLocked = true; // Set flag if piece was locked
    }
    // Only notify listeners if the piece moved and was not locked (as _lockPiece already notifies)
    if (!pieceLocked) {
      notifyListeners();
    }
  }

  void incrementTime() {
    if (_playing && !_gameOver) {
      _elapsedSeconds++;
      notifyListeners();
    }
  }

  Piece _randomPiece() {
    final random = Random();
    final type = Tetromino.values[random.nextInt(Tetromino.values.length)];
    return Piece(type: type);
  }

  void _newPiece() {
    _currentPiece = _nextPiece;
    _nextPiece = _randomPiece();

    // Check for game over
    if (!canMove(dx: 0, dy: 0)) {
      _gameOver = true;
      _playing = false;
      _timer?.cancel();
      playGameOverSound();
    } else {
      _calculateGhostPiecePosition(); // Calculate ghost piece position for new piece only if game is not over
    }
  }

  void moveDown() {
    if (_gameOver || !_playing) return;
    if (canMove(dx: 0, dy: 1)) {
      _currentPiece.position = Point(_currentPiece.position.x, _currentPiece.position.y + 1);
      _calculateGhostPiecePosition();
      playMoveSound();
      notifyListeners();
    } else {
      _lockPiece(); // _lockPiece now handles timer reset and notification
    }
  }

  void hardDrop() {
    if (_gameOver || !_playing || _isAnimatingLineClear) return;
    while (canMove(dx: 0, dy: 1)) {
      _currentPiece.position = Point(_currentPiece.position.x, _currentPiece.position.y + 1);
    }
    playLockSound(); // Play sound once after piece has dropped
    _lockPiece(); // _lockPiece now handles timer reset and notification
  }

  void moveLeft() {
    if (_gameOver || !_playing) return;
    if (canMove(dx: -1, dy: 0)) {
      _currentPiece.position = Point(_currentPiece.position.x - 1, _currentPiece.position.y);
      _calculateGhostPiecePosition();
      playMoveSound();
      notifyListeners();
    }
  }

  void moveRight() {
    if (_gameOver || !_playing) return;
    if (canMove(dx: 1, dy: 0)) {
      _currentPiece.position = Point(_currentPiece.position.x + 1, _currentPiece.position.y);
      _calculateGhostPiecePosition();
      playMoveSound();
      notifyListeners();
    }
  }

  void rotate() {
    if (_gameOver || !_playing) return;
    _currentPiece.rotate();
    if (!canMove(dx: 0, dy: 0)) {
      _currentPiece.rotateBack();
    } else {
      _calculateGhostPiecePosition();
      playRotateSound();
    }
    notifyListeners();
  }

  bool canMove({required int dx, required int dy, bool isGhost = false}) {
    for (int i = 0; i < _currentPiece.shape.length; i++) {
      for (int j = 0; j < _currentPiece.shape[i].length; j++) {
        if (_currentPiece.shape[i][j] == 1) {
          int newX = _currentPiece.position.x + j + dx;
          int newY = _currentPiece.position.y + i + dy;

          // Check bounds
          if (newX < 0 || newX >= cols || newY >= rows) {
            return false;
          }

          // Check collision with other pieces
          // Only check if the target cell is within the grid bounds
          if (newY >= 0 && grid[newY][newX] != null) {
            return false;
          }
        }
      }
    }
    return true;
  }

  void _calculateGhostPiecePosition() {
    int ghostY = _currentPiece.position.y;
    while (canMove(dx: 0, dy: 1, isGhost: true)) {
      ghostY++;
    }
    _ghostPiecePosition = Point(_currentPiece.position.x, ghostY);
  }

  void _lockPiece() {
    playLockSound();
    for (int i = 0; i < _currentPiece.shape.length; i++) {
      for (int j = 0; j < _currentPiece.shape[i].length; j++) {
        if (_currentPiece.shape[i][j] == 1) {
          int row = _currentPiece.position.y + i;
          int col = _currentPiece.position.x + j;
          if (row >= 0 && row < rows && col >= 0 && col < cols) {
            grid[row][col] = _currentPiece.type;
          }
        }
      }
    }
    _clearLines();
    _newPiece();
    notifyListeners(); // Notify UI of new piece, grid, and score
  }

  void stopGame() {
    _playing = false;
    _timer?.cancel();
    notifyListeners();
  }

  void _clearLines() {
    int linesCleared = 0;
    List<List<Tetromino?>> newGrid = [];

    for (int i = rows - 1; i >= 0; i--) {
      if (grid[i].contains(null)) {
        // If the line is not full, keep it
        newGrid.insert(0, grid[i]); // Insert at the beginning to maintain order
      } else {
        // Line is full, clear it
        linesCleared++;
      }
    }

    // Add empty rows to the top for cleared lines
    for (int i = 0; i < linesCleared; i++) {
      newGrid.insert(0, List.filled(cols, null));
    }

    grid = newGrid; // Update the grid reference

    if (linesCleared > 0) {
      playClearSound();
      _lines += linesCleared;
      int points = 0;
      switch (linesCleared) {
        case 1:
          points = 100;
          break;
        case 2:
          points = 300;
          break;
        case 3:
          points = 500;
          break;
        case 4:
          points = 800;
          break;
      }
      _score += points * _level;

      // Check for level up
      int newLevel = (_lines ~/ 10) + 1;
      if (newLevel > _level) {
        _level = newLevel;
        // The game speed is now updated in the GameBoyScreen listener
      }
    }
  }

  void togglePlaying() {
    if (_gameOver) return;
    _playing = !_playing;
    notifyListeners();
  }

  void toggleSound() {
    _volume = (_volume + 1) % 4;
    _soundOn = _volume > 0;
    notifyListeners();
  }

  void playMoveSound() {
    _moveSoundDebounceTimer?.cancel();
    _moveSoundDebounceTimer = Timer(const Duration(milliseconds: 50), () {
      if (_soundOn) {
        _soundEffectsPlayer.play(AssetSource('sounds/gameboy-pluck-41265.mp3'), volume: _volume / 3);
      }
    });
  }

  void playRotateSound() {
    if (_soundOn) {
      _soundEffectsPlayer.play(AssetSource('sounds/gameboy-pluck-41265 (1).mp3'), volume: _volume / 3);
    }
  }

  void playLockSound() {
    if (_soundOn) {
      _soundEffectsPlayer.play(AssetSource('sounds/bit_bomber1-89534.mp3'), volume: _volume / 3);
    }
  }

  void playClearSound() {
    if (_soundOn) {
      _soundEffectsPlayer.play(AssetSource('sounds/cartoon_16-74046.mp3'), volume: _volume / 3);
    }
  }

  void playGameOverSound() {
    if (_soundOn) {
      _soundEffectsPlayer.play(AssetSource('sounds/8bit-ringtone-free-to-use-loopable-44702.mp3'), volume: _volume / 3);
    }
  }

  void playToggleSound() {
    if (_soundOn) {
      _soundEffectsPlayer.play(AssetSource('sounds/gameboy-pluck-41265.mp3'), volume: _volume / 3);
    }
  }

  @override
  void dispose() {
    _soundEffectsPlayer.dispose();
    _timer?.cancel();
    _moveSoundDebounceTimer?.cancel();
    super.dispose();
  }
}

  
