import 'dart:collection';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/game_level.dart';
import '../models/tube.dart';
import 'level_generator.dart';
import 'audio_service.dart';

enum GameStatus { playing, won, lost }

class GameStateManager extends ChangeNotifier {
  GameLevel? _currentLevel;
  GameStatus _status = GameStatus.playing;
  int _moveCount = 0;
  int _unlockedLevel = 1;

  // Undo/Redo stacks
  final ListQueue<List<Tube>> _undoStack = ListQueue<List<Tube>>();
  final ListQueue<List<Tube>> _redoStack = ListQueue<List<Tube>>();

  GameStateManager() {
    _loadProgress();
  }

  // Getters
  GameLevel? get currentLevel => _currentLevel;
  GameStatus get status => _status;
  int get moveCount => _moveCount;
  int get unlockedLevel => _unlockedLevel;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void _loadProgress() {
    final box = Hive.box('progress');
    _unlockedLevel = box.get('unlockedLevel', defaultValue: 1);
    notifyListeners();
  }

  void _saveProgress() {
    final box = Hive.box('progress');
    box.put('unlockedLevel', _unlockedLevel);
  }

  /// Initializes a level
  void loadLevel(int levelNumber) {
    _currentLevel = LevelGenerator.generateLevel(levelNumber);
    _status = GameStatus.playing;
    _moveCount = 0;
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }

  /// Resets the current level to its initial state
  void resetLevel() {
    if (_currentLevel == null) return;
    loadLevel(_currentLevel!.levelNumber);
  }

  /// Attempts to pour from [fromTubeIndex] to [toTubeIndex]
  bool makeMove(int fromTubeIndex, int toTubeIndex) {
    if (_status != GameStatus.playing || _currentLevel == null) return false;

    final tubes = _currentLevel!.tubes;
    if (fromTubeIndex < 0 || fromTubeIndex >= tubes.length) return false;
    if (toTubeIndex < 0 || toTubeIndex >= tubes.length) return false;

    final fromTube = tubes[fromTubeIndex];
    final toTube = tubes[toTubeIndex];

    if (fromTube.canPourInto(toTube)) {
      // Save state for undo
      _saveStateToUndo();
      _redoStack.clear();

      // Perform the pour
      fromTube.pourInto(toTube);
      _moveCount++;

      AudioService.playPour();

      _checkGameStatus();
      notifyListeners();
      return true;
    }

    return false;
  }

  /// Undoes the last move
  void undo() {
    if (!canUndo || _currentLevel == null) return;

    // Save current state to redo stack
    _redoStack.addLast(_currentLevel!.tubes.map((t) => t.copy()).toList());

    // Restore from undo stack
    final previousTubes = _undoStack.removeLast();
    _currentLevel = GameLevel(
      levelNumber: _currentLevel!.levelNumber,
      maxMoves: _currentLevel!.maxMoves,
      tubes: previousTubes,
    );

    _moveCount--;
    _status = GameStatus.playing; // Revert won/lost if undoing
    notifyListeners();
  }

  /// Redoes a previously undone move
  void redo() {
    if (!canRedo || _currentLevel == null) return;

    // Save current state to undo stack
    _undoStack.addLast(_currentLevel!.tubes.map((t) => t.copy()).toList());

    // Restore from redo stack
    final nextTubes = _redoStack.removeLast();
    _currentLevel = GameLevel(
      levelNumber: _currentLevel!.levelNumber,
      maxMoves: _currentLevel!.maxMoves,
      tubes: nextTubes,
    );

    _moveCount++;
    _checkGameStatus();
    notifyListeners();
  }

  /// Simple hint system: finds the first valid move
  List<int>? getHint() {
    if (_currentLevel == null || _status != GameStatus.playing) return null;

    final tubes = _currentLevel!.tubes;
    for (int i = 0; i < tubes.length; i++) {
      if (tubes[i].isEmpty) continue;
      for (int j = 0; j < tubes.length; j++) {
        if (i == j) continue;
        if (tubes[i].canPourInto(tubes[j])) {
          return [i, j];
        }
      }
    }
    return null;
  }

  void _saveStateToUndo() {
    if (_currentLevel == null) return;
    _undoStack.addLast(_currentLevel!.tubes.map((t) => t.copy()).toList());

    // Limit undo stack size to 50 moves to save memory
    if (_undoStack.length > 50) {
      _undoStack.removeFirst();
    }
  }

  void _checkGameStatus() {
    if (_currentLevel == null) return;

    if (_currentLevel!.isSolved) {
      _status = GameStatus.won;
      AudioService.playWin();

      // Unlock next level if this was the highest unlocked level
      if (_currentLevel!.levelNumber == _unlockedLevel) {
        _unlockedLevel++;
        _saveProgress();
      }
    } else {
      // Check if any moves are possible
      bool possible = false;
      final tubes = _currentLevel!.tubes;
      for (int i = 0; i < tubes.length; i++) {
        for (int j = 0; j < tubes.length; j++) {
          if (i == j) continue;
          if (tubes[i].canPourInto(tubes[j])) {
            possible = true;
            break;
          }
        }
        if (possible) break;
      }

      if (!possible) {
        _status = GameStatus.lost;
      }
    }
  }
}
