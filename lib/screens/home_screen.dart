import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/post_card.dart';
import '../widgets/pp.dart';
import '../widgets/shapes.dart';
import 'sheets.dart';

/// S06 Home: today's care tasks and the garden, or the community feed.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    this.state = HomeState.normal,
    this.feed = false,
    this.feedEmpty = false,
    this.onTab,
  });
  final HomeState state;
  final ValueChanged<NavTab>? onTab;
  final bool feed;
  final bool feedEmpty;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final List<bool> _done = List.filled(
    4,
    widget.state == HomeState.caughtUp,
  );
  late bool _feed = widget.feed;

  void _toggle(int i) {
    setState(() => _done[i] = !_done[i]);
    if (!_done[i]) return;
    final t = todayTasks[i];
    showPPSnack(
      context,
      '${t.plant.name} ${t.kind.past}',
      action: 'Undo',
      onAction: () => _toggle(i),
    );
  }

  void _push(String route, [Object? args]) =>
      Navigator.of(context).pushNamed(route, arguments: args);

  @override
  Widget build(BuildContext context) {
    final s = widget.state;
    if (s == HomeState.loading || s == HomeState.slow) {
      return _Skeleton(slow: s == HomeState.slow);
    }
    if (s == HomeState.empty) return _empty();

    final left = [
      for (var i = 0; i < 4; i++)
        if (!_done[i]) i,
    ];
    final n = left.length;
    return Stack(
      children: [
        RefreshIndicator(
          color: PP.teal,
          backgroundColor: PP.card,
          onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              top: topGap(context, 26),
              bottom: 86 + MediaQuery.paddingOf(context).bottom + 16,
            ),
            children: [
              _topBar(),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                child: n > 0
                    ? Text.rich(
                        TextSpan(
                          style: PPType.head(27, height: 1.1),
                          children: [
                            TextSpan(
                              text: (n == 1 ? '1 plant' : '$n plants')
                                  .toUpperCase(),
                              style: const TextStyle(color: PP.teal),
                            ),
                            TextSpan(
                              text: ' ${n == 1 ? 'NEEDS' : 'NEED'}\nYOU TODAY',
                            ),
                          ],
                        ),
                      )
                    : const PPHeading('You’re all\ncaught up today', size: 27),
              ),
              if (s == HomeState.offline)
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: FAlert(
                    icon: Icon(PPIcons.wifiOff),
                    title: Text('Offline. Showing saved data.'),
                  ),
                ),
              _quickRow(offline: s == HomeState.offline),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _feed
                    ? KeyedSubtree(
                        key: const ValueKey('feed'),
                        child: _feedView(),
                      )
                    : KeyedSubtree(
                        key: const ValueKey('garden'),
                        child: _gardenView(left),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _topBar({bool empty = false}) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 0, 10, 0),
    child: Row(
      children: [
        Image.asset(PPImg.logo, height: 30),
        const SizedBox(width: 8),
        const Expanded(
          child: T('Good morning, $userFirst', color: PP.teal, maxLines: 1),
        ),
        if (!empty)
          PPIconBtn(
            PPIcons.search,
            label: 'Search your plants',
            bg: Colors.transparent,
            bordered: false,
            onTap: () => _push(R.search),
          ),
        PPIconBtn(
          PPIcons.bell,
          label: empty ? 'Notifications' : 'Notifications, 3 unread',
          bg: Colors.transparent,
          bordered: false,
          badge: empty ? null : '3',
          onTap: () => _push(R.notifications, empty),
        ),
      ],
    ),
  );

  Widget _chip(
    IconData icon,
    String label,
    VoidCallback onTap,
    String semantic,
  ) => Tap(
    onTap: onTap,
    label: semantic,
    child: Container(
      height: 48,
      padding: const EdgeInsets.fromLTRB(12, 0, 13, 0),
      decoration: cardDeco(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20, color: PP.teal),
          const SizedBox(width: 6),
          T(label),
        ],
      ),
    ),
  );

  Widget _quickRow({required bool offline}) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
    child: Row(
      children: [
        _chip(
          PPIcons.heartPulse,
          '76',
          () => _push(R.gardenHealth),
          'Garden health, 76',
        ),
        const SizedBox(width: 6),
        if (offline)
          Semantics(
            label: 'Weather is unavailable offline',
            child: Container(
              width: 48,
              height: 48,
              decoration: cardDeco(),
              child: const Icon(PPIcons.cloudOff, size: 20, color: PP.mute),
            ),
          )
        else
          _chip(
            PPIcons.cloudSun,
            '19°',
            () => _push(R.weather),
            'Weather, 19 degrees in $userCity',
          ),
        const Spacer(),
        Container(
          height: 48,
          decoration: BoxDecoration(
            color: PP.stone,
            borderRadius: BorderRadius.circular(PP.radius),
          ),
          child: Row(
            children: [
              _seg(
                PPIcons.leaf,
                'Garden',
                !_feed,
                () => setState(() => _feed = false),
              ),
              _seg(
                PPIcons.messagesSquare,
                'Feed',
                _feed,
                () => setState(() => _feed = true),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _seg(IconData icon, String label, bool on, VoidCallback onTap) => Tap(
    label: label == 'Feed' ? 'Community feed' : label,
    onTap: onTap,
    child: SizedBox(
      height: 48,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: on ? 10 : 11),
            decoration: BoxDecoration(
              color: on ? PP.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(PP.radius),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19, color: on ? PP.lime : PP.ink),
                AnimatedSize(
                  duration: const Duration(milliseconds: 160),
                  curve: Curves.easeOutCubic,
                  child: on
                      ? Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: T(label, size: 14, color: PP.white, height: 1),
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  // ------------------------------------------------------------ garden

  Widget _gardenView(List<int> left) {
    final caughtUp = widget.state == HomeState.caughtUp;
    final layers = [
      if (left.length > 2) PP.sand,
      if (left.length > 1) PP.lime,
      PP.teal,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (caughtUp) const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TabStage(
            height: 306,
            layers: layers,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 320),
              switchInCurve: Curves.easeOutCubic,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(
                    begin: const Offset(0, .06),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: left.isEmpty
                  ? _AllDone(key: const ValueKey('done'), caughtUp: caughtUp)
                  : _TaskCard(
                      key: ValueKey(left.first),
                      task: todayTasks[left.first],
                      onDone: () => _toggle(left.first),
                    ),
            ),
          ),
        ),
        if (caughtUp)
          const SizedBox(height: 16)
        else
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 0),
            child: Row(
              children: [
                Expanded(
                  child: T(
                    '${4 - left.length} of 4 done today',
                    size: 14,
                    color: PP.mute,
                    height: 1.3,
                  ),
                ),
                Tap(
                  onTap: () => _push(R.careSchedule),
                  child: const SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        T('All tasks', size: 14, color: PP.teal),
                        SizedBox(width: 2),
                        Icon(PPIcons.chevronRight, size: 18, color: PP.teal),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(6, 6, 0, 4),
                      child: PPHeading(
                        'Your\n5 plants',
                        size: 24,
                        height: 1.08,
                      ),
                    ),
                    for (final id in homeLeft) ...[
                      const SizedBox(height: 12),
                      PlantCard(plantById(id)),
                    ],
                    const SizedBox(height: 12),
                    Tap(
                      onTap: () => widget.onTab?.call(NavTab.plants),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 148),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: PP.teal,
                          borderRadius: BorderRadius.circular(PP.radius),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconTile(
                              PPIcons.arrowUpRight,
                              size: 46,
                              iconSize: 22,
                            ),
                            SizedBox(height: 50),
                            T(
                              'See all',
                              size: 17,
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
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, id) in homeRight.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      PlantCard(plantById(id)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------ feed

  Widget _feedView() {
    if (widget.feedEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SizedBox(
          height: 482,
          child: StagePanel(
            title: 'Be the first',
            image: PPImg.pothos,
            imageHeight: 380,
            imageBottom: 28,
            action: PPTilePill(
              'New post',
              icon: PPIcons.plus,
              onTap: () => showNewPost(context),
            ),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Tap(
            onTap: () => showNewPost(context),
            child: Container(
              height: 56,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: cardDeco(),
              child: const Row(
                children: [
                  Avatar('S', size: 40),
                  SizedBox(width: 11),
                  Expanded(child: T('Share something', color: PP.mute)),
                  IconTile(
                    PPIcons.imagePlus,
                    size: 40,
                    iconSize: 19,
                    bg: PP.bone,
                  ),
                ],
              ),
            ),
          ),
          for (final p in posts) ...[const SizedBox(height: 10), PostCard(p)],
        ],
      ),
    );
  }

  // ------------------------------------------------------------ empty

  Widget _empty() => ListView(
    padding: EdgeInsets.only(
      top: topGap(context, 26),
      bottom: 86 + MediaQuery.paddingOf(context).bottom + 16,
    ),
    children: [
      _topBar(empty: true),
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 6, 20, 16),
        child: PPHeading('Scan your\nfirst plant', size: 34),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: TabStage(
          height: 512,
          layers: const [PP.sand, PP.lime, PP.teal],
          stageTop: 100,
          child: Stack(
            children: [
              const Positioned(
                left: 0,
                right: 0,
                bottom: 96,
                height: 392,
                child: PlantImg(PPImg.monstera, height: 392),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 18,
                child: Center(
                  child: Semantics(
                    label: 'Scan your first plant',
                    child: PPTilePill(
                      'Scan',
                      icon: PPIcons.scanLine,
                      height: 66,
                      tile: 50,
                      fontSize: 18,
                      iconSize: 25,
                      onTap: () => _push(R.scan),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

/// The front task card on the stage.
class _TaskCard extends StatelessWidget {
  const _TaskCard({super.key, required this.task, required this.onDone});
  final CareTask task;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final p = task.plant;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: task.imageLeft,
          width: 320,
          top: task.imageTop,
          bottom: task.imageTop == null ? 62 : null,
          height: task.imageHeight,
          child: IgnorePointer(
            child: PlantImg(p.image, height: task.imageHeight),
          ),
        ),
        Positioned(
          left: 12,
          top: 44,
          child: _GlassTag(
            icon: task.kind.icon,
            title: task.kind.label,
            sub: task.when,
          ),
        ),
        Positioned(
          top: 43,
          right: 11,
          child: PPIconBtn(
            PPIcons.arrowUpRight,
            label: 'Open ${p.name}',
            iconSize: 22,
            onTap: () =>
                Navigator.of(context).pushNamed(R.plantDetail, arguments: p.id),
          ),
        ),
        Positioned(
          left: 18,
          right: 14,
          bottom: 14,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PPHeading(p.displayName ?? p.name, size: 20, height: 1.08),
                    const SizedBox(height: 4),
                    T(
                      '${p.room} · Health ${p.health}',
                      size: 14,
                      color: PP.ink2,
                      height: 1.3,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Semantics(
                label: '${task.kind.label} ${p.name}: mark done',
                child: Tap(
                  onTap: onDone,
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.fromLTRB(8, 0, 18, 0),
                    decoration: BoxDecoration(
                      color: PP.ink,
                      borderRadius: BorderRadius.circular(PP.radius),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconTile(PPIcons.checkBold, size: 38, iconSize: 20),
                        SizedBox(width: 9),
                        T('Done', color: PP.white),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AllDone extends StatelessWidget {
  const _AllDone({super.key, required this.caughtUp});
  final bool caughtUp;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned(
        left: 30,
        width: 320,
        bottom: 62,
        height: 214,
        child: IgnorePointer(child: PlantImg(PPImg.monstera, height: 214)),
      ),
      const Positioned(
        left: 12,
        top: 44,
        child: _GlassTag(
          icon: PPIcons.flame,
          title: 'Care streak',
          sub: '12 days',
        ),
      ),
      Positioned(
        top: 43,
        right: 11,
        child: PPIconBtn(
          PPIcons.arrowUpRight,
          label: 'Open care schedule',
          iconSize: 22,
          onTap: () => Navigator.of(context).pushNamed(R.careSchedule),
        ),
      ),
      Positioned(
        left: 18,
        right: 18,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            PPHeading(caughtUp ? 'A day off' : 'All done', size: 20),
            const SizedBox(height: 4),
            T(
              caughtUp
                  ? 'No care tasks scheduled for today.'
                  : 'Nothing else is due until tomorrow.',
              size: 14,
              color: PP.ink2,
              height: 1.35,
            ),
          ],
        ),
      ),
    ],
  );
}

/// Translucent white tag on the teal tab ("Water · Due at 8:00").
class _GlassTag extends StatelessWidget {
  const _GlassTag({required this.icon, required this.title, required this.sub});
  final IconData icon;
  final String title;
  final String sub;

  @override
  Widget build(BuildContext context) => Container(
    height: 46,
    padding: const EdgeInsets.fromLTRB(13, 0, 16, 0),
    decoration: BoxDecoration(
      color: PP.glass,
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 21, color: PP.white),
        const SizedBox(width: 9),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            T(title, size: 14, color: PP.white, height: 1.2),
            T(sub, size: 13, color: PP.white, height: 1.2),
          ],
        ),
      ],
    ),
  );
}

/// Garden grid card: plant, name, health status and score.
class PlantCard extends StatelessWidget {
  const PlantCard(this.plant, {super.key});
  final Plant plant;

  @override
  Widget build(BuildContext context) {
    final pothos = plant.image == PPImg.pothos;
    return Tap(
      onTap: () =>
          Navigator.of(context).pushNamed(R.plantDetail, arguments: plant.id),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
        decoration: cardDeco(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 166,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(PP.radius),
                child: pothos
                    // The trailing pothos is shown cropped from the top.
                    ? OverflowBox(
                        alignment: Alignment.topCenter,
                        maxHeight: 330,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 0),
                          child: Transform.translate(
                            offset: const Offset(0, -6),
                            child: Image.asset(plant.image, height: 330),
                          ),
                        ),
                      )
                    : Align(
                        alignment: Alignment.bottomCenter,
                        child: Image.asset(plant.image, height: 158),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(6, 12, 4, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(plant.name, height: 1.2, maxLines: 1),
                  const SizedBox(height: 4),
                  HealthTag(ok: plant.healthy),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          label: 'Health ${plant.health} of 100',
                          child: PPHeading(
                            '${plant.health}',
                            size: 26,
                            height: 1,
                          ),
                        ),
                      ),
                      const IconTile(
                        PPIcons.arrowUpRight,
                        size: 40,
                        iconSize: 19,
                        bg: PP.ink,
                        fg: PP.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// First-load skeleton, optionally with the "taking longer" notice.
class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.slow});
  final bool slow;

  @override
  Widget build(BuildContext context) {
    Widget bar(double w, double h, {double r = 4, Color c = PP.stone}) =>
        Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(r),
          ),
        );
    return Semantics(
      label: 'Loading',
      child: _Pulse(
        child: ListView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.only(top: topGap(context, 26)),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    bar(30, 30, r: 6),
                    const SizedBox(width: 10),
                    bar(150, 16),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  bar(250, 32),
                  const SizedBox(height: 10),
                  bar(170, 32),
                ],
              ),
            ),
            if (slow)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: FAlert(
                  icon: Icon(PPIcons.clock4),
                  title: Text('This is taking longer than usual…'),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  bar(48, 48, r: 6),
                  const SizedBox(width: 6),
                  bar(69, 48, r: 6),
                  const SizedBox(width: 6),
                  bar(75, 48, r: 6),
                  const Spacer(),
                  bar(96, 48, r: 6),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TabStage(
                height: 306,
                layers: const [
                  Color(0xFFE1DFD2),
                  Color(0xFFD9D7C9),
                  Color(0xFFCFCDBE),
                ],
                stageColor: const Color(0xFFDEDCCF),
                child: Stack(
                  children: [
                    Positioned(
                      left: 18,
                      bottom: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(140, 22, c: const Color(0xFFC8C6B6)),
                          const SizedBox(height: 10),
                          bar(100, 14, c: const Color(0xFFC8C6B6)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 50, 16, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 70),
                      child: bar(double.infinity, 200, r: 6),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: bar(double.infinity, 250, r: 6)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gentle opacity pulse for skeletons.
class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;
  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: Tween(
      begin: 1.0,
      end: .55,
    ).animate(CurvedAnimation(parent: _c, curve: Curves.easeInOut)),
    child: widget.child,
  );
}
