import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:game/game/game_state.dart';
import 'package:game/screens/main_menu_screen.dart';

class PauseMenuScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final gameState = Provider.of<GameState>(context, listen: false);

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.7), // Semi-transparent background
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'PAUSED',
              style: TextStyle(
                fontFamily: 'PressStart2P',
                fontSize: 40,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 50),
            _buildMenuButton(
              context,
              'RESUME',
              () {
                gameState.togglePlaying(); // Resume game
                Navigator.pop(context); // Close pause menu
              },
            ),
            SizedBox(height: 20),
            _buildMenuButton(
              context,
              'RESTART',
              () {
                gameState.startGame(); // Restart game
                Navigator.pop(context); // Close pause menu
              },
            ),
            SizedBox(height: 20),
            _buildMenuButton(
              context,
              'MAIN MENU',
              () {
                gameState.stopGame(); // Stop the game and timer
                Navigator.popUntil(context, (route) => route.isFirst); // Go back to main menu
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context, String text, VoidCallback onPressed) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueGrey[700],
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: 'PressStart2P',
          fontSize: 20,
          color: Colors.white,
        ),
      ),
    );
  }
}
