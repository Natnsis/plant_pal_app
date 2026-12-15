import 'package:flutter/material.dart';

import '../theme/icons.dart';

import '../theme/tokens.dart';
import 'pp.dart';
import 'shapes.dart';

enum NavTab { home, plants, diary, profile }

/// Floating ink nav. The active tab grows into a labelled pill that is
/// joined to its neighbours with waisted bridges.
class PPBottomNav extends StatelessWidget {
  const PPBottomNav({
    super.key,
    required this.current,
    required this.onTab,
    required this.onScan,
  });

  final NavTab current;
  final ValueChanged<NavTab> onTab;
  final VoidCallback onScan;

  static const _items = <(NavTab?, IconData, String)>[
    (NavTab.home, PPIcons.house, 'Home'),
    (NavTab.plants, PPIcons.sprout, 'Plants'),
    (null, PPIcons.scanLine, 'Scan a plant'),
    (NavTab.diary, PPIcons.bookOpen, 'Diary'),
    (NavTab.profile, PPIcons.userRound, 'Profile'),
  ];

  Widget _icon((NavTab?, IconData, String) item) {
    final (tab, icon, label) = item;
    if (tab == null) {
      return Tap(
        label: label,
        onTap: onScan,
        child: SizedBox(
          height: 60,
          child: Center(
            child: Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: PP.lime,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 23, color: PP.ink),
            ),
          ),
        ),
      );
    }
    return Tap(
      label: label,
      onTap: () => onTab(tab),
      child: SizedBox(
        height: 60,
        child: Center(child: Icon(icon, size: 23, color: PP.navIcon)),
      ),
    );
  }

  Widget _group(
    List<(NavTab?, IconData, String)> items, {
    required bool narrow,
  }) {
    final box = Container(
      height: 60,
      padding: narrow
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: PP.ink,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(children: [for (final i in items) Expanded(child: _icon(i))]),
    );
    return narrow ? SizedBox(width: 58, child: box) : Expanded(child: box);
  }

  @override
  Widget build(BuildContext context) {
    final idx = _items.indexWhere((e) => e.$1 == current);
    final left = _items.sublist(0, idx);
    final right = _items.sublist(idx + 1);
    final active = _items[idx];
    const bridge = SizedBox(
      width: 0,
      height: 60,
      child: OverflowBox(
        maxWidth: 36,
        child: CustomPaint(size: Size(36, 60), painter: NavBridgePainter()),
      ),
    );
    // When one side holds a single icon it is a fixed 58px pill.
    final narrowLeft = left.length == 1 && right.isNotEmpty;
    final narrowRight = right.length == 1 && left.isNotEmpty;

    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x402A3244),
            blurRadius: 18,
            offset: Offset(0, 10),
            spreadRadius: -8,
          ),
        ],
      ),
      child: Row(
        children: [
          if (left.isNotEmpty) ...[_group(left, narrow: narrowLeft), bridge],
          Semantics(
            selected: true,
            label: active.$3,
            child: Container(
              height: 60,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: PP.ink,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Container(
                height: 50,
                padding: const EdgeInsets.fromLTRB(3, 3, 14, 3),
                decoration: BoxDecoration(
                  color: PP.navPill,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: PP.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(active.$2, size: 22, color: PP.ink),
                    ),
                    const SizedBox(width: 7),
                    T(active.$3, size: 14, color: PP.white, height: 1),
                  ],
                ),
              ),
            ),
          ),
          if (right.isNotEmpty) ...[bridge, _group(right, narrow: narrowRight)],
        ],
      ),
    );
  }
}

/// Bone fade behind the floating nav so content dissolves under it.
class NavFade extends StatelessWidget {
  const NavFade({super.key});

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: SizedBox(
      height: 104,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00E9E7DC), Color(0xF0E9E7DC)],
            stops: [0, .62],
          ),
        ),
      ),
    ),
  );
}
