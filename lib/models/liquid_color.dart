import 'package:flutter/material.dart';

class LiquidColor {
  final String id;
  final Color color;
  final List<Color> gradient;

  const LiquidColor({
    required this.id,
    required this.color,
    required this.gradient,
  });

  /// Creates a copy of this LiquidColor but with the given fields replaced with the new values.
  LiquidColor copyWith({String? id, Color? color, List<Color>? gradient}) {
    return LiquidColor(
      id: id ?? this.id,
      color: color ?? this.color,
      gradient: gradient ?? this.gradient,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LiquidColor &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          color == other.color;

  @override
  int get hashCode => id.hashCode ^ color.hashCode;
}
