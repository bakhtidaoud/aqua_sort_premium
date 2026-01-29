import 'dart:math';
import 'package:flutter/material.dart';
import '../models/game_level.dart';
import '../models/liquid_color.dart';
import '../models/tube.dart';

class LevelGenerator {
  static final List<LiquidColor> _allColors = [
    LiquidColor(
      id: '1',
      color: const Color(0xFFE91E63),
      gradient: [const Color(0xFFF06292), const Color(0xFFE91E63)],
    ), // Pink
    LiquidColor(
      id: '2',
      color: const Color(0xFF2196F3),
      gradient: [const Color(0xFF64B5F6), const Color(0xFF2196F3)],
    ), // Blue
    LiquidColor(
      id: '3',
      color: const Color(0xFF4CAF50),
      gradient: [const Color(0xFF81C784), const Color(0xFF4CAF50)],
    ), // Green
    LiquidColor(
      id: '4',
      color: const Color(0xFFFFEB3B),
      gradient: [const Color(0xFFFFF176), const Color(0xFFFFEB3B)],
    ), // Yellow
    LiquidColor(
      id: '5',
      color: const Color(0xFFFF9800),
      gradient: [const Color(0xFFFFB74D), const Color(0xFFFF9800)],
    ), // Orange
    LiquidColor(
      id: '6',
      color: const Color(0xFF9C27B0),
      gradient: [const Color(0xFFBA68C8), const Color(0xFF9C27B0)],
    ), // Purple
    LiquidColor(
      id: '7',
      color: const Color(0xFF00BCD4),
      gradient: [const Color(0xFF4DD0E1), const Color(0xFF00BCD4)],
    ), // Cyan
    LiquidColor(
      id: '8',
      color: const Color(0xFF795548),
      gradient: [const Color(0xFFA1887F), const Color(0xFF795548)],
    ), // Brown
    LiquidColor(
      id: '9',
      color: const Color(0xFF607D8B),
      gradient: [const Color(0xFF90A4AE), const Color(0xFF607D8B)],
    ), // Blue Grey
    LiquidColor(
      id: '10',
      color: const Color(0xFFFF5252),
      gradient: [const Color(0xFFFF8A80), const Color(0xFFFF5252)],
    ), // Red
    LiquidColor(
      id: '11',
      color: const Color(0xFF009688),
      gradient: [const Color(0xFF4DB6AC), const Color(0xFF009688)],
    ), // Teal
    LiquidColor(
      id: '12',
      color: const Color(0xFFCDDC39),
      gradient: [const Color(0xFFDCE775), const Color(0xFFCDDC39)],
    ), // Lime
  ];

  /// Generates a GameLevel based on the level number.
  /// Uses a seed for deterministic generation of up to 10,000 levels.
  static GameLevel generateLevel(int levelNumber) {
    final random = Random(levelNumber);

    // Determine number of colors based on level (6 to 12)
    // Starting with 6 colors + 2 empty tubes = 8 tubes total
    int colorCount = 6;
    if (levelNumber < 5) {
      colorCount = 6;
    } else if (levelNumber < 20) {
      colorCount = 7;
    } else if (levelNumber < 50) {
      colorCount = 8;
    } else {
      colorCount = min(12, 8 + (levelNumber ~/ 100));
    }

    // Number of empty tubes
    int emptyTubes = 2;
    if (colorCount > 8)
      emptyTubes = 3; // More empty tubes for higher difficulty

    // Select colors for this level
    final selectedColors = List<LiquidColor>.from(_allColors)..shuffle(random);
    final levelColors = selectedColors.take(colorCount).toList();

    // Create all liquid units (4 of each color)
    List<LiquidColor> allLiquids = [];
    for (var color in levelColors) {
      for (int i = 0; i < 4; i++) {
        allLiquids.add(color);
      }
    }

    // Shuffle liquids
    allLiquids.shuffle(random);

    // Distribute into tubes
    List<Tube> tubes = [];
    for (int i = 0; i < colorCount; i++) {
      List<LiquidColor> tubeLiquids = [];
      for (int j = 0; j < 4; j++) {
        if (allLiquids.isNotEmpty) {
          tubeLiquids.add(allLiquids.removeLast());
        }
      }
      tubes.add(Tube(id: 'tube_$i', liquids: tubeLiquids));
    }

    // Add empty tubes
    for (int i = 0; i < emptyTubes; i++) {
      tubes.add(Tube(id: 'empty_${i + colorCount}', liquids: []));
    }

    // Calculate max moves (par) based on complexity
    // More colors and higher level = more moves allowed
    int maxMoves = (colorCount * 5) + (levelNumber ~/ 50) + 10;

    return GameLevel(
      levelNumber: levelNumber,
      maxMoves: maxMoves,
      tubes: tubes,
    );
  }
}
