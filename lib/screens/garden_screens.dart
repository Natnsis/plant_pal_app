import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';
import '../widgets/shapes.dart';
import 'sheets.dart';

/// Card row with a coloured status bar, thumbnail and trailing widget.
class _BarRow extends StatelessWidget {
  const _BarRow({
    required this.bar,
    required this.leading,
    required this.title,
    this.sub,
    this.subColor = PP.mute,
    this.trailing,
    this.onTap,
  });
  final Color bar;
  final Widget leading;
  final String title;
  final String? sub;
  final Color subColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 16, 9),
      decoration: cardDeco(),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: bar,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 11),
            leading,
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(title),
                  if (sub != null) T(sub!, size: 14, color: subColor),
                ],
              ),
            ),
            if (trailing != null) Center(child: trailing),
          ],
        ),
      ),
    ),
  );
}

Widget _thumb(Plant p, {double size = 48}) =>
    PlantThumb(p.image, size: size, color: p.thumbBg, alignY: p.thumbY);

// ---------------------------------------------------------------- S07 Search

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery = ''});
  final String initialQuery;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _c = TextEditingController(text: widget.initialQuery);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  // The design orders results with Little Monstera first.
  static const _order = [
    'little-monstera',
    'bird',
    'pothos',
    'monstera',
    'snake',
  ];

  @override
  Widget build(BuildContext context) {
    final t = _c.text.trim().toLowerCase();
    final hits = [
      for (final id in _order)
        if (t.isNotEmpty && plantById(id).searchText.contains(t)) plantById(id),
    ];
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, topGap(context, 24), 16, 14),
            child: Row(
              children: [
                const BackBtn(),
                const SizedBox(width: 10),
                Expanded(
                  child: FTextField(
                    control: .managed(
                      controller: _c,
                      onChange: (_) => setState(() {}),
                    ),
                    hint: 'Search your plants',
                    autofocus: widget.initialQuery.isEmpty,
                    prefixBuilder: (_, _, _) => const Padding(
                      padding: EdgeInsetsDirectional.only(start: 16, end: 4),
                      child: Icon(PPIcons.search),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: t.isEmpty || hits.isEmpty
                ? Padding(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: t.isEmpty
                        ? const StagePanel(
                            title: 'Name, room\nor species',
                            image: PPImg.monstera,
                            imageHeight: 500,
                            imageBottom: -30,
                          )
                        : StagePanel(
                            title: 'No ‘${_c.text.trim()}’ here',
                            image: PPImg.pot,
                            imageHeight: 230,
                            imageBottom: 170,
                          ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: hits.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, i) {
                      final p = hits[i];
                      return Tap(
                        onTap: () =>
                            Navigator.of(context)
                                .pushNamed(R.plantDetail, arguments: p.id),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(10, 9, 14, 9),
                          decoration: cardDeco(),
                          child: Row(
                            children: [
                              _thumb(p, size: 52),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    T(p.name),
                                    T(p.room, size: 14, color: PP.mute),
                                  ],
                                ),
                              ),
                              const Icon(
                                PPIcons.arrowUpRight,
                                size: 20,
                                color: PP.ink,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S10 Notifications

class _Notice {
  const _Notice(
    this.title,
    this.time, {
    this.plant,
    this.icon,
    this.iconBg = PP.bone,
    this.post = false,
  });
  final String title;
  final String time;
  final String? plant;
  final IconData? icon;
  final Color iconBg;
  final bool post;
}

const _notices = [
  _Notice('Mist Bird of paradise', '9:00', plant: 'bird'),
  _Notice('Water Monstera', '8:00', plant: 'monstera'),
  _Notice('12-day care streak', '7:00', icon: PPIcons.trophy, iconBg: PP.mint),
  _Notice(
    'Hanna commented',
    'Yesterday',
    icon: PPIcons.messageCircle,
    post: true,
  ),
  _Notice('Dust big leaves', 'Yesterday', icon: PPIcons.lightbulb),
];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key, this.empty = false});
  final bool empty;
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _read = [false, false, false, true, true];
  final _gone = [false, false, false, false, false];

  bool get _empty => widget.empty || !_gone.contains(false);

  void _open(int i) {
    setState(() => _read[i] = true);
    final n = _notices[i];
    if (n.plant != null) {
      Navigator.of(context).pushNamed(R.plantDetail, arguments: n.plant);
    } else if (n.post) {
      Navigator.of(context).pushNamed(R.communityPost);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PPHeader(
          'Notifications',
          trailing: _empty
              ? null
              : PPIconBtn(
                  PPIcons.check,
                  label: 'Mark all as read',
                  bg: Colors.transparent,
                  bordered: false,
                  onTap: () => setState(() => _read.fillRange(0, 5, true)),
                ),
        ),
        Expanded(
          child: _empty
              ? Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    6,
                    16,
                    18 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: const StagePanel(
                    title: 'All quiet',
                    image: PPImg.snake,
                    imageHeight: 500,
                    imageBottom: -26,
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    for (var i = 0; i < 5; i++)
                      if (!_gone[i])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _row(i),
                        ),
                  ],
                ),
        ),
      ],
    ),
  );

  Widget _row(int i) {
    final n = _notices[i];
    final unread = !_read[i];
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 4, 9),
      decoration: cardDeco(),
      child: Row(
        children: [
          Expanded(
            child: Tap(
              onTap: () => _open(i),
              child: Row(
                children: [
                  if (n.plant != null)
                    _thumb(plantById(n.plant!))
                  else
                    IconTile(
                      n.icon!,
                      size: 48,
                      iconSize: 21,
                      bg: n.iconBg,
                      fg: PP.deep,
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        T(
                          n.title,
                          weight: unread ? FontWeight.w500 : FontWeight.w400,
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            if (unread) ...[
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: PP.lime,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const T(
                                  'New',
                                  size: 13,
                                  weight: FontWeight.w500,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(width: 7),
                            ],
                            T(n.time, size: 13, color: PP.mute),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PPIconBtn(
            PPIcons.trash,
            label: 'Delete: ${n.title}',
            bg: Colors.transparent,
            fg: const Color(0xFF6B7384),
            bordered: false,
            onTap: () => setState(() => _gone[i] = true),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S11 Garden health

class GardenHealthScreen extends StatelessWidget {
  const GardenHealthScreen({super.key, this.empty = false});
  final bool empty;

  static const _issues = {
    'little-monstera': 'Overwatered',
    'bird': 'Air too dry',
  };

  @override
  Widget build(BuildContext context) {
    if (empty) {
      return Scaffold(
        body: Column(
          children: [
            const PPHeader('Garden health'),
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  6,
                  16,
                  18 + MediaQuery.paddingOf(context).bottom,
                ),
                child: TabbedStage(
                  child: StagePanel(
                    title: 'No score yet',
                    image: PPImg.pot,
                    imageHeight: 250,
                    imageBottom: 150,
                    action: PPTilePill(
                      'Scan',
                      icon: PPIcons.scanLine,
                      onTap: () => Navigator.of(context).pushNamed(R.scan),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final sick = ['little-monstera', 'bird'].map(plantById);
    final well = ['pothos', 'monstera', 'snake'].map(plantById);
    Widget row(Plant p) => Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _BarRow(
        bar: _issues.containsKey(p.id) ? PP.danger : PP.teal,
        leading: _thumb(p),
        title: p.name,
        sub: _issues[p.id],
        subColor: PP.danger,
        trailing: PPHeading('${p.health}', size: 24),
        onTap: () =>
            Navigator.of(context).pushNamed(R.plantDetail, arguments: p.id),
      ),
    );

    return Scaffold(
      body: Column(
        children: [
          const PPHeader('Garden health'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    height: 244,
                    child: TabStage(
                      height: 244,
                      layers: const [PP.lime, PP.teal],
                      frontTop: 15,
                      stageTop: 78,
                      child: Stack(
                        children: [
                          const Positioned(
                            right: 18,
                            bottom: 14,
                            height: 214,
                            child: PlantImg(PPImg.monsteraTall, height: 214),
                          ),
                          const Positioned(
                            left: 14,
                            top: 30,
                            child: Row(
                              children: [
                                Icon(PPIcons.flame, size: 19, color: PP.white),
                                SizedBox(width: 8),
                                T('12-day streak', size: 14, color: PP.white),
                              ],
                            ),
                          ),
                          Positioned(
                            left: 20,
                            bottom: 18,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PPHeading('76', size: 88, height: .9),
                                const SizedBox(height: 10),
                                const T(
                                  'Average of 5 plants',
                                  size: 14,
                                  color: PP.ink2,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 18, 20, 10),
                  child: PPHeading('2 need care', size: 16),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: sick.map(row).toList()),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, 10),
                  child: PPHeading('Doing well', size: 16),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(children: well.map(row).toList()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S12 Weather

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});
  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  String _city = userCity;

  @override
  Widget build(BuildContext context) {
    const hours = [
      ('Now', PPIcons.cloudSun, '19°'),
      ('10:00', PPIcons.cloudSun, '21°'),
      ('11:00', PPIcons.sun, '22°'),
      ('12:00', PPIcons.sun, '23°'),
      ('13:00', PPIcons.sun, '24°'),
      ('14:00', PPIcons.cloudSun, '23°'),
    ];
    const days = [
      ('Wed', PPIcons.sun, '8°', '24°'),
      ('Thu', PPIcons.sun, '8°', '25°'),
      ('Fri', PPIcons.cloudSun, '10°', '23°'),
      ('Sat', PPIcons.cloud, '11°', '22°'),
    ];
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, topGap(context, 20), 16, 12),
            child: Row(
              children: [
                const SizedBox(width: 48, child: BackBtn()),
                Expanded(
                  child: Center(
                    child: Tap(
                      label: '$_city, change city',
                      onTap: () async {
                        final c = await showChooseCity(context, _city);
                        if (c != null) setState(() => _city = c);
                      },
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PPHeading(_city, size: 18),
                            const SizedBox(width: 6),
                            const Icon(
                              PPIcons.chevronDown,
                              size: 20,
                              color: PP.ink,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.only(
                bottom: 20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  height: 216,
                  decoration: BoxDecoration(
                    color: PP.teal,
                    borderRadius: BorderRadius.circular(PP.radiusLg),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      const Positioned(
                        right: 4,
                        bottom: -34,
                        height: 232,
                        child: PlantImg(PPImg.bird, height: 232),
                      ),
                      const Positioned(
                        left: 20,
                        top: 18,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PPHeading(
                              '19°',
                              size: 92,
                              color: PP.white,
                              height: .95,
                            ),
                            SizedBox(height: 2),
                            T('Partly cloudy', color: PP.white),
                          ],
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: PP.lime,
                            borderRadius: BorderRadius.circular(PP.radius),
                          ),
                          child: const Row(
                            children: [
                              Icon(PPIcons.droplets, size: 17, color: PP.ink),
                              SizedBox(width: 7),
                              T('Water as usual', size: 14),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: StatColumn(
                          PPIcons.droplets,
                          '42%',
                          'humidity',
                          iconSize: 27,
                          gap: 7,
                        ),
                      ),
                      Expanded(
                        child: StatColumn(
                          PPIcons.thermometer,
                          '18°',
                          'feels like',
                          iconSize: 27,
                          gap: 7,
                        ),
                      ),
                      Expanded(
                        child: StatColumn(
                          PPIcons.sunrise,
                          '24°',
                          'high today',
                          iconSize: 27,
                          gap: 7,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    itemCount: hours.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final (t, icon, v) = hours[i];
                      final now = i == 0;
                      final fg = now ? PP.white : PP.ink;
                      return Container(
                        width: 58,
                        decoration: now
                            ? BoxDecoration(
                                color: PP.ink,
                                borderRadius: BorderRadius.circular(PP.radius),
                              )
                            : cardDeco(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            T(t, size: 13, color: fg),
                            const SizedBox(height: 8),
                            Icon(icon, size: 22, color: fg),
                            const SizedBox(height: 8),
                            T(v, size: 15, weight: FontWeight.w500, color: fg),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  decoration: cardDeco(),
                  child: Column(
                    children: [
                      for (final (d, icon, lo, hi) in days)
                        SizedBox(
                          height: 40,
                          child: Row(
                            children: [
                              Expanded(child: T(d)),
                              Icon(icon, size: 20, color: PP.teal),
                              const SizedBox(width: 14),
                              SizedBox(
                                width: 30,
                                child: T(
                                  lo,
                                  size: 14,
                                  color: PP.mute,
                                  align: TextAlign.right,
                                ),
                              ),
                              const SizedBox(width: 14),
                              SizedBox(
                                width: 30,
                                child: T(
                                  hi,
                                  size: 14,
                                  weight: FontWeight.w500,
                                  align: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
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

// ---------------------------------------------------------------- S09 Care schedule

enum _St { due, scheduled, done, skipped }

class _Slot {
  const _Slot(this.time, this.kind, this.plant, this.base);
  final String time;
  final String kind;
  final String plant;
  final _St base;
}

const _today = [
  _Slot('8:00', 'Water', 'monstera', _St.due),
  _Slot('9:00', 'Mist', 'bird', _St.due),
  _Slot('10:00', 'Rotate', 'pothos', _St.scheduled),
  _Slot('18:00', 'Fertilize', 'snake', _St.scheduled),
];

const _otherDays = <int, List<_Slot>>{
  0: [
    _Slot('8:00', 'Water', 'little-monstera', _St.done),
    _Slot('9:00', 'Mist', 'bird', _St.done),
    _Slot('10:00', 'Water', 'pothos', _St.done),
    _Slot('18:00', 'Rotate', 'snake', _St.done),
  ],
  2: [_Slot('9:00', 'Mist', 'bird', _St.scheduled)],
  4: [_Slot('8:00', 'Water', 'pothos', _St.scheduled)],
};

class CareScheduleScreen extends StatefulWidget {
  const CareScheduleScreen({super.key, this.empty = false});
  final bool empty;
  @override
  State<CareScheduleScreen> createState() => _CareScheduleScreenState();
}

class _CareScheduleScreenState extends State<CareScheduleScreen> {
  int _d = 1;
  int _open = 1;
  final List<_St?> _s = [_St.done, null, null, null];

  void _set(int i, _St? v) => setState(() {
    _s[i] = v;
    _open = v != null ? _s.indexWhere((x) => x == null) : i;
  });

  String get _progress {
    if (widget.empty) return '';
    return switch (_d) {
      0 => ' · 4 of 4 done',
      1 => ' · ${_s.where((x) => x == _St.done).length} of 4 done',
      2 || 4 => ' · 1 task',
      _ => '',
    };
  }

  @override
  Widget build(BuildContext context) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dots = widget.empty
        ? List.filled(7, Colors.transparent)
        : [
            PP.teal,
            PP.teal,
            PP.stone2,
            Colors.transparent,
            PP.stone2,
            Colors.transparent,
            Colors.transparent,
          ];
    final off = widget.empty || _d == 3 || _d > 4;

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              PPHeader(
                'Schedule',
                subtitle: 'December 2026$_progress',
                bottom: 4,
                trailing: PPIconBtn(
                  PPIcons.calendarCheck,
                  label: 'Go to today',
                  iconSize: 21,
                  onTap: () => setState(() => _d = 1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Tap(
                          label: '${names[i]} ${14 + i} December',
                          onTap: () => setState(() => _d = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            height: 66,
                            decoration: _d == i
                                ? cardDeco()
                                : const BoxDecoration(),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                T(
                                  names[i],
                                  size: 13,
                                  color: PP.mute,
                                  height: 1.2,
                                ),
                                const SizedBox(height: 5),
                                T(
                                  '${14 + i}',
                                  size: 17,
                                  weight: FontWeight.w500,
                                  height: 1.1,
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: dots[i],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: off
                    ? (widget.empty
                          ? Padding(
                              padding: const EdgeInsets.fromLTRB(16, 6, 16, 18),
                              child: TabbedStage(
                                child: StagePanel(
                                  title: 'Day off',
                                  image: PPImg.bird,
                                  imageHeight: 400,
                                  imageBottom: 26,
                                ),
                              ),
                            )
                          : const Padding(
                              padding: EdgeInsets.fromLTRB(32, 64, 32, 120),
                              child: Column(
                                children: [
                                  IconTile(
                                    PPIcons.sunrise,
                                    size: 84,
                                    iconSize: 36,
                                    bg: PP.card,
                                    fg: PP.teal,
                                  ),
                                  SizedBox(height: 14),
                                  PPHeading('Day off', size: 22),
                                ],
                              ),
                            ))
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 110),
                        children: _slots(),
                      ),
              ),
            ],
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 110,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00E9E7DC), Color(0xF2E9E7DC)],
                    stops: [0, .7],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 20 + MediaQuery.paddingOf(context).bottom,
            child: PPIconBtn(
              PPIcons.plus,
              label: 'Add a reminder',
              size: 64,
              iconSize: 27,
              bg: PP.ink,
              fg: PP.lime,
              bordered: false,
              radius: PP.radiusLg,
              onTap: () => showAddReminder(context, noPlants: widget.empty),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _slots() {
    final out = <Widget>[];
    Widget time(
      String t, {
      bool now = false,
      bool faint = false,
      double top = 12,
    }) => SizedBox(
      width: 52,
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: Align(
          alignment: Alignment.topLeft,
          child: Transform.translate(
            offset: const Offset(-7, 0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
              decoration: now
                  ? BoxDecoration(
                      color: PP.ink,
                      borderRadius: BorderRadius.circular(4),
                    )
                  : null,
              child: T(
                t,
                size: 14,
                weight: now ? FontWeight.w500 : FontWeight.w400,
                color: now ? PP.white : (faint ? PP.mute2 : PP.ink),
                height: 1.2,
              ),
            ),
          ),
        ),
      ),
    );

    void add(Widget left, Widget right) => out.add(
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            left,
            const SizedBox(width: 8),
            Expanded(child: right),
          ],
        ),
      ),
    );

    if (_d != 1) {
      for (final s in _otherDays[_d] ?? const <_Slot>[]) {
        add(time(s.time), _card(s, s.base));
      }
      return out;
    }

    for (var i = 0; i < _today.length; i++) {
      if (i == 3) {
        for (final t in ['12:00', '14:00', '16:00']) {
          add(
            time(t, faint: true, top: 0),
            Container(
              height: 1,
              margin: const EdgeInsets.only(top: 12),
              color: PP.stone,
            ),
          );
        }
      }
      final s = _today[i];
      final st = _s[i] ?? s.base;
      add(time(s.time, now: i == 1), _card(s, st, index: i));
    }
    return out;
  }

  Widget _card(_Slot s, _St st, {int? index}) {
    final p = plantById(s.plant);
    final bar = switch (st) {
      _St.done => PP.teal,
      _St.due => const Color(0xFFD9B650),
      _ => PP.stone2,
    };
    final fg = switch (st) {
      _St.done => PP.teal,
      _St.due => PP.ink,
      _ => PP.mute,
    };
    final label = switch (st) {
      _St.done => 'Done',
      _St.due => 'Due',
      _St.skipped => 'Skipped',
      _St.scheduled => 'Scheduled',
    };
    final sel = index != null && _open == index;
    final pending = index != null && _s[index] == null;

    Widget outline(String l, VoidCallback onTap) => Expanded(
      child: FButton(
        variant: .outline,
        size: .xs,
        onPress: onTap,
        child: Text(l),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: cardDeco(),
      child: Column(
        children: [
          Tap(
            onTap: index == null
                ? null
                : () => setState(() => _open = sel ? -1 : index),
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    width: 4,
                    decoration: BoxDecoration(
                      color: bar,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        T(s.kind, size: 16),
                        T(p.name, size: 14, color: PP.mute),
                        const SizedBox(height: 3),
                        T(label, size: 13, color: fg),
                      ],
                    ),
                  ),
                  const SizedBox(width: 11),
                  _thumb(p, size: 52),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            child: !sel
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Row(
                      children: pending
                          ? [
                              outline('Skip', () => _set(index, _St.skipped)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: FButton(
                                  size: .xs,
                                  onPress: () => _set(index, _St.done),
                                  prefix: Icon(PPIcons.checkBold),
                                  child: const Text('Done'),
                                ),
                              ),
                            ]
                          : [outline('Undo', () => _set(index, null))],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
