import 'liquid_color.dart';

class Tube {
  final String id;
  final List<LiquidColor> liquids;
  final int capacity;

  Tube({required this.id, List<LiquidColor>? liquids, this.capacity = 4})
    : liquids = liquids ?? [];

  bool get isEmpty => liquids.isEmpty;
  bool get isFull => liquids.length >= capacity;

  /// A tube is complete if it's full and all liquids are the same color.
  bool get isComplete {
    if (liquids.length != capacity) return false;
    final firstColorId = liquids.first.id;
    return liquids.every((l) => l.id == firstColorId);
  }

  LiquidColor? get topColor => liquids.isNotEmpty ? liquids.last : null;

  /// Returns how many consecutive layers of the same color are at the top.
  int get topColorCount {
    if (liquids.isEmpty) return 0;
    final topId = liquids.last.id;
    int count = 0;
    for (var i = liquids.length - 1; i >= 0; i--) {
      if (liquids[i].id == topId) {
        count++;
      } else {
        break;
      }
    }
    return count;
  }

  /// Validates if liquid can be poured from this tube into [other].
  bool canPourInto(Tube other) {
    if (isEmpty) return false;
    if (other.isFull) return false;
    if (this == other) return false;

    // If other is empty, we can always pour
    if (other.isEmpty) return true;

    // Otherwise, top colors must match
    if (topColor?.id != other.topColor?.id) return false;

    // Must have enough space for the entire color group
    final availableSpace = other.capacity - other.liquids.length;
    return topColorCount <= availableSpace;
  }

  /// Pours liquid into [other] tube.
  /// Returns true if the pour was successful.
  bool pourInto(Tube other) {
    if (!canPourInto(other)) return false;

    final availableSpace = other.capacity - other.liquids.length;
    final amountToMove = topColorCount;

    // Standard rule: only pour if there is enough space for the entire color group
    if (amountToMove > availableSpace) return false;

    for (int i = 0; i < amountToMove; i++) {
      other.liquids.add(liquids.removeLast());
    }

    return true;
  }

  /// Creates a deep copy of the tube.
  Tube copy() {
    return Tube(id: id, liquids: List.from(liquids), capacity: capacity);
  }
}
