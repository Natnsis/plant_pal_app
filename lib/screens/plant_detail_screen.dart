import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';
import 'scan_screen.dart';
import 'sheets.dart';

/// S14 Plant detail with Care, Growth, Journal and Info sections.
class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({
    super.key,
    required this.plantId,
    this.initialTab = 0,
  });
  final String plantId;
  final int initialTab;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  static const _tabs = ['Care', 'Growth', 'Journal', 'Info'];
  late int _tab = widget.initialTab;
  bool _menu = false;
  late final Plant _p = plantById(widget.plantId);

  void _diagnose() => Navigator.of(context)
      .pushNamed(R.scan, arguments: const ScanArgs(mode: ScanMode.diagnose));

  Future<void> _menuPick(Future<void> Function() action) async {
    setState(() => _menu = false);
    await action();
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    final heroH = 318 + topGap(context, 0);
    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    SizedBox(
                      height: heroH + 26,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 0,
                            height: heroH,
                            child: const DecoratedBox(
                              decoration: BoxDecoration(
                                color: PP.mint,
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(PP.radiusLg),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 0,
                            right: 0,
                            top: heroH - 16 - 276,
                            height: 276,
                            child: Semantics(
                              label: p.name,
                              image: true,
                              child: PlantImg(p.image, height: 276),
                            ),
                          ),
                          Positioned(
                            top: topGap(context, 28),
                            left: 16,
                            right: 16,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const BackBtn(),
                                PPIconBtn(
                                  PPIcons.ellipsisVertical,
                                  label: 'More: edit, change photo, delete',
                                  onTap: () => setState(() => _menu = !_menu),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 28,
                            top: heroH - 26,
                            child: PPIconBtn(
                              PPIcons.stethoscope,
                              label: 'Ask the plant doctor',
                              size: 56,
                              iconSize: 25,
                              fg: PP.teal,
                              onTap: _diagnose,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Expanded(child: PPHeading(p.name, size: 26)),
                              Semantics(
                                label:
                                    'Health ${p.health}, ${p.healthy ? 'healthy' : 'needs care'}',
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    PPHeading(
                                      '${p.health}',
                                      size: 30,
                                      color: p.healthy ? PP.teal : PP.danger,
                                    ),
                                    const SizedBox(width: 6),
                                    T(
                                      p.healthy ? 'Healthy' : 'Needs care',
                                      size: 14,
                                      color: p.healthy ? PP.teal : PP.danger,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          T(
                            '${p.room} · ${p.petSafe ? 'Pet-safe' : 'Not pet-safe'}',
                            size: 14,
                            color: PP.mute,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                      child: FTabs(
                        control: .managed(
                          initial: _tab,
                          onChange: (i) => setState(() => _tab = i),
                        ),
                        children: [
                          for (final (i, l) in _tabs.indexed)
                            FTabEntry(label: Text(l), child: _section(i)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              _bottomBar(),
            ],
          ),
          if (_menu) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _menu = false),
              ),
            ),
            Positioned(
              top: topGap(context, 84),
              right: 16,
              width: 200,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: cardDeco(),
                child: Column(
                  children: [
                    _menuItem(
                      PPIcons.pencil,
                      'Edit plant',
                      PP.ink,
                      () => showEditPlant(context, p),
                    ),
                    _menuItem(
                      PPIcons.camera,
                      'Change photo',
                      PP.ink,
                      () => showChangePhoto(context, p),
                    ),
                    _menuItem(
                      PPIcons.trash,
                      'Delete plant',
                      PP.danger2,
                      () async {
                        final gone = await showDeletePlant(context, p);
                        if (gone == true && context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    String label,
    Color color,
    Future<void> Function() action,
  ) => Tap(
    onTap: () => _menuPick(action),
    child: SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: 12),
            T(label, color: color),
          ],
        ),
      ),
    ),
  );

  Widget _section(int tab) {
    final p = _p;
    switch (tab) {
      case 0:
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: StatColumn(PPIcons.droplets, '${p.waterDays}', 'days'),
                ),
                const SizedBox(width: 6),
                Expanded(child: StatColumn(PPIcons.sun, p.light, p.lightNote)),
                const SizedBox(width: 6),
                Expanded(child: StatColumn(PPIcons.thermometer, p.temp, '°C')),
                const SizedBox(width: 6),
                Expanded(
                  child: StatColumn(PPIcons.cloudSun, p.humidity, 'humidity'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _logRow(PPIcons.droplets, 'Watered', '8 Dec'),
            const SizedBox(height: 8),
            _logRow(PPIcons.rotateCw, 'Rotated', '5 Dec'),
          ],
        );
      case 1:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 26),
          child: Center(
            child: Column(
              children: [
                Icon(PPIcons.ruler, size: 34, color: Color(0xFF2B8C7C)),
                SizedBox(height: 12),
                T('No measurements yet'),
              ],
            ),
          ),
        );
      case 2:
        return const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FTextField(
              label: Text('New note'),
              hint: 'What did you notice?',
              minLines: 3,
              maxLines: 4,
            ),
            SizedBox(height: 14),
            T('No notes yet', size: 14, color: PP.mute),
          ],
        );
      default:
        return Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: PP.teal,
                borderRadius: BorderRadius.circular(PP.radius),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned(
                    right: -34,
                    top: -38,
                    width: 150,
                    height: 150,
                    child: CustomPaint(painter: _LeafPainter()),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PPHeading(p.species, size: 18, color: PP.white),
                      const SizedBox(height: 3),
                      T('${p.family} · ${p.origin}', size: 14, color: PP.white),
                      const SizedBox(height: 13),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: PP.lime,
                          borderRadius: BorderRadius.circular(PP.radius),
                        ),
                        child: const T('Easy care', size: 14),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _infoTile(PPIcons.shovel, 'Soil', 'Loose, draining'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _infoTile(PPIcons.flaskConical, 'Feed', 'Monthly'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _infoTile(PPIcons.scissors, 'Prune', 'Yellow leaves'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _infoTile(PPIcons.flower2, 'Repot', 'Every 2 years'),
                ),
              ],
            ),
          ],
        );
    }
  }

  Widget _logRow(IconData icon, String label, String date) => Container(
    padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
    decoration: cardDeco(),
    child: Row(
      children: [
        IconTile(icon, iconSize: 20),
        const SizedBox(width: 12),
        Expanded(child: T(label)),
        T(date, size: 14, color: PP.mute),
      ],
    ),
  );

  Widget _infoTile(IconData icon, String label, String value) => Container(
    padding: const EdgeInsets.fromLTRB(14, 14, 14, 15),
    decoration: cardDeco(),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconTile(icon, size: 38, iconSize: 19),
        const SizedBox(height: 16),
        T(label, size: 13, color: PP.mute),
        T(value, maxLines: 1),
      ],
    ),
  );

  Widget _bottomBar() {
    final (caption, value, action) = switch (_tab) {
      0 => (
        'Next water',
        _p.nextWater,
        FButton(
          size: .sm,
          mainAxisSize: .min,
          onPress: () => showLogCare(context, _p),
          suffix: Icon(PPIcons.droplets),
          child: const Text('Log care'),
        ),
      ),
      1 => (
        'Last height',
        'None',
        FButton(
          size: .sm,
          mainAxisSize: .min,
          onPress: () => showLogGrowth(context),
          suffix: Icon(PPIcons.ruler),
          child: const Text('Log growth'),
        ),
      ),
      2 => (
        'Notes',
        '0',
        FButton(
          variant: .outline,
          size: .sm,
          mainAxisSize: .min,
          onPress: null,
          child: const Text('Synced with cloud'),
        ),
      ),
      _ => (
        'Something wrong?',
        'Ask for help',
        FButton(
          size: .sm,
          mainAxisSize: .min,
          onPress: _diagnose,
          suffix: Icon(PPIcons.stethoscope),
          child: const Text('Plant doctor'),
        ),
      ),
    };
    return PPBottomBar(
      padding: const EdgeInsets.fromLTRB(22, 14, 16, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                T(caption, size: 13, color: PP.mute),
                T(value, size: 17, weight: FontWeight.w500),
              ],
            ),
          ),
          action,
        ],
      ),
    );
  }
}

/// Faint leaf in the corner of the Info card (100×100 design box).
class _LeafPainter extends CustomPainter {
  const _LeafPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    canvas.translate(52, 30);
    canvas.rotate(24 * 3.14159265 / 180);
    canvas.scale(1.5);
    final blade = Path()
      ..moveTo(0, 0)
      ..cubicTo(-5, -9, -24, -9, -25, 9)
      ..cubicTo(-26, 26, -11, 38, 0, 46)
      ..cubicTo(11, 38, 26, 26, 25, 9)
      ..cubicTo(24, -9, 5, -9, 0, 0)
      ..close();
    canvas.drawPath(blade, Paint()..color = const Color(0xFF16806F));
    final vein = Paint()..color = PP.teal;
    for (final s in [1.0, -1.0]) {
      canvas.drawPath(
        Path()
          ..moveTo(8 * s, 10)
          ..quadraticBezierTo(18 * s, 5.5, 30 * s, 3)
          ..lineTo(30 * s, 9)
          ..quadraticBezierTo(17 * s, 11, 8 * s, 10)
          ..close(),
        vein,
      );
      canvas.drawPath(
        Path()
          ..moveTo(8 * s, 18)
          ..quadraticBezierTo(18 * s, 15.5, 30 * s, 15)
          ..lineTo(29 * s, 22)
          ..quadraticBezierTo(17 * s, 21.5, 8 * s, 18)
          ..close(),
        vein,
      );
      canvas.drawPath(
        Path()
          ..moveTo(7 * s, 26)
          ..quadraticBezierTo(18 * s, 26, 26 * s, 28)
          ..lineTo(23 * s, 34)
          ..quadraticBezierTo(17 * s, 31.5, 7 * s, 26)
          ..close(),
        vein,
      );
    }
    canvas.drawLine(
      const Offset(0, 1),
      const Offset(0, 40),
      Paint()
        ..color = PP.teal
        ..strokeWidth = 1.3,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
