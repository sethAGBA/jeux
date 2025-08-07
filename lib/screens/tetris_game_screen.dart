import 'package:game/widgets/next_piece_painter.dart';
import 'package:game/widgets/next_piece_painter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:game/game/game_state.dart';
import 'package:game/game/piece.dart';
import 'dart:async'; // Import for Timer
import 'package:game/screens/game_over_screen.dart'; // Import for GameOverScreen
import 'package:game/widgets/game_painter.dart';
import 'package:tuple/tuple.dart';

class TetrisGameScreen extends StatefulWidget {
  @override
  _TetrisGameScreenState createState() => _TetrisGameScreenState();
}

class _TetrisGameScreenState extends State<TetrisGameScreen> {
  // Couleurs LCD authentiques
  static const Color lcdPixelOn = Color(0xFF3E3B39);
  static const Color lcdPixelOff = Color(0xFFC4C0B3);
  static const Color lcdBackground = Color(0xFFD3CDBF);

  bool _showGameOverText = false;
  Timer? _blinkTimer;
  int _blinkCount = 0;

  @override
  void initState() {
    super.initState();
    // Listen for game over state changes
    Provider.of<GameState>(context, listen: false).addListener(_handleGameOver);
  }

  void _handleGameOver() {
    final gameState = Provider.of<GameState>(context, listen: false);
    if (gameState.gameOver) {
      _blinkCount = 0;
      _blinkTimer?.cancel(); // Cancel any existing timer
      _blinkTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
        setState(() {
          _showGameOverText = !_showGameOverText;
          _blinkCount++;
        });
        if (_blinkCount >= 6) { // Blink 3 times (on/off is 2 blinks)
          _blinkTimer?.cancel();
          // Navigate to GameOverScreen after blinking
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => GameOverScreen(
                finalScore: gameState.score,
                highScore: gameState.highScore,
              ),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    Provider.of<GameState>(context, listen: false).removeListener(_handleGameOver);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: _TetrisGameScreenState.lcdPixelOn, width: 3),
      ),
      child: Container(
        padding: EdgeInsets.all(6),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
        ),
        child: Row(
          children: [
            // Zone de jeu principale
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: _TetrisGameScreenState.lcdPixelOn, width: 1),
                ),
                child: Consumer<GameState>(
                  builder: (context, gameState, child) {
                    return CustomPaint(
                      painter: GamePainter(gameState: gameState),
                      child: Container(), // Le CustomPaint a besoin d'un enfant
                    );
                  },
                ),
              ),
            ),

            // Ligne de séparation verticale
            Container(
              width: 2,
              color: _TetrisGameScreenState.lcdPixelOn,
              margin: EdgeInsets.symmetric(horizontal: 4),
            ),

            // Panneau d'informations
            Expanded(
              flex: 1,
              child: Selector<GameState, ({int score, int lines, int level, int highScore, Piece nextPiece, int elapsedSeconds, bool soundOn, int volume, bool playing})>(
                selector: (_, gameState) => (
                  score: gameState.score,
                  lines: gameState.lines,
                  level: gameState.level,
                  highScore: gameState.highScore,
                  nextPiece: gameState.nextPiece,
                  elapsedSeconds: gameState.elapsedSeconds,
                  soundOn: gameState.soundOn,
                  volume: gameState.volume,
                  playing: gameState.playing,
                ),
                builder: (context, data, child) {
                  return _buildInfoPanel(data.score, data.lines, data.level, data.highScore, data.nextPiece, data.elapsedSeconds, data.soundOn, data.volume, data.playing);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  

  Widget _buildInfoPanel(int score, int lines, int level, int highScore, Piece nextPiece, int elapsedSeconds, bool soundOn, int volume, bool playing) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 5),
        _buildStatText('Points'),
        _buildStatNumber(score.toString().padLeft(5, '0')),
        SizedBox(height: 3),
        _buildStatText('Cleans'),
        _buildStatNumber(lines.toString().padLeft(5, '0')),
        SizedBox(height: 3),
        _buildStatText('Level'),
        _buildStatNumber(level.toString().padLeft(5, '0')),
        SizedBox(height: 3),
        _buildStatText('HIGH SCORE'),
        _buildStatNumber(highScore.toString().padLeft(5, '0')),
        SizedBox(height: 3),
        _buildStatText('Next'),
        SizedBox(height: 3),
        _buildNextPiece(nextPiece),
        Spacer(),

        // Temps de jeu
        _buildStatText('TIME'),
        Padding(
          padding: EdgeInsets.only(bottom: 3),
          child: _buildStatNumber('${elapsedSeconds ~/ 60}:${(elapsedSeconds % 60).toString().padLeft(2, '0')}'),
        ),

        // Icônes dynamiques
        Padding(
          padding: EdgeInsets.only(bottom: 3),
          child: Row(
            children: [
              Icon(
                soundOn ? Icons.volume_up : Icons.volume_off,
                size: 14,
                color: _TetrisGameScreenState.lcdPixelOn,
              ),
              SizedBox(width: 2),
              Row(
                children: List.generate(3, (i) => Container(
                  width: 4,
                  height: 8,
                  margin: EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: i < volume ? _TetrisGameScreenState.lcdPixelOn : _TetrisGameScreenState.lcdPixelOn.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(1),
                  ),
                )),
              ),
              SizedBox(width: 8),
              Icon(
                playing ? Icons.play_arrow : Icons.pause,
                size: 14,
                color: _TetrisGameScreenState.lcdPixelOn,
              ),
            ],
          ),
        ),
      ],
    );
  }



  Widget _buildNextPiece(Piece piece) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        border: Border.all(color: _TetrisGameScreenState.lcdPixelOn, width: 1),
      ),
      child: CustomPaint(
        painter: NextPiecePainter(piece: piece),
        child: Container(),
      ),
    );
  }

  Widget _buildStatText(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 2),
      child: Text(
        text,
        style: TextStyle(
          color: _TetrisGameScreenState.lcdPixelOn,
          fontSize: 12, // Increased font size
          fontWeight: FontWeight.bold,
          fontFamily: 'Digital7', // Apply Digital7 font
        ),
      ),
    );
  }

  Widget _buildStatNumber(String number) {
    return Padding(
      padding: EdgeInsets.only(top: 2),
      child: Text(
        number,
        style: TextStyle(
          color: _TetrisGameScreenState.lcdPixelOn,
          fontSize: 18, // Increased font size
          fontWeight: FontWeight.w900,
          letterSpacing: 0.5,
          fontFamily: 'Digital7', // Apply Digital7 font
        ),
      ),
    );
  }
}