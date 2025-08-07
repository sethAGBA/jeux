import 'package:flutter/material.dart';
import 'package:game/screens/game_boy_screen.dart';
import 'package:game/screens/tetris_game_screen.dart';

class GameSelectionScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD3CDBF), // Couleur de fond GameBoy
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'SELECT GAME',
              style: TextStyle(
                fontFamily: 'Digital7',
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF3E3B39),
              ),
            ),
            SizedBox(height: 40),
            _buildGameButton(
              context,
              'TETRIS',
              GameBoyScreen(),
            ),
            SizedBox(height: 20),
            _buildGameButton(
              context,
              'SNAKE (Coming Soon)',
              null, // Temporarily null, will navigate to Snake game later
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameButton(BuildContext context, String text, Widget? gameScreen) {
    return ElevatedButton(
      onPressed: gameScreen != null
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => gameScreen),
              );
            }
          : null, // Disable button if gameScreen is null
      style: ElevatedButton.styleFrom(
        backgroundColor: Color(0xFF3E3B39), // Couleur des boutons
        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 18,
          color: Color(0xFFD3CDBF),
        ),
      ),
    );
  }
}
