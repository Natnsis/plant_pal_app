import 'dart:async';

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';
import '../widgets/shapes.dart';

/// Soft radial glow used behind the dark green screens.
class _Glow extends StatelessWidget {
  const _Glow({this.color = const Color(0x33A9D397)});
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
    ),
  );
}

class _LogoTile extends StatelessWidget {
  const _LogoTile({
    required this.size,
    required this.logo,
    this.radius = PP.radius,
  });
  final double size;
  final double logo;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: cardDeco(radius: radius),
    alignment: Alignment.center,
    child: Image.asset(PPImg.logo, height: logo),
  );
}

// ---------------------------------------------------------------- S01 Splash

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.next = R.welcome});
  final String next;
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer(const Duration(milliseconds: 300), () {
      // A deep-linked start route (e.g. /catalog) sits on top of the splash;
      // only move on when the splash is the visible screen.
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? true)) {
        Navigator.of(context).pushReplacementNamed(widget.next);
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: PP.forest,
      body: Stack(
        children: [
          Positioned(
            left: -80,
            top: size.height / 2 - 290,
            width: size.width + 160,
            height: 520,
            child: const _Glow(),
          ),
          const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _LogoTile(size: 112, logo: 80, radius: PP.radiusLg),
                SizedBox(height: 20),
                PPHeading('PlantPal', size: 29, color: PP.white),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 56 + MediaQuery.paddingOf(context).bottom,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PPSpinner(
                  size: 20,
                  stroke: 2.5,
                  track: Color(0xFF1B4F47),
                  color: PP.lime,
                ),
                SizedBox(width: 10),
                T('Getting your garden ready…', color: PP.fog, height: 1.3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S02 Welcome

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: PP.forest,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                const Positioned(
                  left: -60,
                  top: 0,
                  width: 540,
                  height: 540,
                  child: _Glow(color: Color(0x4DA9D397)),
                ),
                const Positioned(
                  right: -30,
                  bottom: -60,
                  height: 500,
                  child: PlantImg(PPImg.monstera, height: 500, shadow: false),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 130,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x0008332D), PP.forest],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: topGap(context, 32),
                  left: 20,
                  child: const Row(
                    children: [
                      _LogoTile(size: 48, logo: 36),
                      SizedBox(width: 10),
                      PPHeading(
                        'PlantPal',
                        size: 19,
                        color: PP.white,
                        height: 1.2,
                      ),
                    ],
                  ),
                ),
                const Positioned(
                  left: 20,
                  bottom: 14,
                  child: GlassPanel(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(PPIcons.scanLine, size: 18, color: PP.lime),
                        SizedBox(width: 8),
                        T(
                          'Powered by plant AI',
                          size: 14,
                          color: PP.white,
                          height: 1.2,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 18 + pad.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const PPHeading(
                  'Know every leaf you own.',
                  size: 34,
                  color: PP.white,
                  height: 1.04,
                ),
                const SizedBox(height: 12),
                const T(
                  'Photograph a plant to get its name, a care plan and reminders.',
                  size: 16,
                  color: PP.fog,
                  height: 1.35,
                ),
                const SizedBox(height: 22),
                FButton(
                  variant: .secondary,
                  onPress: () => Navigator.of(context).pushNamed(R.onboarding),
                  child: const Text('Get started'),
                ),
                const SizedBox(height: 4),
                FButton(
                  variant: .ghost,
                  size: .sm,
                  onPress: () => Navigator.of(context).pushNamed(R.login),
                  child: Text(
                    'Log in',
                    style: const TextStyle(color: PP.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Onboarding 1–4

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});
  final int initialPage;
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final _pc = PageController(initialPage: widget.initialPage);
  late int _page = widget.initialPage;

  static const _titles = [
    'Name any plant from one photo',
    'Know what needs care today',
    'Catch trouble before it spreads',
    'See how far every plant has come',
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == 3) {
      Navigator.of(context).pushNamed(R.signUpStart);
    } else {
      _pc.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: PP.forest,
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                PageView(
                  controller: _pc,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: const [_Art1(), _Art2(), _Art3(), _Art4()],
                ),
                Positioned(
                  top: topGap(context, 28),
                  right: 12,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: _page == 3 ? 0 : 1,
                    child: IgnorePointer(
                      ignoring: _page == 3,
                      child: Tap(
                        onTap: () =>
                            Navigator.of(context).pushNamed(R.signUpStart),
                        child: const SizedBox(
                          height: 48,
                          child: Row(
                            children: [
                              SizedBox(width: 14),
                              T('Skip', color: PP.white),
                              SizedBox(width: 4),
                              Icon(
                                PPIcons.chevronRight,
                                size: 20,
                                color: PP.white,
                              ),
                              SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 28 + pad.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: SizedBox(
                    key: ValueKey(_page),
                    width: double.infinity,
                    height: 70,
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: PPHeading(
                        _titles[_page],
                        size: 29,
                        color: PP.white,
                        height: 1.12,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                StepDots(index: _page),
                const SizedBox(height: 30),
                FButton(
                  variant: .secondary,
                  onPress: _next,
                  child: Text(_page == 3 ? 'Create my account' : 'Continue'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Lays an illustration out on the 360×560 design canvas, centred.
class _Canvas extends StatelessWidget {
  const _Canvas({required this.children, this.top = 24});
  final List<Widget> children;
  final double top;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final scale = ((c.maxHeight - top) / 560).clamp(.6, 1.0);
      return ClipRect(
        child: OverflowBox(
          alignment: Alignment.topCenter,
          // The art is drawn on a fixed 360-wide canvas; wider phones centre it.
          minWidth: 360,
          maxWidth: 360,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Padding(
            padding: EdgeInsets.only(top: top * scale),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 360,
                height: 560,
                child: Stack(clipBehavior: Clip.none, children: children),
              ),
            ),
          ),
        ),
      );
    },
  );
}

Widget _tiltCard(
  String img,
  Color bg,
  double w,
  double h,
  double deg, {
  double alignY = 0,
  double opacity = 1,
}) => Opacity(
  opacity: opacity,
  child: Transform.rotate(
    angle: deg * 3.14159 / 180,
    child: Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(PP.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        img,
        fit: BoxFit.cover,
        alignment: Alignment(0, alignY),
      ),
    ),
  ),
);

class _Art1 extends StatelessWidget {
  const _Art1();
  @override
  Widget build(BuildContext context) => _Canvas(
    children: [
      const Positioned(
        left: -50,
        top: 50,
        width: 460,
        height: 460,
        child: _Glow(),
      ),
      Positioned(
        right: 8,
        top: 84,
        child: _tiltCard(
          PPImg.snake,
          PP.sand,
          150,
          190,
          9,
          alignY: .1,
          opacity: .42,
        ),
      ),
      Positioned(
        left: 6,
        top: 306,
        child: _tiltCard(
          PPImg.pothos,
          PP.mint,
          150,
          190,
          -10,
          alignY: -.72,
          opacity: .42,
        ),
      ),
      Positioned(
        left: 68,
        top: 118,
        width: 224,
        height: 300,
        child: Container(
          decoration: BoxDecoration(
            color: PP.mint,
            borderRadius: BorderRadius.circular(PP.radiusLg),
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 20,
                height: 262,
                child: Image.asset(PPImg.monstera),
              ),
              Positioned(
                left: 24,
                top: 22,
                width: 176,
                height: 220,
                child: CustomPaint(
                  painter: FrameCornersPainter(
                    color: PP.ink,
                    stroke: 5,
                    arm: 27,
                    radius: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      const Positioned(
        left: 36,
        right: 36,
        top: 360,
        child: GlassPanel(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PPHeading(
                          'Monstera',
                          size: 19,
                          color: PP.white,
                          height: 1.15,
                        ),
                        SizedBox(height: 2),
                        T('Monstera deliciosa', size: 14, color: PP.fog),
                      ],
                    ),
                  ),
                  _Pill('94%'),
                ],
              ),
              SizedBox(height: 14),
              FDivider(style: .delta(color: PP.glassLine)),
              SizedBox(height: 13),
              Row(
                children: [
                  Icon(PPIcons.droplets, size: 18, color: PP.lime),
                  SizedBox(width: 7),
                  T('Every 7 days', size: 14, color: PP.white),
                  SizedBox(width: 18),
                  Icon(PPIcons.sun, size: 18, color: PP.lime),
                  SizedBox(width: 7),
                  T('Bright light', size: 14, color: PP.white),
                ],
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.size = 15});
  final String text;
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
    decoration: BoxDecoration(
      color: PP.lime,
      borderRadius: BorderRadius.circular(4),
    ),
    child: T(text, size: size, weight: FontWeight.w500, height: 1),
  );
}

class _Art2 extends StatelessWidget {
  const _Art2();

  Widget _row(String img, double alignY, String title, String sub, bool done) =>
      Row(
        children: [
          PlantThumb(img, size: 48, alignY: alignY),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                T(title, size: 16, color: PP.white, height: 1.2, maxLines: 1),
                const SizedBox(height: 3),
                T(sub, size: 14, color: PP.fog, height: 1.2),
              ],
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: done ? PP.lime : null,
              borderRadius: BorderRadius.circular(PP.radius),
              border: done ? null : Border.all(color: PP.fog, width: 2.5),
            ),
            child: done
                ? const Icon(PPIcons.checkBold, size: 20, color: PP.ink)
                : null,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => _Canvas(
    children: [
      const Positioned(
        left: -50,
        top: 0,
        width: 460,
        height: 460,
        child: _Glow(),
      ),
      Positioned(
        left: 26,
        top: 104,
        child: _tiltCard(PPImg.bird, PP.mint, 104, 124, -11, alignY: -.88),
      ),
      Positioned(
        right: 26,
        top: 104,
        child: _tiltCard(
          PPImg.monsteraTall,
          PP.sand,
          104,
          124,
          11,
          alignY: -.88,
        ),
      ),
      Positioned(
        left: 120,
        top: 80,
        child: _tiltCard(PPImg.monstera, PP.mint, 120, 144, 0, alignY: -.5),
      ),
      Positioned(
        left: 20,
        right: 20,
        top: 196,
        child: GlassPanel(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              const Row(
                children: [
                  Expanded(child: T('Today', size: 17, color: PP.white)),
                  T('1 of 3 done', size: 14, color: PP.fog),
                ],
              ),
              const SizedBox(height: 14),
              _row(
                PPImg.monstera,
                -.5,
                'Water Monstera',
                'Living room · 8:00',
                true,
              ),
              const SizedBox(height: 14),
              _row(
                PPImg.bird,
                -.88,
                'Mist Bird of paradise',
                'Living room · 9:00',
                false,
              ),
              const SizedBox(height: 14),
              _row(
                PPImg.pothos,
                -.72,
                'Rotate Pothos',
                'Kitchen · 10:00',
                false,
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: 450,
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            decoration: BoxDecoration(
              color: PP.lime,
              borderRadius: BorderRadius.circular(PP.radius),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(PPIcons.flame, size: 20, color: PP.ink),
                SizedBox(width: 8),
                T('12-day care streak'),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _Art3 extends StatelessWidget {
  const _Art3();
  @override
  Widget build(BuildContext context) => _Canvas(
    children: [
      const Positioned(
        left: -50,
        top: 10,
        width: 460,
        height: 460,
        child: _Glow(color: Color(0x29F0D9A8)),
      ),
      const Positioned(
        left: 179,
        top: 260,
        width: 2,
        height: 40,
        child: ColoredBox(color: PP.lime),
      ),
      const Positioned(
        left: 179,
        top: 366,
        width: 2,
        height: 54,
        child: ColoredBox(color: PP.lime),
      ),
      Positioned(
        left: 60,
        top: 86,
        width: 240,
        height: 184,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PP.radiusLg),
          child: Image.asset(
            PPImg.sickPhoto,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.28),
          ),
        ),
      ),
      const Positioned(
        left: 32,
        right: 32,
        top: 290,
        child: GlassPanel(
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              IconTile(
                PPIcons.stethoscope,
                size: 46,
                iconSize: 24,
                bg: PP.sand,
              ),
              SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PPHeading(
                      'Overwatering',
                      size: 18,
                      color: PP.white,
                      height: 1.15,
                    ),
                    SizedBox(height: 3),
                    T('Severity: medium', size: 14, color: PP.sand),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 20,
        right: 20,
        top: 416,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            color: PP.lime,
            borderRadius: BorderRadius.circular(PP.radius),
          ),
          child: const Row(
            children: [
              Icon(PPIcons.checkBold, size: 24, color: PP.ink),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    T('What to do first', size: 14),
                    SizedBox(height: 2),
                    T('Let the soil dry before watering', size: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _Art4 extends StatelessWidget {
  const _Art4();

  @override
  Widget build(BuildContext context) => _Canvas(
    top: 10,
    children: [
      const Positioned(
        left: -50,
        top: 40,
        width: 460,
        height: 460,
        child: _Glow(),
      ),
      Positioned(
        left: 44,
        right: 44,
        top: 96,
        height: 80,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A3F37),
            borderRadius: BorderRadius.circular(PP.radius),
            border: Border.all(color: const Color(0x14FFFFFF)),
          ),
        ),
      ),
      const Positioned(
        left: 24,
        right: 24,
        top: 114,
        child: GlassPanel(
          padding: EdgeInsets.fromLTRB(12, 18, 12, 12),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(6, 0, 6, 14),
                child: Row(
                  children: [
                    PlantThumb(PPImg.monstera, size: 52, alignY: -.5),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          T('Monstera', size: 18, color: PP.white),
                          SizedBox(height: 3),
                          T('Height since June', size: 14, color: PP.fog),
                        ],
                      ),
                    ),
                    _Pill('+23 cm', size: 14),
                  ],
                ),
              ),
              AspectRatio(
                aspectRatio: 290 / 170,
                child: CustomPaint(painter: _GrowthBars()),
              ),
            ],
          ),
        ),
      ),
      Positioned(
        left: 12,
        top: 404,
        child: Transform.rotate(
          angle: -4 * 3.14159 / 180,
          child: _statCard(
            PP.mint,
            PPIcons.heartPulse,
            'Health score',
            '86',
            26,
          ),
        ),
      ),
      Positioned(
        right: 12,
        top: 424,
        child: Transform.rotate(
          angle: 4 * 3.14159 / 180,
          child: _statCard(
            PP.lime,
            PPIcons.flame,
            'Care streak',
            '12 days',
            22,
          ),
        ),
      ),
    ],
  );

  Widget _statCard(
    Color bg,
    IconData icon,
    String label,
    String value,
    double size,
  ) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: PP.ink),
            const SizedBox(width: 6),
            T(label, size: 14, height: 1.2),
          ],
        ),
        PPHeading(value, size: size, height: 1.15),
      ],
    ),
  );
}

/// Seven monthly bars, the last highlighted (290×170 design units).
class _GrowthBars extends CustomPainter {
  const _GrowthBars();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 290;
    canvas.scale(s);
    const tops = <double>[70, 65, 58, 50, 43, 36, 31];
    const months = ['Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    for (var i = 0; i < 7; i++) {
      final x = 6 + i * 41.0;
      final last = i == 6;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x, tops[i], x + 30, 140),
          const Radius.circular(9),
        ),
        Paint()..color = last ? PP.lime : const Color(0x24FFFFFF),
      );
      _text(canvas, months[i], x + 15, 150, 12, PP.fog, FontWeight.w400);
    }
    _text(canvas, '41', 21, 47, 13, PP.fog, FontWeight.w600);
    _text(canvas, '64', 267, 8, 13, PP.white, FontWeight.w700);
  }

  void _text(
    Canvas c,
    String t,
    double cx,
    double top,
    double size,
    Color color,
    FontWeight w,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: t,
        style: PPType.body(size, color: color, weight: w, height: 1),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, Offset(cx - tp.width / 2, top));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
