import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The Simpul mark (a broker hub linked to three clients) on a rounded
/// app-blue tile, drawn to match assets/icon/icon.svg.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 28});

  final double size;

  static const tile = Color(0xFF3557D6);
  static const client = Color(0xFFB5D4F4);

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(size), painter: _HubPainter());
}

class _HubPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Icon geometry is in a 824-unit tile (the SVG without its margin).
    final s = size.width / 824;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(186 * s)),
      Paint()..color = AppLogo.tile,
    );
    final centre = Offset(size.width / 2, 428 * s);
    const r = 226.0;
    final clients = [
      for (final a in [-90.0, 30.0, 150.0])
        centre + Offset(math.cos(a * math.pi / 180) * r * s, math.sin(a * math.pi / 180) * r * s),
    ];
    final spoke = Paint()
      ..color = Colors.white
      ..strokeWidth = 34 * s
      ..strokeCap = StrokeCap.round;
    for (final c in clients) {
      canvas.drawLine(centre, c, spoke);
    }
    final dot = Paint()..color = AppLogo.client;
    for (final c in clients) {
      canvas.drawCircle(c, 66 * s, dot);
    }
    canvas.drawCircle(centre, 108 * s, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_HubPainter oldDelegate) => false;
}
