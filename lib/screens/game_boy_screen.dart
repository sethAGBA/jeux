
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:game/screens/tetris_game_screen.dart';
import 'package:game/screens/game_over_screen.dart';
import 'package:game/screens/pause_menu_screen.dart';
import 'package:game/widgets/arrow_painter.dart';
import 'package:provider/provider.dart';
import 'package:game/game/game_state.dart';


class GameBoyScreen extends StatefulWidget {
  @override
  _GameBoyScreenState createState() => _GameBoyScreenState();
}

class _GameBoyScreenState extends State<GameBoyScreen> with TickerProviderStateMixin {
  
  final AudioPlayer _musicPlayer = AudioPlayer();

  late AnimationController _ledAnimationController;
  late AnimationController _gameLoopController;
  late Animation<double> _ledAnimation;
  Timer? _elapsedTimeTimer;

  // Noms des boutons pour gérer leur état de pression
  static const String BTN_UP = 'up';
  static const String BTN_DOWN = 'down';
  static const String BTN_LEFT = 'left';
  static const String BTN_RIGHT = 'right';
  static const String BTN_DROP = 'drop';
  static const String BTN_ROTATE = 'rotate';
  static const String BTN_SOUND = 'sound';
  static const String BTN_PAUSE = 'pause';
  static const String BTN_START = 'start';
  static const String BTN_SETTINGS = 'settings';

  // Map pour suivre quel bouton est actuellement pressé
  final Map<String, bool> _buttonsPressed = {
    BTN_UP: false,
    BTN_DOWN: false,
    BTN_LEFT: false,
    BTN_RIGHT: false,
    BTN_DROP: false,
    BTN_ROTATE: false,
    BTN_SOUND: false,
    BTN_PAUSE: false,
    BTN_START: false,
    BTN_SETTINGS: false,
  };

  @override
  void initState() {
    super.initState();
    final gameState = Provider.of<GameState>(context, listen: false);
    _initMusic(gameState);
    _initLedAnimation();
    _initGameLoop();
    // Listen to game state changes
    gameState.addListener(_onGameStateChanged);
  }

  void _initGameLoop() {
    final gameState = Provider.of<GameState>(context, listen: false);
    _gameLoopController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: gameState.levelSpeeds[gameState.level - 1]),
    )..addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        gameState.update();
        _gameLoopController.reset();
        _gameLoopController.forward();
      }
    });
  }

  void _onGameStateChanged() {
    final gameState = Provider.of<GameState>(context, listen: false);

    // Update LED animation
    if (gameState.playing) {
      if (_ledAnimationController.isAnimating) {
        _ledAnimationController.stop();
        _ledAnimationController.value = 1.0; // Solid ON
      }
    } else {
      if (!_ledAnimationController.isAnimating) {
        _ledAnimationController.repeat(reverse: true); // Blinking
      }
    }

    // Update music and game loop
    if (gameState.playing) {
      _gameLoopController.forward();
      _elapsedTimeTimer?.cancel();
      _elapsedTimeTimer = Timer.periodic(const Duration(seconds: 1), (_) => gameState.incrementTime());
      if (gameState.soundOn) _musicPlayer.resume();
    } else {
      _gameLoopController.stop();
      _elapsedTimeTimer?.cancel();
      _musicPlayer.pause();
    }

    // Update game speed if level changed
    if (gameState.level -1 < gameState.levelSpeeds.length) {
      _gameLoopController.duration = Duration(milliseconds: gameState.levelSpeeds[gameState.level - 1]);
    }
  }

  

  void _initMusic(GameState gameState) async {
    await _musicPlayer.setReleaseMode(ReleaseMode.loop);
    await _musicPlayer.setSource(AssetSource('sounds/8bit-music-for-game-68698.mp3'));
    await _musicPlayer.setVolume(0.3); // Volume de fond faible
    if (gameState.playing && gameState.soundOn) {
      await _musicPlayer.resume();
    }
  }

  void _initLedAnimation() {
    _ledAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _ledAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _ledAnimationController, curve: Curves.easeInOut),
    );
    final gameState = Provider.of<GameState>(context, listen: false);
    if (!gameState.playing) {
      _ledAnimationController.repeat(reverse: true);
    }
  }

  Timer? _continuousMoveTimer;

  // Méthode générique pour gérer la pression des boutons
  void _onButtonPressed(String buttonName) {
    setState(() {
      _buttonsPressed[buttonName] = true;
    });
    Future.delayed(const Duration(milliseconds: 150), () {
      if (mounted) {
        setState(() {
          _buttonsPressed[buttonName] = false;
        });
      }
    });

    final gameState = Provider.of<GameState>(context, listen: false);

    // Logique spécifique à chaque bouton
    switch (buttonName) {
      case BTN_SOUND:
        _toggleSound(gameState);
        break;
      case BTN_PAUSE:
        gameState.togglePlaying();
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return PauseMenuScreen();
          },
        );
        break;
      case BTN_START:
        gameState.startGame();
        break;
      case BTN_ROTATE:
        gameState.rotate();
        break;
      case BTN_DROP:
        gameState.hardDrop();
        break;
      case BTN_SETTINGS:
        Navigator.pop(context);
        break;
    }
  }

  void _startContinuousMove(Function moveFunction, {Duration initialDelay = const Duration(milliseconds: 300), Duration interval = const Duration(milliseconds: 100)}) {
    _continuousMoveTimer?.cancel(); // Cancel any existing timer
    moveFunction(); // Execute once immediately
    _continuousMoveTimer = Timer.periodic(interval, (timer) {
      moveFunction();
    });
  }

  void _stopContinuousMove() {
    _continuousMoveTimer?.cancel();
    _continuousMoveTimer = null;
  }

  @override
  void dispose() {
    
    _musicPlayer.dispose();
    _ledAnimationController.dispose();
    _gameLoopController.dispose();
    _elapsedTimeTimer?.cancel();
    _continuousMoveTimer?.cancel(); // Add this line
    Provider.of<GameState>(context, listen: false).removeListener(_onGameStateChanged);
    super.dispose();
  }

  void _toggleSound(GameState gameState) async {
    gameState.toggleSound();
    gameState.playToggleSound();

    if (gameState.soundOn) {
      await _musicPlayer.setVolume(0.3);
      if (gameState.playing) {
        await _musicPlayer.resume();
      }
    } else {
      await _musicPlayer.setVolume(0.0);
      await _musicPlayer.pause();
    }
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFD700),
      body: SafeArea(
        child: Stack(
          children: [
            // LED Power animée
            Positioned(
              top: 4,
              left: 38,
              child: FadeTransition(
                opacity: _ledAnimationController.drive(CurveTween(curve: Curves.easeInOut)),
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 60,
              left: 40,
              child: Row(
                children: List.generate(6, (i) => Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2),
                  child: Container(
                    width: 5,
                    height: 15,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                )),
              ),
            ),
            // Colonne principale
            Column(
              children: [
                // Écran LCD
                Expanded(
                  flex: 3,
                  child: Center(
                    child: Container(
                      margin: EdgeInsets.all(20),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black, width: 6),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black38,
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                        color: const Color(0xFF2F2F2F),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            left: 0,
                            top: 0,
                            child: Container(
                              width: 120,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withOpacity(0.18),
                                    Colors.transparent,
                                  ],
                                ),
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(40),
                                ),
                              ),
                            ),
                          ),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: const Color(0xFFD3CDBF),
                            ),
                            child: TetrisGameScreen(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Zone des contrôles
                Expanded(
                  flex: 2,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        // Boutons de fonction
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            _buildCircularFunctionButton('SOUND', Colors.green, BTN_SOUND),
                            SizedBox(width: 12),
                            _buildCircularFunctionButton('PAUSE', Colors.orange, BTN_PAUSE),
                            SizedBox(width: 12),
                            _buildCircularFunctionButton('START', Colors.blue, BTN_START),
                            SizedBox(width: 12),
                            _buildCircularFunctionButton('SETTINGS', Colors.blueGrey, BTN_SETTINGS),
                          ],
                        ),
                        SizedBox(height: 30),

                        // Contrôles principaux
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _buildActionButtons(),
                            _buildDPad(),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget pour un bouton de fonction (SOUND, PAUSE, RESET)
  Widget _buildCircularFunctionButton(String text, Color color, String buttonName) {
    bool isPressed = _buttonsPressed[buttonName] ?? false;
    return GestureDetector(
      onTapDown: (_) => _onButtonPressed(buttonName),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isPressed ? color.withOpacity(0.7) : color,
              shape: BoxShape.circle,
              boxShadow: isPressed
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black26,
                        offset: Offset(0, 2),
                        blurRadius: 2,
                      ),
                    ],
            ),
          ),
          SizedBox(height: 5),
          Text(
            text,
            style: TextStyle(
              color: Colors.black,
              fontSize: 8,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // Widget pour le D-Pad
  Widget _buildDPad() {
    return Container(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _buildDPadButton(alignment: Alignment.topCenter, buttonName: BTN_UP, icon: Icons.arrow_upward),
          _buildDPadButton(alignment: Alignment.centerRight, buttonName: BTN_RIGHT, icon: Icons.arrow_forward),
          _buildDPadButton(alignment: Alignment.bottomCenter, buttonName: BTN_DOWN, icon: Icons.arrow_downward),
          _buildDPadButton(alignment: Alignment.centerLeft, buttonName: BTN_LEFT, icon: Icons.arrow_back),
          Positioned(
            child: SizedBox(
              width: 40,
              height: 40,
              child: CustomPaint(
                painter: ArrowPainter(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget pour un bouton individuel du D-Pad
  Widget _buildDPadButton({required Alignment alignment, required String buttonName, required IconData icon}) {
    bool isPressed = _buttonsPressed[buttonName] ?? false;
    final gameState = Provider.of<GameState>(context, listen: false);

    Function? moveFunction;
    switch (buttonName) {
      case BTN_LEFT:
        moveFunction = gameState.moveLeft;
        break;
      case BTN_RIGHT:
        moveFunction = gameState.moveRight;
        break;
      case BTN_DOWN:
        moveFunction = gameState.moveDown;
        break;
      case BTN_UP:
        // For UP, it's usually a single press for rotation or hard drop, not continuous movement.
        // We'll keep it as a single press for now, or you can assign a specific action.
        moveFunction = () { /* No action for UP by default, or assign rotate/hard drop */ };
        break;
    }

    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTapDown: (_) {
          setState(() {
            _buttonsPressed[buttonName] = true;
          });
          if (buttonName == BTN_LEFT || buttonName == BTN_RIGHT || buttonName == BTN_DOWN) {
            _startContinuousMove(moveFunction!);
          } else {
            // For other buttons like BTN_UP, just trigger once
            moveFunction!();
          }
        },
        onTapUp: (_) {
          setState(() {
            _buttonsPressed[buttonName] = false;
          });
          _stopContinuousMove();
        },
        onTapCancel: () {
          setState(() {
            _buttonsPressed[buttonName] = false;
          });
          _stopContinuousMove();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: isPressed ? const Color(0xFF314D9E) : const Color(0xFF4169E1),
            shape: BoxShape.circle,
            boxShadow: isPressed
                ? []
                : [
                    BoxShadow(
                      color: Colors.black26,
                      offset: Offset(0, 3),
                      blurRadius: 3,
                    ),
                  ],
          ),
          child: Icon(icon, color: Colors.black.withOpacity(0.6), size: 24),
        ),
      ),
    );
  }

  // Widget pour les boutons d'action (DROP, ROTATE)
  Widget _buildActionButtons() {
    return Row(
      children: [
        _buildActionButton('ROTATE', BTN_ROTATE, 60),
        SizedBox(width: 15),
        _buildActionButton('DROP', BTN_DROP, 80),
      ],
    );
  }

  // Widget pour un bouton d'action individuel
  Widget _buildActionButton(String text, String buttonName, double size) {
    bool isPressed = _buttonsPressed[buttonName] ?? false;
    return GestureDetector(
      onTapDown: (_) => _onButtonPressed(buttonName),
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: isPressed ? const Color(0xFF314D9E) : const Color(0xFF4169E1),
              shape: BoxShape.circle,
              boxShadow: isPressed
                  ? []
                  : [
                      BoxShadow(
                        color: Colors.black26,
                        offset: Offset(0, 3),
                        blurRadius: 3,
                      ),
                    ],
            ),
          ),
          SizedBox(height: 10),
          Text(
            text,
            style: TextStyle(
              color: Colors.black,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
