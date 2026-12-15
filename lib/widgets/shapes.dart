import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// One folder-tab layer from the design: a card whose top edge dips in the
/// middle. Drawn in a 328×170 box and stretched to the given width.
Path _tabPath(Size size, int layer, double frontTop) {
  // layer 0 = front (widest, lowest); higher layers sit behind and above.
  final inset = 13.0 * layer;
  final top = frontTop - 15.0 * layer;
  final sx = size.width / 328;
  final x0 = inset * sx, x1 = size.width - inset * sx;
  double X(double v) => v * sx;
  final h = size.height;
  return Path()
    ..moveTo(x0, h)
    ..lineTo(x0, top + 8)
    ..quadraticBezierTo(x0, top, x0 + 8, top)
    ..lineTo(X(72), top)
    ..cubicTo(X(98), top, X(96), top + 15, X(122), top + 15)
    ..lineTo(X(206), top + 15)
    ..cubicTo(X(232), top + 15, X(230), top, X(256), top)
    ..lineTo(x1 - 8, top)
    ..quadraticBezierTo(x1, top, x1, top + 8)
    ..lineTo(x1, h)
    ..close();
}

class TabStackPainter extends CustomPainter {
  TabStackPainter({required this.layers, this.frontTop = 30});

  /// Colours back to front; the last one is the front tab.
  final List<Color> layers;
  final double frontTop;

  @override
  void paint(Canvas canvas, Size size) {
    final n = layers.length;
    for (var i = 0; i < n; i++) {
      final layer = n - 1 - i;
      canvas.drawPath(
        _tabPath(size, layer, frontTop),
        Paint()..color = layers[i],
      );
    }
  }

  @override
  bool shouldRepaint(TabStackPainter old) =>
      old.layers != layers || old.frontTop != frontTop;
}

/// Stacked tabs (170 tall, front tab top at [frontTop]) with the mint "stage" panel starting [stageTop]
/// from the top. [child] is laid over the whole area.
class TabStage extends StatelessWidget {
  const TabStage({
    super.key,
    required this.height,
    required this.child,
    this.layers = const [PP.teal],
    this.stageTop = 94,
    this.frontTop = 30,
    this.stageColor = PP.mint,
  });

  final double height;
  final Widget child;
  final List<Color> layers;
  final double stageTop;
  final double frontTop;
  final Color stageColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 170,
            child: CustomPaint(
              painter: TabStackPainter(layers: layers, frontTop: frontTop),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: stageTop,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: stageColor,
                borderRadius: BorderRadius.circular(PP.radiusLg),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// The waisted bridge that joins two nav pills (36×60).
class NavBridgePainter extends CustomPainter {
  const NavBridgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(0, 2.5)
      ..cubicTo(7, 5.6, 11, 18, 18, 18)
      ..cubicTo(25, 18, 29, 5.6, 36, 2.5)
      ..lineTo(36, 57.5)
      ..cubicTo(29, 54.4, 25, 42, 18, 42)
      ..cubicTo(11, 42, 7, 54.4, 0, 57.5)
      ..close();
    canvas.drawPath(p, Paint()..color = PP.ink);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Rounded-corner viewfinder brackets.
class FrameCornersPainter extends CustomPainter {
  FrameCornersPainter({
    this.color = PP.ink,
    this.stroke = 5,
    this.arm = 27,
    this.radius = 14,
  });
  final Color color;
  final double stroke;
  final double arm;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final s = stroke / 2;
    final w = size.width - s, h = size.height - s;
    final r = radius;
    canvas.drawPath(
      Path()
        ..moveTo(s, s + arm)
        ..lineTo(s, s + r)
        ..arcToPoint(Offset(s + r, s), radius: Radius.circular(r))
        ..lineTo(s + arm, s),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w - arm, s)
        ..lineTo(w - r, s)
        ..arcToPoint(Offset(w, s + r), radius: Radius.circular(r))
        ..lineTo(w, s + arm),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h - arm)
        ..lineTo(w, h - r)
        ..arcToPoint(Offset(w - r, h), radius: Radius.circular(r))
        ..lineTo(w - arm, h),
      p,
    );
    canvas.drawPath(
      Path()
        ..moveTo(s + arm, h)
        ..lineTo(s + r, h)
        ..arcToPoint(Offset(s, h - r), radius: Radius.circular(r))
        ..lineTo(s, h - arm),
      p,
    );
  }

  @override
  bool shouldRepaint(FrameCornersPainter old) => old.color != color;
}
