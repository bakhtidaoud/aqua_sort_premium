import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_state_manager.dart';
import 'game_screen.dart';

class LevelSelectionScreen extends StatefulWidget {
  const LevelSelectionScreen({super.key});

  @override
  State<LevelSelectionScreen> createState() => _LevelSelectionScreenState();
}

class _LevelSelectionScreenState extends State<LevelSelectionScreen> {
  int _currentPage = 0;
  final int _levelsPerPage = 100;
  final int _totalLevels = 10000;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a2a6c), Color(0xFFb21f1f), Color(0xFFfdbb2d)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: PageView.builder(
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: (_totalLevels / _levelsPerPage).ceil(),
                  itemBuilder: (context, pageIndex) {
                    return _buildLevelGrid(pageIndex);
                  },
                ),
              ),
              _buildPageIndicator(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          const Expanded(
            child: Text(
              "SELECT LEVEL",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          const SizedBox(width: 48), // Spacer for symmetry
        ],
      ),
    );
  }

  Widget _buildLevelGrid(int pageIndex) {
    return Consumer<GameStateManager>(
      builder: (context, gameState, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
          ),
          itemCount: _levelsPerPage,
          itemBuilder: (context, index) {
            final levelNumber = (pageIndex * _levelsPerPage) + index + 1;
            final isLocked = levelNumber > gameState.unlockedLevel;
            // For now, we don't have star persistence, so we show 0 stars or 3 if completed
            final stars = levelNumber < gameState.unlockedLevel ? 3 : 0;

            return _buildLevelButton(levelNumber, isLocked, stars);
          },
        );
      },
    );
  }

  Widget _buildLevelButton(int levelNumber, bool isLocked, int stars) {
    return GestureDetector(
      onTap: isLocked
          ? null
          : () {
              context.read<GameStateManager>().loadLevel(levelNumber);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GameScreen()),
              );
            },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(isLocked ? 0.05 : 0.15),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: Colors.white.withOpacity(isLocked ? 0.1 : 0.3),
            width: 1.5,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLocked)
                  Icon(
                    Icons.lock_rounded,
                    color: Colors.white.withOpacity(0.3),
                    size: 20,
                  )
                else ...[
                  Text(
                    "$levelNumber",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(3, (index) {
                      return Icon(
                        Icons.star_rounded,
                        size: 10,
                        color: index < stars
                            ? Colors.amber
                            : Colors.white.withOpacity(0.2),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Text(
        "Page ${_currentPage + 1} of ${(_totalLevels / _levelsPerPage).ceil()}",
        style: TextStyle(
          color: Colors.white.withOpacity(0.6),
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
