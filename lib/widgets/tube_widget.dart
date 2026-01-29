import 'package:flutter/material.dart';
import '../models/tube.dart';
import 'liquid_widget.dart';

class TubeWidget extends StatelessWidget {
  final Tube tube;
  final bool isSelected;
  final VoidCallback? onTap;
  final double tiltAngle; // In radians
  final Color? pouringLiquidColor;

  const TubeWidget({
    super.key,
    required this.tube,
    this.isSelected = false,
    this.onTap,
    this.tiltAngle = 0.0,
    this.pouringLiquidColor,
  });

  @override
  Widget build(BuildContext context) {
    const double tubeWidth = 45.0;
    const double tubeHeight = 150.0;
    const double borderRadius = 22.0;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        transform: Matrix4.identity()
          ..translate(0.0, isSelected ? -30.0 : 0.0)
          ..rotateZ(tiltAngle),
        transformAlignment: Alignment.topCenter,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            // 1. Pouring Stream (Visible when tilting)
            if (tiltAngle.abs() > 0.1 && pouringLiquidColor != null)
              Positioned(
                top: -5,
                left: tiltAngle > 0 ? tubeWidth - 15 : 5,
                child: Container(
                  width: 10,
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        pouringLiquidColor!,
                        pouringLiquidColor!.withOpacity(0.0),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),

            // 2. The Glass Tube Body
            Container(
              width: tubeWidth,
              height: tubeHeight,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(borderRadius),
                  top: Radius.circular(12),
                ),
                border: Border.all(
                  color: Colors.white.withOpacity(0.15),
                  width: 1.5,
                ),
                boxShadow: [
                  // Outer shadow
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(5, 5),
                  ),
                  // Inner glow
                  BoxShadow(
                    color: Colors.white.withOpacity(0.05),
                    blurRadius: 5,
                    spreadRadius: -2,
                    offset: const Offset(-2, -2),
                  ),
                ],
              ),
            ),

            // 3. The Liquids
            Padding(
              padding: const EdgeInsets.all(4),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(borderRadius - 4),
                  top: Radius.circular(8),
                ),
                child: SizedBox(
                  width: tubeWidth - 8,
                  height: tubeHeight - 8,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: _buildLiquids(),
                  ),
                ),
              ),
            ),

            // 4. Glass Reflection Highlight
            Positioned(
              left: 10,
              top: 20,
              bottom: 20,
              child: Container(
                width: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.2),
                      Colors.white.withOpacity(0.05),
                      Colors.white.withOpacity(0.2),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildLiquids() {
    // tube.liquids[0] is the bottom-most color.
    // In a Column with MainAxisAlignment.end, the first item in the list is at the top.
    return List.generate(tube.liquids.length, (i) {
      // i=0 is the top-most liquid in the Column
      final actualIndex = tube.liquids.length - 1 - i;
      return LiquidWidget(
        liquidColor: tube.liquids[actualIndex],
        fillLevel: 1.0,
        isTop: actualIndex == tube.liquids.length - 1,
      );
    });
  }
}
