import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_state_manager.dart';
import '../screens/settings_screen.dart';
import '../services/audio_service.dart';

class ControlPanel extends StatelessWidget {
  const ControlPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GameStateManager>(
      builder: (context, gameState, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.15)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(25),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 1. Moves Counter
                  _buildCounter(
                    context,
                    "MOVES",
                    gameState.moveCount.toString(),
                  ),

                  // 2. Action Buttons
                  Row(
                    children: [
                      _buildIconButton(
                        context,
                        icon: Icons.undo_rounded,
                        onPressed: gameState.canUndo
                            ? () => gameState.undo()
                            : null,
                        tooltip: "Undo",
                      ),
                      const SizedBox(width: 4),
                      _buildIconButton(
                        context,
                        icon: Icons.redo_rounded,
                        onPressed: gameState.canRedo
                            ? () => gameState.redo()
                            : null,
                        tooltip: "Redo",
                      ),
                      const SizedBox(width: 4),
                      _buildIconButton(
                        context,
                        icon: Icons.refresh_rounded,
                        onPressed: () => gameState.resetLevel(),
                        tooltip: "Reset",
                      ),
                    ],
                  ),

                  // 3. Hint Button (Striking)
                  _buildHintButton(context, gameState),

                  // 4. Settings
                  _buildIconButton(
                    context,
                    icon: Icons.settings_rounded,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                        ),
                      );
                    },
                    tooltip: "Settings",
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCounter(BuildContext context, String label, String value) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildIconButton(
    BuildContext context, {
    required IconData icon,
    VoidCallback? onPressed,
    String? tooltip,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed == null
            ? null
            : () {
                AudioService.playClick();
                onPressed();
              },
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(onPressed == null ? 0.05 : 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Colors.white.withOpacity(onPressed == null ? 0.3 : 1.0),
            size: 20,
          ),
        ),
      ),
    );
  }

  Widget _buildHintButton(BuildContext context, GameStateManager gameState) {
    return GestureDetector(
      onTap: () {
        AudioService.playClick();
        final hint = gameState.getHint();
        if (hint != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Hint: Try pouring from tube ${hint[0] + 1} to ${hint[1] + 1}",
              ),
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.deepPurpleAccent,
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF6A11CB), Color(0xFF2575FC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2575FC).withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.lightbulb_rounded, color: Colors.white, size: 18),
            SizedBox(width: 4),
            Text(
              "HINT",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
