import 'tube.dart';

class GameLevel {
  final int levelNumber;
  final int maxMoves;
  final List<Tube> tubes;

  GameLevel({
    required this.levelNumber,
    required this.maxMoves,
    required this.tubes,
  });

  /// Creates a deep copy of the level state.
  /// Useful for state management and undo functionality.
  GameLevel copy() {
    return GameLevel(
      levelNumber: levelNumber,
      maxMoves: maxMoves,
      tubes: tubes.map((tube) => tube.copy()).toList(),
    );
  }

  /// Checks if the level is solved.
  /// A level is solved when all tubes are either empty or complete.
  bool get isSolved {
    return tubes.every((tube) => tube.isEmpty || tube.isComplete);
  }
}
