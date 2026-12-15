import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';

enum ScanMode { identify, diagnose }

/// Starting state of the scanner. The problem states are shown as-is so
/// they can be reviewed; [ready] runs the normal shoot → read → found flow.
enum ScanState {
  ready,
  found,
  notPlant,
  lowConfidence,
  blurry,
  unreadable,
  limit,
  denied,
  offline,
}

class ScanArgs {
  const ScanArgs({this.mode = ScanMode.identify, this.state = ScanState.ready});
  final ScanMode mode;
  final ScanState state;
}

const _frost = Color(0xF0FFFFFF); // rgba(255,255,255,.94)

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, this.args = const ScanArgs()});
  final ScanArgs args;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

enum _Step { ready, busy, found }

class _ScanScreenState extends State<ScanScreen> {
  late ScanMode _mode = widget.args.mode;
  late ScanState _problem = widget.args.state;
  late _Step _step = widget.args.state == ScanState.found
      ? _Step.found
      : _Step.ready;
  bool _flash = true;
  Timer? _t;

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  bool get _blocked =>
      _problem == ScanState.limit || _problem == ScanState.denied;

  void _shoot() {
    if (_mode == ScanMode.diagnose) {
      Navigator.of(context).pushNamed(R.plantDoctor);
      return;
    }
    _t?.cancel();
    setState(() {
      _problem = ScanState.ready;
      _step = _Step.busy;
    });
    _t = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _step = _Step.found);
    });
  }

  String? get _alert => switch (_problem) {
    ScanState.notPlant => 'I don’t see a plant here.',
    ScanState.lowConfidence => 'Only 41% sure. Get closer.',
    ScanState.blurry => 'Too blurry. Hold still.',
    ScanState.unreadable => 'Couldn’t read that. Try more light.',
    ScanState.limit => 'No scans left. Back tomorrow.',
    ScanState.denied => 'Camera access is off.',
    ScanState.offline => 'You’re offline.',
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: const Color(0xFFD5DCDF),
      body: Stack(
        children: [
          Positioned.fill(
            child: _Viewfinder(mode: _mode, problem: _problem),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: topGap(context, 28),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Tap(
                  onTap: () => Navigator.of(context).maybePop(),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.fromLTRB(4, 0, 20, 0),
                    decoration: BoxDecoration(
                      color: _frost,
                      borderRadius: BorderRadius.circular(PP.radius),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTile(PPIcons.arrowLeft, size: 40),
                        SizedBox(width: 10),
                        T('Go back'),
                      ],
                    ),
                  ),
                ),
                PPIconBtn(
                  _flash ? PPIcons.zap : PPIcons.zapOff,
                  label: 'Flash',
                  iconSize: 21,
                  bordered: false,
                  bg: _flash ? PP.lime : _frost,
                  onTap: () => setState(() => _flash = !_flash),
                ),
              ],
            ),
          ),
          Positioned(
            left: 14,
            right: 14,
            bottom: 18 + bottom,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(
                key: ValueKey('$_mode$_step$_problem'),
                child: _controls(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls() {
    if (_mode == ScanMode.identify && _step == _Step.busy) {
      return _Frosted(
        padding: const EdgeInsets.all(8),
        child: const Row(
          children: [
            PPSpinner(size: 64, stroke: 5),
            SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T('Reading your plant…', size: 17),
                  T('This takes a few seconds', size: 14, color: PP.mute),
                ],
              ),
            ),
          ],
        ),
      );
    }
    if (_mode == ScanMode.identify && _step == _Step.found) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tap(
            onTap: () => setState(() => _step = _Step.ready),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: _frost,
                borderRadius: BorderRadius.circular(PP.radius),
              ),
              alignment: Alignment.center,
              child: const T('Not this plant? Scan again', size: 14),
            ),
          ),
          const SizedBox(height: 10),
          Tap(
            label: 'Monstera, 94% match. See the result',
            onTap: () => Navigator.of(context).pushNamed(R.scanResult),
            child: _Frosted(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  const PlantThumb(
                    PPImg.monstera,
                    size: 68,
                    radius: PP.radiusLg,
                  ),
                  const SizedBox(width: 13),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        T('Monstera', size: 17),
                        T(
                          'Indoor plant · 94% match',
                          size: 13,
                          color: PP.mute,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: PP.lime,
                      borderRadius: BorderRadius.circular(PP.radiusLg),
                    ),
                    child: const Icon(
                      PPIcons.arrowRight,
                      size: 26,
                      color: PP.ink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    final alert = _alert;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_problem == ScanState.offline) ...[
          const Center(child: _Hint('Your photo is saved')),
          const SizedBox(height: 10),
        ],
        if (alert != null) ...[
          _Frosted(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const IconTile(
                      PPIcons.triangleAlert,
                      size: 48,
                      iconSize: 22,
                      bg: PP.sand,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 3, 8, 3),
                        child: T(alert),
                      ),
                    ),
                  ],
                ),
                if (_problem == ScanState.denied) ...[
                  const SizedBox(height: 10),
                  FButton(
                    variant: .secondary,
                    size: .sm,
                    onPress: () {},
                    child: const Text('Open settings'),
                  ),
                ],
                if (_problem == ScanState.offline) ...[
                  const SizedBox(height: 10),
                  FButton(
                    variant: .secondary,
                    size: .sm,
                    onPress: _shoot,
                    child: const Text('Try again with this photo'),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ] else ...[
          Center(
            child: _Hint(
              _mode == ScanMode.identify
                  ? 'Frame the whole plant'
                  : 'Photograph the affected leaves',
            ),
          ),
          const SizedBox(height: 10),
        ],
        if (_mode == ScanMode.diagnose) ...[
          Tap(
            onTap: () {},
            child: _Frosted(
              padding: const EdgeInsets.fromLTRB(6, 6, 18, 6),
              child: const Row(
                children: [
                  PlantThumb(
                    PPImg.monsteraTall,
                    size: 52,
                    color: PP.sand,
                    alignY: -.88,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        T('Which plant is it?', size: 13, color: PP.mute),
                        T('Little Monstera · Bedroom'),
                      ],
                    ),
                  ),
                  Icon(PPIcons.chevronDown, size: 22, color: PP.ink),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        Center(
          child: _ModeSwitch(
            mode: _mode,
            onChanged: (m) => setState(() {
              _mode = m;
              _problem = ScanState.ready;
              _step = _Step.ready;
            }),
          ),
        ),
        const SizedBox(height: 10),
        _Frosted(
          padding: const EdgeInsets.fromLTRB(12, 8, 22, 8),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: PPIconBtn(
                    PPIcons.images,
                    label: 'Choose from gallery',
                    size: 56,
                    iconSize: 23,
                    bg: PP.bone,
                    bordered: false,
                    onTap: _shoot,
                  ),
                ),
              ),
              _Shutter(enabled: !_blocked, onTap: _shoot),
              Expanded(
                child: T(
                  _mode == ScanMode.diagnose
                      ? '5 checks\nleft today'
                      : (_problem == ScanState.limit
                            ? '0 scans\nleft today'
                            : '3 scans\nleft today'),
                  size: 14,
                  align: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Frosted extends StatelessWidget {
  const _Frosted({required this.child, required this.padding});
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: _frost,
      borderRadius: BorderRadius.circular(PP.radiusLg),
    ),
    child: child,
  );
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xE02A3244),
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    child: T(text, size: 14, color: PP.white),
  );
}

class _ModeSwitch extends StatelessWidget {
  const _ModeSwitch({required this.mode, required this.onChanged});
  final ScanMode mode;
  final ValueChanged<ScanMode> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: _frost,
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (m, l) in [
          (ScanMode.identify, 'Identify'),
          (ScanMode.diagnose, 'Diagnose'),
        ])
          Tap(
            onTap: () => onChanged(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              constraints: const BoxConstraints(minWidth: 112, minHeight: 48),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: m == mode ? PP.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(PP.radius),
              ),
              child: T(l, size: 14, color: m == mode ? PP.white : PP.ink),
            ),
          ),
      ],
    ),
  );
}

class _Shutter extends StatelessWidget {
  const _Shutter({required this.enabled, required this.onTap});
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!enabled) {
      return Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          color: const Color(0xFFDFDDD1),
          shape: BoxShape.circle,
          border: Border.all(color: PP.stone, width: 5),
        ),
      );
    }
    return Tap(
      label: 'Take photo',
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: PP.ink, width: 4),
        ),
        child: const DecoratedBox(
          decoration: BoxDecoration(color: PP.lime, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Stand-in for the live camera: a soft studio backdrop with the subject
/// plant and the animated scan frame.
class _Viewfinder extends StatelessWidget {
  const _Viewfinder({required this.mode, required this.problem});
  final ScanMode mode;
  final ScanState problem;

  @override
  Widget build(BuildContext context) {
    if (problem == ScanState.denied) {
      return const ColoredBox(
        color: Color(0xFF0A5A4E),
        child: Align(
          alignment: Alignment(0, -.3),
          child: Icon(PPIcons.cameraOffLight, size: 92, color: PP.sand),
        ),
      );
    }
    final size = MediaQuery.sizeOf(context);
    final dy = (size.height - 800) / 2;
    if (mode == ScanMode.diagnose) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            PPImg.sickPhoto,
            fit: BoxFit.cover,
            alignment: const Alignment(-.84, -1),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 120,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x73082B26), Color(0x00082B26)],
                ),
              ),
            ),
          ),
          _frame(dy),
        ],
      );
    }

    Widget subject;
    switch (problem) {
      case ScanState.notPlant:
        subject = Positioned(
          left: 0,
          right: 0,
          top: 196 + dy,
          height: 300,
          child: const PlantImg(PPImg.pot, height: 300),
        );
      case ScanState.lowConfidence:
        subject = Positioned(
          left: 66,
          width: size.width,
          top: 250 + dy,
          height: 170,
          child: const PlantImg(PPImg.monsteraTall, height: 170),
        );
      case ScanState.blurry:
        subject = Positioned(
          left: 0,
          right: 0,
          top: 70 + dy,
          height: 640,
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 9, sigmaY: 9),
            child: const PlantImg(PPImg.monstera, height: 640),
          ),
        );
      case ScanState.ready || ScanState.found:
        subject = Positioned(
          left: 0,
          right: 0,
          top: 84 + dy,
          height: 690,
          child: const PlantImg(PPImg.monstera, height: 690),
        );
      default:
        subject = Positioned(
          left: 0,
          right: 0,
          top: 70 + dy,
          height: problem == ScanState.offline ? 560 : 640,
          child: PlantImg(
            PPImg.monstera,
            height: problem == ScanState.offline ? 560 : 640,
          ),
        );
    }

    Widget scene = Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-.17, -1),
              end: Alignment(.17, 1),
              colors: [Color(0xFFD3DBDF), Color(0xFFE9EDF0), Color(0xFFC8D1D5)],
              stops: [0, .45, 1],
            ),
          ),
        ),
        if (problem == ScanState.ready || problem == ScanState.found) ...[
          Positioned(
            left: -150,
            top: 120 + dy,
            height: 520,
            child: Opacity(
              opacity: .5,
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                child: Image.asset(PPImg.monsteraTall),
              ),
            ),
          ),
          Positioned(
            right: -160,
            top: 90 + dy,
            height: 560,
            child: Opacity(
              opacity: .5,
              child: Transform.flip(
                flipX: true,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 3, sigmaY: 3),
                  child: Image.asset(PPImg.monsteraTall),
                ),
              ),
            ),
          ),
        ],
        subject,
      ],
    );
    if (problem == ScanState.unreadable) {
      scene = ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          .3,
          0,
          0,
          0,
          0,
          0,
          .3,
          0,
          0,
          0,
          0,
          0,
          .3,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: scene,
      );
    }
    return Stack(fit: StackFit.expand, children: [scene, _frame(dy)]);
  }

  Widget _frame(double dy) => Positioned(
    left: 0,
    right: 0,
    top: 206 + dy,
    height: 232,
    child: const Center(
      child: SizedBox(width: 300, height: 232, child: ScanFrame()),
    ),
  );
}

/// White viewfinder corners with a slow light band sweeping up and down.
class ScanFrame extends StatefulWidget {
  const ScanFrame({super.key});
  @override
  State<ScanFrame> createState() => _ScanFrameState();
}

class _ScanFrameState extends State<ScanFrame>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      // 0 → .5 → 1 maps to low → high → low, eased both ways.
      final t = _c.value < .5 ? _c.value * 2 : (1 - _c.value) * 2;
      final y = 116 - 69.6 * Curves.easeInOut.transform(t);
      return CustomPaint(painter: _FramePainter(y));
    },
  );
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.bandTop);
  final double bandTop;

  @override
  void paint(Canvas canvas, Size size) {
    final clip = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3, 3, 294, 226),
      const Radius.circular(24),
    );
    canvas.save();
    canvas.clipRRect(clip);
    canvas.drawRect(
      Rect.fromLTWH(0, bandTop, 300, 232),
      Paint()..color = const Color(0x42FFFFFF),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, bandTop - 1.5, 300, 3),
      Paint()..color = PP.white,
    );
    canvas.restore();

    final p = Paint()
      ..color = PP.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final shadow = Paint()
      ..color = const Color(0x66102012)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    final path = Path()
      ..moveTo(26, 2)
      ..lineTo(70, 2)
      ..moveTo(2, 26)
      ..lineTo(2, 70)
      ..moveTo(2, 26)
      ..quadraticBezierTo(2, 2, 26, 2)
      ..moveTo(230, 2)
      ..lineTo(274, 2)
      ..quadraticBezierTo(298, 2, 298, 26)
      ..lineTo(298, 70)
      ..moveTo(298, 162)
      ..lineTo(298, 206)
      ..quadraticBezierTo(298, 230, 274, 230)
      ..lineTo(230, 230)
      ..moveTo(70, 230)
      ..lineTo(26, 230)
      ..quadraticBezierTo(2, 230, 2, 206)
      ..lineTo(2, 162);
    canvas.drawPath(path.shift(const Offset(0, 1)), shadow);
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.bandTop != bandTop;
}
