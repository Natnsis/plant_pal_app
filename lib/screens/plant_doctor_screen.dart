import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/pp.dart';
import '../widgets/shapes.dart';
import 'scan_screen.dart';
import 'sheets.dart';

/// S12: diagnosis for a photographed leaf with a follow-up chat.
/// [noSession] shows the empty state when there is no diagnosis yet.
class PlantDoctorScreen extends StatefulWidget {
  const PlantDoctorScreen({
    super.key,
    this.noSession = false,
    this.detailsOpen = false,
  });
  final bool noSession;
  final bool detailsOpen;

  @override
  State<PlantDoctorScreen> createState() => _PlantDoctorScreenState();
}

class _PlantDoctorScreenState extends State<PlantDoctorScreen> {
  late bool _causes = widget.detailsOpen, _prevention = widget.detailsOpen;
  bool _reminded = false;

  void _scan() => Navigator.of(context)
      .pushNamed(R.scan, arguments: const ScanArgs(mode: ScanMode.diagnose));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          PPHeader('Plant doctor', subtitle: 'AI advice can be wrong'),
          Expanded(child: widget.noSession ? _empty() : _session()),
          if (!widget.noSession) _composer(),
        ],
      ),
    );
  }

  Widget _empty() => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      6,
      16,
      18 + MediaQuery.paddingOf(context).bottom,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(PP.radiusLg),
      child: ColoredBox(
        color: PP.deep,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              PPImg.sickPhoto,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -.2),
            ),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 300,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00082B26), Color(0xE6082B26)],
                    stops: [0, .72],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 38,
              right: 38,
              top: 70,
              height: 300,
              child: CustomPaint(
                painter: FrameCornersPainter(
                  color: PP.white,
                  stroke: 3,
                  arm: 44,
                  radius: 6,
                ),
              ),
            ),
            Positioned(
              left: 20,
              right: 20,
              bottom: 24,
              child: Column(
                children: [
                  const PPHeading(
                    'Show me the leaf',
                    size: 26,
                    color: PP.white,
                    align: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                  FButton(
                    variant: .secondary,
                    mainAxisSize: .min,
                    onPress: _scan,
                    prefix: Icon(PPIcons.scanLine),
                    child: const Text('Scan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _session() => ListView(
    padding: const EdgeInsets.fromLTRB(16, 2, 16, 18),
    children: [
      SizedBox(
        height: 250,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(PP.radiusLg),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                PPImg.sickPhoto,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -.32),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 150,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0x00082B26), Color(0xE0082B26)],
                      stops: [0, .78],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: PPIconBtn(
                  PPIcons.flag,
                  label: 'Report this answer',
                  iconSize: 19,
                  onTap: () => showReport(context),
                ),
              ),
              Positioned(
                left: 20,
                right: 16,
                bottom: 18,
                child: Row(
                  children: [
                    const Expanded(
                      child: PPHeading(
                        'Overwatering',
                        size: 24,
                        color: PP.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Semantics(
                      label: 'Severity: medium',
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: PP.sand,
                          borderRadius: BorderRadius.circular(PP.radius),
                        ),
                        child: const T(
                          'Medium',
                          size: 14,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 8),
      _step(
        PPIcons.dropletOff,
        'Let the soil dry out',
        trailing: Tap(
          label: 'Remind me to check the soil',
          onTap: () {
            setState(() => _reminded = !_reminded);
            if (_reminded) {
              showPPSnack(
                context,
                'We’ll remind you to check the soil',
                action: null,
              );
            }
          },
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _reminded ? PP.teal : PP.ink,
              borderRadius: BorderRadius.circular(PP.radius),
            ),
            child: Icon(
              _reminded ? PPIcons.check : PPIcons.bellRing,
              size: 20,
              color: PP.lime,
            ),
          ),
        ),
      ),
      const SizedBox(height: 8),
      _step(PPIcons.scissors, 'Cut off yellow leaves'),
      const SizedBox(height: 8),
      _step(PPIcons.arrowDownToLine, 'Check the pot drains'),
      const SizedBox(height: 8),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _Details(
              'Causes',
              'Watering too soon, or a pot that holds water.',
              _causes,
              () => setState(() => _causes = !_causes),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _Details(
              'Prevention',
              'Feel the soil first. Water less in cool months.',
              _prevention,
              () => setState(() => _prevention = !_prevention),
            ),
          ),
        ],
      ),
      const SizedBox(height: 14),
      Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          decoration: const BoxDecoration(
            color: PP.teal,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(6),
              topRight: Radius.circular(6),
              bottomRight: Radius.circular(4),
              bottomLeft: Radius.circular(6),
            ),
          ),
          child: const T('Should I repot it now?', color: PP.white),
        ),
      ),
      const SizedBox(height: 8),
      const Align(alignment: Alignment.centerLeft, child: _Typing()),
    ],
  );

  Widget _step(IconData icon, String text, {Widget? trailing}) => Container(
    constraints: const BoxConstraints(minHeight: 60),
    padding: const EdgeInsets.all(8),
    decoration: cardDeco(),
    child: Row(
      children: [
        IconTile(icon),
        const SizedBox(width: 12),
        Expanded(child: T(text)),
        ?trailing,
      ],
    ),
  );

  Widget _composer() => const PPComposer(hint: 'Ask a follow-up…');
}

class _Details extends StatelessWidget {
  const _Details(this.title, this.body, this.open, this.onTap);
  final String title;
  final String body;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: cardDeco(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Tap(
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                Expanded(child: T(title, size: 14)),
                AnimatedRotation(
                  turns: open ? .5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: const Icon(
                    PPIcons.chevronDown,
                    size: 19,
                    color: PP.teal,
                  ),
                ),
              ],
            ),
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: open
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: T(body, size: 14, color: PP.mute, height: 1.35),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    ),
  );
}

/// Three-dot typing indicator in a chat bubble.
class _Typing extends StatefulWidget {
  const _Typing();
  @override
  State<_Typing> createState() => _TypingState();
}

class _TypingState extends State<_Typing> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Plant doctor is typing',
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
      decoration: BoxDecoration(
        color: PP.card,
        border: Border.all(color: PP.line),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(6),
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
          bottomLeft: Radius.circular(4),
        ),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[
              if (i > 0) const SizedBox(width: 5),
              Builder(
                builder: (_) {
                  // Each dot takes a turn being the bright one.
                  final phase = ((_c.value * 3) - i) % 3;
                  final lead = phase < 1;
                  return Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: lead
                          ? PP.teal
                          : (phase < 2 ? const Color(0xFF2B8C7C) : PP.stone2),
                      shape: BoxShape.circle,
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    ),
  );
}
