import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'level_selection_screen.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import '../services/audio_service.dart';
import '../services/game_state_manager.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
          ),
        ),
        child: Stack(
          children: [
            // Animated background particles/bubbles
            ...List.generate(10, (index) => _buildFloatingBubble(index)),

            SafeArea(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(),
                  // Logo / Title with subtle animation
                  TweenAnimationBuilder(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(seconds: 1),
                    builder: (context, double value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 20 * (1 - value)),
                          child: child,
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        const Text(
                          "AQUA SORT",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 10,
                            shadows: [
                              Shadow(color: Color(0xFF00F2FE), blurRadius: 20),
                            ],
                          ),
                        ),
                        const Text(
                          "PREMIUM EDITION",
                          style: TextStyle(
                            color: Color(0xFF00F2FE),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),

                  // Main Action Buttons
                  Consumer<GameStateManager>(
                    builder: (context, gameState, child) {
                      return _buildMenuButton(
                        context,
                        label: "PLAY",
                        icon: Icons.play_arrow_rounded,
                        onTap: () {
                          gameState.loadLevel(gameState.unlockedLevel);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const GameScreen(),
                            ),
                          );
                        },
                        isPrimary: true,
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildMenuButton(
                    context,
                    label: "LEVELS",
                    icon: Icons.grid_view_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LevelSelectionScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildMenuButton(
                    context,
                    label: "SETTINGS",
                    icon: Icons.settings_rounded,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  _buildMenuButton(
                    context,
                    label: "QUIT",
                    icon: Icons.exit_to_app_rounded,
                    onTap: () {
                      SystemNavigator.pop();
                    },
                  ),

                  const Spacer(),
                  // Version Info
                  Text(
                    "v1.1.0",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 12,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingBubble(int index) {
    final random = (index * 123.45) % 1.0;
    final size = 20.0 + (random * 80.0);
    final duration = 5 + (index % 5);

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(seconds: duration),
      builder: (context, double value, child) {
        return Positioned(
          bottom: -100 + (MediaQuery.of(context).size.height + 200) * value,
          left:
              (MediaQuery.of(context).size.width - size) *
              ((index * 0.13) % 1.0),
          child: Opacity(
            opacity: 0.1 * (1 - value),
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 50),
      child: GestureDetector(
        onTap: () {
          AudioService.playClick();
          onTap();
        },
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            gradient: isPrimary
                ? const LinearGradient(
                    colors: [Color(0xFF00F2FE), Color(0xFF4FACFE)],
                  )
                : null,
            color: isPrimary ? null : Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: isPrimary
                  ? Colors.transparent
                  : Colors.white.withOpacity(0.2),
            ),
            boxShadow: [
              if (isPrimary)
                BoxShadow(
                  color: const Color(0xFF4FACFE).withOpacity(0.4),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 15),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
