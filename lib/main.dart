import 'package:flutter/material.dart';
import 'package:game/screens/game_selection_screen.dart';
import 'package:provider/provider.dart';
import 'package:game/game/game_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final gameState = GameState();
  await gameState.loadHighScore();

  runApp(
    ChangeNotifierProvider.value(
      value: gameState,
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Brick Game',
      theme: ThemeData(
        primarySwatch: Colors.yellow,
        fontFamily: 'PressStart2P',
      ),
      home: GameSelectionScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
