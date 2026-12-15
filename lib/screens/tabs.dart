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
import 'home_screen.dart';
import 'sheets.dart';

double _navRoom(BuildContext c) => 86 + 16 + MediaQuery.paddingOf(c).bottom;

/// Outlined search field that opens the Search screen.
class SearchBox extends StatelessWidget {
  const SearchBox({super.key});

  @override
  Widget build(BuildContext context) => Tap(
    onTap: () => Navigator.of(context).pushNamed(R.search),
    child: Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: PP.card,
        borderRadius: BorderRadius.circular(PP.radius),
        border: Border.all(color: PP.ink, width: 1.5),
      ),
      child: const Row(
        children: [
          Icon(PPIcons.search, size: 20, color: PP.ink),
          SizedBox(width: 10),
          T('Search your plants', size: 16, color: PP.mute2),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- S08 Plants

class PlantsTab extends StatefulWidget {
  const PlantsTab({super.key, this.state = PlantsState.normal});
  final PlantsState state;
  @override
  State<PlantsTab> createState() => _PlantsTabState();
}

class _PlantsTabState extends State<PlantsTab> {
  int _f = 0;
  late PlantsState _state = widget.state;
  static const _rooms = ['All plants', 'Living room', 'Bedroom', 'Kitchen'];

  @override
  Widget build(BuildContext context) {
    if (_state == PlantsState.empty) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          topGap(context, 28),
          16,
          _navRoom(context),
        ),
        child: TabbedStage(
          child: StagePanel(
            title: 'No plants yet',
            image: PPImg.pot,
            imageHeight: 230,
            imageBottom: 104,
            action: PPTilePill(
              'Scan',
              icon: PPIcons.scanLine,
              onTap: () => Navigator.of(context).pushNamed(R.scan),
            ),
          ),
        ),
      );
    }
    if (_state == PlantsState.error) {
      return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16, topGap(context, 28), 16, 12),
            child: const SearchBox(),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 6, 16, _navRoom(context)),
              child: StagePanel(
                title: 'Couldn’t load\nyour plants',
                image: PPImg.monsteraTall,
                imageHeight: 370,
                imageBottom: 60,
                grey: true,
                action: PPTilePill(
                  'Try again',
                  icon: PPIcons.refreshCw,
                  onTap: () => setState(() => _state = PlantsState.normal),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final room = _rooms[_f];
    final shown = plants.where((p) => _f == 0 || p.room == room).toList();
    final n = shown.length;
    // Same split as the design: left column then right column.
    const leftIds = ['little-monstera', 'monstera'];
    final left = shown.where((p) => leftIds.contains(p.id)).toList();
    final right = shown.where((p) => !leftIds.contains(p.id)).toList();

    return RefreshIndicator(
      color: PP.teal,
      backgroundColor: PP.card,
      onRefresh: () => Future.delayed(const Duration(milliseconds: 700)),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.only(
          top: topGap(context, 28),
          bottom: _navRoom(context),
        ),
        children: [
          Semantics(
            header: true,
            label: 'Your plant collection',
            child: const SizedBox.shrink(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBox(),
          ),
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              children: [
                for (final (i, r) in _rooms.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  PPChip(r, on: _f == i, onTap: () => setState(() => _f = i)),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(6, 4, 0, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PPHeading(
                              n == 1 ? '1 plant' : '$n plants',
                              size: 21,
                            ),
                            const SizedBox(height: 4),
                            T(
                              _f == 0 ? 'Across your home' : 'In the $room',
                              size: 14,
                              color: PP.mute,
                            ),
                          ],
                        ),
                      ),
                      for (final p in left) ...[
                        const SizedBox(height: 12),
                        PlantCard(p),
                      ],
                      if (_f == 0) ...[
                        const SizedBox(height: 12),
                        Tap(
                          onTap: () => Navigator.of(context).pushNamed(R.scan),
                          child: Container(
                            constraints: const BoxConstraints(minHeight: 148),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: PP.lime,
                              borderRadius: BorderRadius.circular(PP.radius),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                IconTile(
                                  PPIcons.scanLine,
                                  size: 46,
                                  iconSize: 22,
                                  bg: PP.ink,
                                  fg: PP.lime,
                                ),
                                SizedBox(height: 50),
                                T('Add a plant', size: 17, height: 1.2),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, p) in right.indexed) ...[
                        if (i > 0) const SizedBox(height: 12),
                        PlantCard(p),
                      ],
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

// ---------------------------------------------------------------- S17 Diary

enum _Kind { note, water, mile }

class _Entry {
  const _Entry(
    this.date,
    this.kind,
    this.title, {
    this.tag,
    this.image,
    this.alignY = -.5,
    this.local = false,
    this.icon,
  });
  final String date;
  final _Kind kind;
  final String title;
  final String? tag;
  final String? image;
  final double alignY;
  final bool local;
  final IconData? icon;
}

const _entries = [
  _Entry(
    '14 Dec',
    _Kind.note,
    'Leaf edges look crisp',
    tag: 'Bird of paradise',
    image: PPImg.bird,
    alignY: -.88,
    local: true,
  ),
  _Entry('14 Dec', _Kind.mile, '12-day streak', icon: PPIcons.trophy),
  _Entry(
    '13 Dec',
    _Kind.note,
    'Bought a new mister',
    tag: 'General',
    local: true,
  ),
  _Entry(
    '8 Dec',
    _Kind.water,
    'Watered',
    tag: 'Monstera',
    image: PPImg.monstera,
  ),
  _Entry(
    '2 Dec',
    _Kind.note,
    'New leaf at the top',
    tag: 'Pothos',
    image: PPImg.pothos,
    alignY: -.72,
  ),
  _Entry(
    '1 Dec',
    _Kind.water,
    'Watered',
    tag: 'Monstera',
    image: PPImg.monstera,
  ),
  _Entry('20 Oct', _Kind.mile, 'Monstera joined', icon: PPIcons.sprout),
];

class DiaryTab extends StatefulWidget {
  const DiaryTab({super.key, this.empty = false});
  final bool empty;
  @override
  State<DiaryTab> createState() => _DiaryTabState();
}

class _DiaryTabState extends State<DiaryTab> {
  int _f = 0;
  int _unsynced = 2;
  final _removed = <int>{};

  Future<void> _delete(int i) async {
    final e = _entries[i];
    final r = await showDeleteNote(context, text: e.title, synced: !e.local);
    if (r != null && mounted) {
      setState(() => _removed.add(i));
      showPPSnack(
        context,
        'Note deleted',
        action: 'Undo',
        onAction: () => setState(() => _removed.remove(i)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final header = Padding(
      padding: EdgeInsets.fromLTRB(20, topGap(context, 20), 16, 10),
      child: Row(
        children: [
          const Expanded(child: PPHeading('Diary', size: 24)),
          if (!widget.empty && _unsynced > 0) ...[
            Tap(
              label: 'Sync $_unsynced notes',
              onTap: () {
                setState(() => _unsynced = 0);
                showPPSnack(context, 'Notes synced', action: null);
              },
              child: SizedBox(
                height: 48,
                child: Center(
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 13),
                    decoration: BoxDecoration(
                      color: PP.sand,
                      borderRadius: BorderRadius.circular(PP.radius),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          PPIcons.cloudUpload,
                          size: 17,
                          color: PP.ink,
                        ),
                        const SizedBox(width: 6),
                        T('Sync $_unsynced', size: 14),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          PPIconBtn(
            PPIcons.plus,
            label: 'Add a note',
            bg: PP.ink,
            fg: PP.lime,
            bordered: false,
            onTap: () => showNewNote(context),
          ),
        ],
      ),
    );

    if (widget.empty) {
      return Column(
        children: [
          header,
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 6, 16, _navRoom(context)),
              child: TabbedStage(
                child: StagePanel(
                  title: 'Nothing here yet',
                  image: PPImg.snake,
                  imageHeight: 360,
                  imageBottom: 56,
                  action: PPTilePill(
                    'Add a note',
                    icon: PPIcons.plus,
                    onTap: () => showNewNote(context),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final want = [null, _Kind.note, _Kind.water, _Kind.mile][_f];
    final list = [
      for (final (i, e) in _entries.indexed)
        if (!_removed.contains(i) && (want == null || e.kind == want)) (i, e),
    ];

    return Column(
      children: [
        header,
        SizedBox(
          height: 58,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            children: [
              for (final (i, l) in [
                'All',
                'Notes',
                'Watering',
                'Milestones',
              ].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                PPChip(l, on: _f == i, onTap: () => setState(() => _f = i)),
              ],
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: EdgeInsets.fromLTRB(16, 0, 16, _navRoom(context)),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: 9),
            itemBuilder: (_, k) {
              final (i, e) = list[k];
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 50,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 22),
                      child: T(e.date, size: 14, color: PP.mute),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: e.kind == _Kind.mile ? _milestone(e) : _note(i, e),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _milestone(_Entry e) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: PP.lime,
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    child: Row(
      children: [
        IconTile(e.icon!, bg: PP.ink, fg: PP.lime),
        const SizedBox(width: 12),
        Expanded(child: PPHeading(e.title, size: 17)),
      ],
    ),
  );

  Widget _note(int i, _Entry e) => Container(
    padding: EdgeInsets.fromLTRB(12, 10, e.kind == _Kind.note ? 4 : 12, 10),
    decoration: cardDeco(),
    child: IntrinsicHeight(
      child: Row(
        children: [
          Container(
            width: 4,
            decoration: BoxDecoration(
              color: e.kind == _Kind.note ? const Color(0xFFD9B650) : PP.teal,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 11),
          if (e.image != null)
            PlantThumb(e.image!, size: 44, alignY: e.alignY)
          else
            const IconTile(
              PPIcons.notebookPen,
              iconSize: 21,
              bg: PP.bone,
              fg: PP.teal,
            ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                T(e.title),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  children: [
                    T(e.tag ?? '', size: 14, color: PP.mute),
                    if (e.local && _unsynced > 0)
                      const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(PPIcons.smartphone, size: 13, color: PP.mute),
                          SizedBox(width: 4),
                          T('On device', size: 14, color: PP.mute),
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (e.kind == _Kind.note)
            PPIconBtn(
              PPIcons.trash,
              label: 'Delete note',
              bg: Colors.transparent,
              fg: const Color(0xFF6B7384),
              bordered: false,
              onTap: () => _delete(i),
            ),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- S18 Profile

class ProfileTab extends StatefulWidget {
  const ProfileTab({super.key, this.alertsOff = false});
  final bool alertsOff;
  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  final _g = [true, true, true, false];
  late bool _alertsOff = widget.alertsOff;
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  String _city = userCity;

  @override
  Widget build(BuildContext context) {
    const toggles = [
      (PPIcons.bell, 'Reminders'),
      (PPIcons.calendarCheck, 'Daily summary'),
      (PPIcons.volume2, 'Sound'),
      (PPIcons.vibrate, 'Vibration'),
    ];
    return ListView(
      padding: EdgeInsets.only(
        top: topGap(context, 28),
        bottom: _navRoom(context),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: TabStage(
            height: 206,
            layers: const [PP.lime, PP.teal],
            frontTop: 15,
            stageTop: 118,
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  right: 10,
                  top: 42,
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: PP.lime,
                          shape: BoxShape.circle,
                        ),
                        child: PPHeading(userFirst[0], size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            PPHeading(
                              userName,
                              size: 18,
                              color: PP.white,
                              maxLines: 1,
                            ),
                            T(
                              userEmail,
                              size: 14,
                              color: PP.white,
                              maxLines: 1,
                            ),
                          ],
                        ),
                      ),
                      PPIconBtn(
                        PPIcons.pencil,
                        label: 'Edit profile',
                        onTap: () => showEditProfile(context),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  top: 118,
                  bottom: 0,
                  child: Row(
                    children: [
                      for (final (v, l) in [
                        ('12', 'day streak'),
                        ('46', 'tasks done'),
                        ('7', 'entries'),
                      ])
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              PPHeading(v, size: 28),
                              T(l, size: 13, color: PP.ink2),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (_alertsOff)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: FAlert(
              icon: const Icon(PPIcons.bell),
              title: Row(
                children: [
                  const Expanded(child: Text('Phone alerts are off')),
                  FButton(
                    size: .xs,
                    mainAxisSize: .min,
                    onPress: () => setState(() => _alertsOff = false),
                    child: const Text('Allow'),
                  ),
                ],
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: FTileGroup(
            children: [
              for (final (i, t) in toggles.indexed)
                FTile(
                  enabled: !_alertsOff,
                  prefix: Icon(t.$1),
                  title: Text(t.$2),
                  onPress: () => setState(() => _g[i] = !_g[i]),
                  suffix: FSwitch(
                    value: !_alertsOff && _g[i],
                    enabled: !_alertsOff,
                    semanticsLabel: t.$2,
                    onChange: (v) => setState(() => _g[i] = v),
                  ),
                ),
              FTile(
                prefix: const Icon(PPIcons.clock4),
                title: const Text('Daily time'),
                details: Text(
                  '${_time.hour}:${_time.minute.toString().padLeft(2, '0')}',
                ),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () async {
                  final t = await showReminderTime(context, _time);
                  if (t != null) setState(() => _time = t);
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: FTileGroup(
            children: [
              FTile(
                prefix: const Icon(PPIcons.mapPin),
                title: const Text('City'),
                details: Text(_city),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () async {
                  final c = await showChooseCity(context, _city);
                  if (c != null) setState(() => _city = c);
                },
              ),
              FTile(
                prefix: const Icon(PPIcons.users),
                title: const Text('Community'),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () => Navigator.of(context)
                    .pushNamed(R.home, arguments: const HomeArgs(feed: true)),
              ),
              FTile(
                prefix: const Icon(PPIcons.ban),
                title: const Text('Blocked people'),
                details: Text('1'),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () => Navigator.of(context).pushNamed(R.blockedPeople),
              ),
              FTile(
                prefix: const Icon(PPIcons.circleQuestionMark),
                title: const Text('Help'),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () => Navigator.of(context).pushNamed(R.help),
              ),
              FTile(
                prefix: const Icon(PPIcons.shieldCheck),
                title: const Text('Privacy'),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () => Navigator.of(context).pushNamed(R.privacy),
              ),
              FTile(
                prefix: const Icon(PPIcons.logOut),
                title: const Text('Log out'),
                suffix: const Icon(PPIcons.chevronRight),
                onPress: () async {
                  final out = await showLogOut(context);
                  if (out == true && context.mounted) {
                    Navigator.of(context)
                        .pushNamedAndRemoveUntil(R.welcome, (_) => false);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
