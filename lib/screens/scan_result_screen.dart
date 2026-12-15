import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';
import 'sheets.dart';

/// S11: what the scan found, the plant's needs on a gauge, and "Add plant".
class ScanResultScreen extends StatefulWidget {
  const ScanResultScreen({super.key});
  @override
  State<ScanResultScreen> createState() => _ScanResultScreenState();
}

class _ScanResultScreenState extends State<ScanResultScreen> {
  int _need = 1;
  int _room = 0;

  static const _needs = [
    (PPIcons.droplets, 'Water', 'Every 7 days', .42, 'Water: medium need'),
    (PPIcons.sun, 'Light', 'Indirect sun', .72, 'Light: high need'),
    (
      PPIcons.cloudSun,
      'Humidity',
      'Above 50%',
      .58,
      'Humidity: medium to high need',
    ),
    (PPIcons.thermometer, 'Warmth', '18 to 29 °C', .66, 'Warmth: high need'),
  ];

  Future<void> _add() async {
    final allow = await showAllowReminders(context, plantById('monstera'));
    if (!mounted || allow == null) return;
    showPPSnack(
      context,
      allow ? 'Monstera added · reminders on' : 'Monstera added to your garden',
    );
    Navigator.of(context).pushNamedAndRemoveUntil(
      R.plantDetail,
      (r) => r.isFirst,
      arguments: 'monstera',
    );
  }

  @override
  Widget build(BuildContext context) {
    final top = topGap(context, 0);
    final level = _needs[_need].$4;
    return Scaffold(
      backgroundColor: const Color(0xFFD5DCDF),
      body: Stack(
        children: [
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(-.17, -1),
                  end: Alignment(.17, 1),
                  colors: [
                    Color(0xFFD3DBDF),
                    Color(0xFFE9EDF0),
                    Color(0xFFC8D1D5),
                  ],
                  stops: [0, .45, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: -92,
            top: top + 56,
            height: 452,
            child: const PlantImg(PPImg.monstera, height: 452),
          ),
          // Needs chips and gauge.
          Positioned(
            right: 82,
            top: top + 100,
            child: Column(
              children: [
                for (final (i, n) in _needs.indexed) ...[
                  if (i > 0) const SizedBox(height: 6),
                  _NeedChip(
                    icon: n.$1,
                    label: n.$2,
                    value: n.$3,
                    on: _need == i,
                    onTap: () => setState(() => _need = i),
                  ),
                ],
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: top + 100,
            width: 58,
            height: 242,
            child: Semantics(
              label: _needs[_need].$5,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(PP.radius),
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(PP.radius),
                            border: Border.all(color: const Color(0x47FFFFFF)),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0xDB0B7565), Color(0x800B7565)],
                            ),
                          ),
                          child: const CustomPaint(painter: _TicksPainter()),
                        ),
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 6,
                    child: T(
                      'High',
                      size: 12,
                      color: PP.white,
                      align: TextAlign.center,
                    ),
                  ),
                  const Positioned(
                    left: 0,
                    right: 0,
                    top: 220,
                    child: T(
                      'Low',
                      size: 12,
                      color: PP.white,
                      align: TextAlign.center,
                    ),
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.ease,
                    left: 32,
                    top: 30 + (1 - level) * 182 - 31,
                    child: const CustomPaint(
                      size: Size(38, 62),
                      painter: _PointerPainter(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: top + 28,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _FrostPill(
                  onTap: () => Navigator.of(context).maybePop(),
                  padding: const EdgeInsets.fromLTRB(4, 0, 20, 0),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconTile(PPIcons.arrowLeft, size: 40),
                      SizedBox(width: 10),
                      T('Go back'),
                    ],
                  ),
                ),
                _FrostPill(
                  onTap: () => Navigator.of(context).maybePop(),
                  padding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(PPIcons.refreshCw, size: 18, color: PP.ink),
                      SizedBox(width: 8),
                      T('Not this plant?', size: 14),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              decoration: const BoxDecoration(
                color: PP.card,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(PP.radiusLg),
                ),
                border: Border(
                  top: BorderSide(color: PP.line),
                  left: BorderSide(color: PP.line),
                  right: BorderSide(color: PP.line),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                20,
                24,
                20,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PPHeading('Monstera', size: 25),
                            SizedBox(height: 3),
                            T('Monstera deliciosa', size: 14, color: PP.mute),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: PP.lime,
                          borderRadius: BorderRadius.circular(PP.radius),
                        ),
                        child: const T(
                          '94% match',
                          size: 14,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const T(
                    'A tropical climber with big split leaves. Easy to grow, but not safe for pets.',
                    height: 1.35,
                  ),
                  const SizedBox(height: 14),
                  FTextField(
                    control: .managed(
                      initial: TextEditingValue(text: 'Monstera'),
                    ),
                    label: const Text('Nickname'),
                  ),
                  const SizedBox(height: 14),
                  const T('Room (optional)', size: 14, weight: FontWeight.w500),
                  const SizedBox(height: 8),
                  ChipScroller(
                    children: [
                      for (final (i, l) in [
                        'Living room',
                        'Bedroom',
                        'Kitchen',
                        'Bathroom',
                      ].indexed)
                        PPChip(
                          l,
                          on: _room == i,
                          onTap: () => setState(() => _room = i),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            T('Ready for you', size: 13, color: PP.mute),
                            T('Care plan and reminders', size: 13),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Tap(
                        onTap: _add,
                        child: Container(
                          height: 58,
                          padding: const EdgeInsets.fromLTRB(7, 0, 22, 0),
                          decoration: BoxDecoration(
                            color: PP.teal,
                            borderRadius: BorderRadius.circular(PP.radius),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconTile(PPIcons.plus, size: 44, iconSize: 22),
                              SizedBox(width: 11),
                              T('Add plant', color: PP.white),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FrostPill extends StatelessWidget {
  const _FrostPill({required this.child, required this.padding, this.onTap});
  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: Container(
      height: 48,
      padding: padding,
      decoration: BoxDecoration(
        color: const Color(0xF0FFFFFF),
        borderRadius: BorderRadius.circular(PP.radius),
      ),
      child: child,
    ),
  );
}

class _NeedChip extends StatelessWidget {
  const _NeedChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.on,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(PP.radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 156,
          height: 56,
          padding: const EdgeInsets.fromLTRB(7, 0, 10, 0),
          decoration: BoxDecoration(
            color: on ? const Color(0xE6085A4E) : const Color(0x940B6457),
            borderRadius: BorderRadius.circular(PP.radius),
            border: Border.all(color: const Color(0x47FFFFFF)),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: on ? PP.lime : const Color(0x3DFFFFFF),
                  borderRadius: BorderRadius.circular(PP.radius),
                ),
                child: Icon(icon, size: 20, color: on ? PP.ink : PP.white),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    T(label, size: 13, color: PP.white, height: 1.2),
                    T(
                      value,
                      size: 14,
                      color: PP.white,
                      height: 1.2,
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TicksPainter extends CustomPainter {
  const _TicksPainter();

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i <= 16; i++) {
      final major = i % 4 == 0;
      final y = 29 + i * (182 / 16);
      final p = Paint()..color = PP.white.withValues(alpha: major ? 1 : .75);
      final x = major ? 10.0 : 19.0;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, major ? 20 : 11, 2),
          const Radius.circular(1),
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(4, 31)
      ..lineTo(15, 12)
      ..quadraticBezierTo(19, 5, 27, 5)
      ..quadraticBezierTo(35, 5, 35, 14)
      ..lineTo(35, 48)
      ..quadraticBezierTo(35, 57, 27, 57)
      ..quadraticBezierTo(19, 57, 15, 50)
      ..close();
    canvas.drawPath(
      path.shift(const Offset(0, 4)),
      Paint()
        ..color = const Color(0x4D122214)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = PP.lime
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawPath(path, Paint()..color = PP.white);
    for (final y in [21.0, 31.0, 41.0]) {
      canvas.drawCircle(Offset(24, y), 2.8, Paint()..color = PP.ink);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
