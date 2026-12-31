import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Journey line: solid for the part covered, dashed for the rest.
class RouteLine extends StatelessWidget {
  const RouteLine({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final value = progress.clamp(0.0, 1.0);
    return SizedBox(
      height: 26,
      child: LayoutBuilder(builder: (_, box) {
        return Stack(
          alignment: Alignment.centerLeft,
          children: [
            Positioned.fill(child: CustomPaint(painter: _Dashes(Colors.grey))),
            Container(height: 2, width: box.maxWidth * value, color: accent),
            _dot(accent, 13),
            Align(alignment: Alignment.centerRight, child: _dot(accent, 11)),
            Positioned(
              left: (box.maxWidth - 26) * value,
              child: Container(
                width: 26,
                height: 24,
                decoration: BoxDecoration(color: accent, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.train, size: 16, color: AppColors.onAccent),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _dot(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: color, width: 3),
        ),
      );
}

class _Dashes extends CustomPainter {
  _Dashes(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (double x = 0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, size.height / 2), Offset(x + 5, size.height / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.color != color;
}
