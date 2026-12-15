import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';
import '../widgets/sheet.dart';

void _close(BuildContext c, [Object? result]) => Navigator.of(c).pop(result);

Widget _note(String text, {double top = -10}) => Transform.translate(
  offset: Offset(0, top),
  child: T(
    text,
    size: 14,
    color: PP.mute,
    height: 1.4,
    align: TextAlign.center,
  ),
);

// ---------------------------------------------------------------- B01 Log care

Future<void> showLogCare(BuildContext context, Plant plant) =>
    showPPSheet(context, builder: (_) => _LogCare(plant));

class _LogCare extends StatefulWidget {
  const _LogCare(this.plant);
  final Plant plant;
  @override
  State<_LogCare> createState() => _LogCareState();
}

class _LogCareState extends State<_LogCare> {
  CareKind _k = CareKind.water;

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'What did ${widget.plant.name} get?',
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            for (final k in CareKind.values)
              Expanded(
                child: Tap(
                  onTap: () => setState(() => _k = k),
                  child: Column(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: _k == k ? PP.ink : PP.bone,
                          borderRadius: BorderRadius.circular(PP.radius),
                        ),
                        child: Icon(
                          k.icon,
                          size: 23,
                          color: _k == k ? PP.lime : PP.teal,
                        ),
                      ),
                      const SizedBox(height: 8),
                      T(
                        k.label,
                        size: 13,
                        weight: _k == k ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
      FButton(
        onPress: () {
          _close(context);
          showPPSnack(context, '${widget.plant.name} ${_k.past}');
        },
        child: const Text('Log it'),
      ),
    ],
  );
}

// ---------------------------------------------------------------- B02 Log growth

Future<void> showLogGrowth(BuildContext context) =>
    showPPSheet(context, builder: (_) => const _LogGrowth());

class _LogGrowth extends StatefulWidget {
  const _LogGrowth();
  @override
  State<_LogGrowth> createState() => _LogGrowthState();
}

class _LogGrowthState extends State<_LogGrowth> {
  final _h = TextEditingController();
  int _rate = 1;
  bool _err = false;
  bool _saved = false;

  @override
  void dispose() {
    _h.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_saved) {
      return PPSheet(
        children: [
          const SuccessBadge(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 48),
            child: PPHeading(
              'Growth logged',
              size: 22,
              align: TextAlign.center,
            ),
          ),
          FButton(onPress: () => _close(context), child: const Text('Done')),
        ],
      );
    }
    return PPSheet(
      title: 'How tall is it now?',
      children: [
        FTextField(
          control: .managed(
            controller: _h,
            onChange: (_) => setState(() => _err = false),
          ),
          label: const Text('Height in cm'),
          hint: '64',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          error: _err ? const Text('Enter a valid height') : null,
        ),
        FieldGroup(
          'Growing',
          child: Row(
            children: [
              for (final (i, l) in ['Slow', 'Steady', 'Fast'].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: PPChip(
                    l,
                    on: _rate == i,
                    onTap: () => setState(() => _rate = i),
                  ),
                ),
              ],
            ],
          ),
        ),
        FButton(
          onPress: () {
            final n = double.tryParse(_h.text.trim());
            setState(() => n != null && n > 0 ? _saved = true : _err = true);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- B03 Change photo

Future<void> showChangePhoto(BuildContext context, Plant plant) => showPPSheet(
  context,
  builder: (c) => PPSheet(
    children: [
      PlantTile(plant.image, height: 180, imageHeight: 160),
      const Padding(
        padding: EdgeInsets.fromLTRB(48, 4, 48, 0),
        child: PPHeading(
          'New photo',
          size: 22,
          height: 1.14,
          align: TextAlign.center,
        ),
      ),
      Row(
        children: [
          Expanded(
            child: _BigChoice(PPIcons.camera, 'Camera', () => _close(c)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _BigChoice(PPIcons.images, 'Gallery', () => _close(c)),
          ),
        ],
      ),
    ],
  ),
);

class _BigChoice extends StatelessWidget {
  const _BigChoice(this.icon, this.label, this.onTap);
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: Container(
      height: 96,
      decoration: BoxDecoration(
        color: PP.bone,
        borderRadius: BorderRadius.circular(PP.radius),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 25, color: PP.teal),
          const SizedBox(height: 9),
          T(label, size: 14),
        ],
      ),
    ),
  );
}

// ---------------------------------------------------------------- B04 Delete plant

/// Returns true when the plant was deleted.
Future<bool?> showDeletePlant(BuildContext context, Plant plant) =>
    showPPSheet<bool>(
      context,
      builder: (c) => PPSheet(
        children: [
          PlantTile(plant.image),
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 4, 48, 0),
            child: PPHeading(
              'Let ${plant.name} go?',
              size: 22,
              height: 1.14,
              align: TextAlign.center,
            ),
          ),
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: StatColumn(
                  PPIcons.calendarCheck,
                  'Care plan',
                  'and reminders',
                  iconSize: 27,
                  gap: 7,
                ),
              ),
              Expanded(
                child: StatColumn(
                  PPIcons.ruler,
                  'History',
                  'and heights',
                  iconSize: 27,
                  gap: 7,
                ),
              ),
              Expanded(
                child: StatColumn(
                  PPIcons.bookOpen,
                  'Notes',
                  'and diagnoses',
                  iconSize: 27,
                  gap: 7,
                ),
              ),
            ],
          ),
          _note('All of this goes too.', top: -4),
          SheetActions(
            left: FButton(
              variant: .destructive,
              onPress: () => _close(c, true),
              child: const Text('Delete'),
            ),
            right: FButton(
              onPress: () => _close(c, false),
              child: const Text('Keep it'),
            ),
          ),
        ],
      ),
    );

// ---------------------------------------------------------------- B05 Add a reminder

Future<void> showAddReminder(BuildContext context, {bool noPlants = false}) =>
    showPPSheet(
      context,
      builder: (_) =>
          noPlants ? const _AddReminderEmpty() : const _AddReminder(),
    );

class _AddReminder extends StatefulWidget {
  const _AddReminder();
  @override
  State<_AddReminder> createState() => _AddReminderState();
}

class _AddReminderState extends State<_AddReminder> {
  int _p = 0, _t = 0, _w = 0;
  static const _order = [
    'little-monstera',
    'bird',
    'pothos',
    'monstera',
    'snake',
  ];

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'New reminder',
    children: [
      ChipScroller(
        children: [
          for (final (i, id) in _order.indexed)
            Builder(
              builder: (_) {
                final p = plantById(id);
                final on = _p == i;
                return Tap(
                  onTap: () => setState(() => _p = i),
                  child: SizedBox(
                    width: 72,
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(PP.radiusLg),
                            border: Border.all(
                              color: on ? PP.teal : Colors.transparent,
                              width: 3,
                            ),
                          ),
                          child: PlantThumb(
                            p.image,
                            size: 58,
                            color: (i == 0 || i == 4) ? PP.sand : PP.mint,
                            alignY: i == 4 ? .1 : -.88,
                          ),
                        ),
                        const SizedBox(height: 6),
                        T(
                          p.name,
                          size: 13,
                          align: TextAlign.center,
                          weight: on ? FontWeight.w500 : FontWeight.w400,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      FieldGroup(
        'Task',
        child: ChipScroller(
          children: [
            for (final (i, k) in CareKind.values.indexed)
              PPChip(
                k.label,
                icon: k.icon,
                on: _t == i,
                onTap: () => setState(() => _t = i),
              ),
          ],
        ),
      ),
      FieldGroup(
        'When',
        child: Row(
          children: [
            for (final (i, l) in [
              'Tomorrow',
              '3 days',
              '1 week',
              '2 weeks',
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                flex: i == 0 ? 135 : 100,
                child: PPChip(
                  l,
                  on: _w == i,
                  dense: true,
                  onTap: () => setState(() => _w = i),
                ),
              ),
            ],
          ],
        ),
      ),
      FButton(
        onPress: () {
          _close(context);
          showPPSnack(context, 'Reminder scheduled', action: null);
        },
        child: const Text('Schedule'),
      ),
    ],
  );
}

class _AddReminderEmpty extends StatelessWidget {
  const _AddReminderEmpty();
  @override
  Widget build(BuildContext context) => PPSheet(
    children: [
      const PlantTile(PPImg.pot, height: 140, imageHeight: 120),
      const Padding(
        padding: EdgeInsets.fromLTRB(48, 4, 48, 0),
        child: PPHeading(
          'Add a plant first',
          size: 22,
          height: 1.14,
          align: TextAlign.center,
        ),
      ),
      FButton(
        onPress: () {
          _close(context);
          Navigator.of(context).pushNamed(R.scan);
        },
        prefix: Icon(PPIcons.scanLine),
        child: const Text('Scan'),
      ),
    ],
  );
}

// ---------------------------------------------------------------- B06 New note

Future<void> showNewNote(BuildContext context) =>
    showPPSheet(context, builder: (_) => const _NewNote());

class _NewNote extends StatefulWidget {
  const _NewNote();
  @override
  State<_NewNote> createState() => _NewNoteState();
}

class _NewNoteState extends State<_NewNote> {
  int _p = 0;
  static const _tags = [
    'General',
    'Little Monstera',
    'Bird of paradise',
    'Pothos',
    'Monstera',
    'Snake plant',
  ];

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'New note',
    children: [
      ChipScroller(
        children: [
          for (final (i, l) in _tags.indexed)
            PPChip(l, on: _p == i, onTap: () => setState(() => _p = i)),
        ],
      ),
      FTextField(
        label: const Text('Note'),
        hint: 'What did you notice?',
        minLines: 3,
        maxLines: 5,
      ),
      FButton(
        onPress: () {
          _close(context);
          showPPSnack(context, 'Note saved', action: null);
        },
        child: const Text('Save'),
      ),
    ],
  );
}

// ---------------------------------------------------------------- B07 Delete note

enum NoteDelete { device, everywhere }

Future<NoteDelete?> showDeleteNote(
  BuildContext context, {
  required String text,
  required bool synced,
}) => showPPSheet<NoteDelete>(
  context,
  builder: (c) => PPSheet(
    children: [
      StackedNotice(
        color: synced ? PP.teal : PP.sand,
        child: Row(
          children: [
            Icon(
              synced ? PPIcons.notebookPen : PPIcons.smartphone,
              size: 21,
              color: synced ? PP.lime : PP.ink,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: T(text, size: 14, color: synced ? PP.white : PP.ink),
            ),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(48, 4, 48, 0),
        child: PPHeading(
          'Delete this note?',
          size: 22,
          height: 1.14,
          align: TextAlign.center,
        ),
      ),
      if (synced) ...[
        Column(
          children: [
            SheetActions(
              left: FButton(
                variant: .outline,
                onPress: () => _close(c, NoteDelete.device),
                child: const Text('Only this phone'),
              ),
              right: FButton(
                variant: .destructive,
                onPress: () => _close(c, NoteDelete.everywhere),
                child: const Text('Everywhere'),
              ),
            ),
            const SizedBox(height: 10),
            FButton(onPress: () => _close(c), child: const Text('Keep it')),
          ],
        ),
      ] else ...[
        _note('There’s no other copy.'),
        SheetActions(
          left: FButton(
            variant: .destructive,
            onPress: () => _close(c, NoteDelete.everywhere),
            child: const Text('Delete'),
          ),
          right: FButton(
            onPress: () => _close(c),
            child: const Text('Keep it'),
          ),
        ),
      ],
    ],
  ),
);

// ---------------------------------------------------------------- B08 Edit profile

Future<void> showEditProfile(BuildContext context) => showPPSheet(
  context,
  builder: (c) => PPSheet(
    title: 'Edit profile',
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          PPIconBtn(
            PPIcons.camera,
            label: 'Take a photo',
            bg: PP.bone,
            bordered: false,
            onTap: () {},
          ),
          const SizedBox(width: 20),
          Container(
            width: 92,
            height: 92,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: PP.lime,
              shape: BoxShape.circle,
            ),
            child: PPHeading(userFirst[0], size: 31),
          ),
          const SizedBox(width: 20),
          PPIconBtn(
            PPIcons.images,
            label: 'Choose from gallery',
            bg: PP.bone,
            bordered: false,
            onTap: () {},
          ),
        ],
      ),
      FTextField(
        control: .managed(initial: TextEditingValue(text: userName)),
        label: const Text('Name'),
      ),
      FButton(onPress: () => _close(c), child: const Text('Save')),
    ],
  ),
);

// ---------------------------------------------------------------- B09 Reminder time

Future<TimeOfDay?> showReminderTime(BuildContext context, TimeOfDay initial) =>
    showPPSheet<TimeOfDay>(context, builder: (_) => _ReminderTime(initial));

class _ReminderTime extends StatefulWidget {
  const _ReminderTime(this.initial);
  final TimeOfDay initial;
  @override
  State<_ReminderTime> createState() => _ReminderTimeState();
}

class _ReminderTimeState extends State<_ReminderTime> {
  late int _h = widget.initial.hour, _m = widget.initial.minute;
  String _two(int n) => n.toString().padLeft(2, '0');

  Widget _spin(String value, String unit, VoidCallback up, VoidCallback down) =>
      Column(
        children: [
          PPIconBtn(
            PPIcons.chevronUp,
            label: '$unit later',
            bg: PP.bone,
            bordered: false,
            onTap: up,
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 104,
            child: T(
              value,
              size: 62,
              weight: FontWeight.w700,
              height: 1.1,
              align: TextAlign.center,
            ),
          ),
          const SizedBox(height: 8),
          PPIconBtn(
            PPIcons.chevronDown,
            label: '$unit earlier',
            bg: PP.bone,
            bordered: false,
            onTap: down,
          ),
        ],
      );

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'Remind me at',
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _spin(
            _two(_h),
            'Hour',
            () => setState(() => _h = (_h + 1) % 24),
            () => setState(() => _h = (_h + 23) % 24),
          ),
          const SizedBox(width: 6),
          const T(':', size: 54, weight: FontWeight.w700, color: PP.stone2),
          const SizedBox(width: 6),
          _spin(
            _two(_m),
            'Minutes',
            () => setState(() => _m = (_m + 15) % 60),
            () => setState(() => _m = (_m + 45) % 60),
          ),
        ],
      ),
      FButton(
        onPress: () => _close(context, TimeOfDay(hour: _h, minute: _m)),
        child: const Text('Save'),
      ),
    ],
  );
}

// ---------------------------------------------------------------- B10 New post

Future<void> showNewPost(BuildContext context) =>
    showPPSheet(context, builder: (_) => const _NewPost());

class _NewPost extends StatefulWidget {
  const _NewPost();
  @override
  State<_NewPost> createState() => _NewPostState();
}

class _NewPostState extends State<_NewPost> {
  int _c = 0;

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'New post',
    children: [
      ChipScroller(
        children: [
          for (final (i, l) in ['Tips', 'Showcase', 'Q&A', 'Local'].indexed)
            PPChip(l, on: _c == i, onTap: () => setState(() => _c = i)),
        ],
      ),
      FTextField(
        label: const Text('Post'),
        hint: 'A tip, a win, a question',
        minLines: 3,
        maxLines: 6,
      ),
      Row(
        children: [
          PPIconBtn(
            PPIcons.imagePlus,
            label: 'Add a photo',
            bg: PP.bone,
            bordered: false,
            size: 52,
            iconSize: 22,
            onTap: () {},
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FButton(
              onPress: () {
                _close(context);
                showPPSnack(context, 'Posted', action: null);
              },
              child: const Text('Post'),
            ),
          ),
        ],
      ),
    ],
  );
}

// ---------------------------------------------------------------- B11 Share post

Future<void> showSharePost(BuildContext context, Post post) => showPPSheet(
  context,
  builder: (c) => PPSheet(
    title: 'Share this post',
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: PP.bone,
          borderRadius: BorderRadius.circular(PP.radius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Avatar(post.initial, size: 44, bg: post.avatar),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  T(post.author, size: 14),
                  const SizedBox(height: 2),
                  T(post.text, size: 14),
                  const SizedBox(height: 7),
                  const T('[YOUR DOMAIN]/post/[ID]', size: 13, color: PP.teal),
                ],
              ),
            ),
          ],
        ),
      ),
      FButton(
        onPress: () {
          _close(c);
          showPPSnack(c, 'Link copied', action: null);
        },
        prefix: Icon(PPIcons.link2),
        child: const Text('Copy link'),
      ),
    ],
  ),
);

// ---------------------------------------------------------------- B13 Choose city

Future<String?> showChooseCity(BuildContext context, String current) =>
    showPPSheet<String>(context, builder: (_) => _ChooseCity(current));

class _ChooseCity extends StatefulWidget {
  const _ChooseCity(this.current);
  final String current;
  @override
  State<_ChooseCity> createState() => _ChooseCityState();
}

class _ChooseCityState extends State<_ChooseCity> {
  static const _cities = [
    'Addis Ababa',
    'Adama',
    'Bahir Dar',
    'Hawassa',
    'Mekelle',
  ];
  late String _c = widget.current;
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final shown = _cities
        .where((c) => c.toLowerCase().contains(_q.toLowerCase()))
        .toList();
    return PPSheet(
      title: 'Your city',
      children: [
        FTextField(
          control: .managed(onChange: (v) => setState(() => _q = v.text)),
          label: const Text('City'),
          hint: 'Type a city',
        ),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.all(12),
            child: T('No matching city', size: 14, color: PP.mute),
          )
        else
          FSelectTileGroup<String>(
            control: .managedRadio(
              initial: _c,
              onChange: (v) => setState(() => _c = v.first),
            ),
            children: [
              for (final c in shown) FSelectTile(title: Text(c), value: c),
            ],
          ),
        FButton(
          onPress: () => _close(context, _c),
          child: const Text('Use this city'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- B12 Edit plant

Future<void> showEditPlant(BuildContext context, Plant plant) =>
    showPPSheet(context, builder: (_) => _EditPlant(plant));

class _EditPlant extends StatefulWidget {
  const _EditPlant(this.plant);
  final Plant plant;
  @override
  State<_EditPlant> createState() => _EditPlantState();
}

class _EditPlantState extends State<_EditPlant> {
  static const _rooms = ['Living room', 'Bedroom', 'Kitchen', 'Bathroom'];
  late int _r = _rooms.indexOf(widget.plant.room).clamp(0, 3);
  late int _d = widget.plant.waterDays;

  @override
  Widget build(BuildContext context) => PPSheet(
    title: 'Edit plant',
    children: [
      FTextField(
        control: .managed(initial: TextEditingValue(text: widget.plant.name)),
        label: const Text('Nickname'),
      ),
      FieldGroup(
        'Room',
        child: ChipScroller(
          children: [
            for (final (i, l) in _rooms.indexed)
              PPChip(l, on: _r == i, onTap: () => setState(() => _r = i)),
          ],
        ),
      ),
      FieldGroup(
        'Water every',
        child: Row(
          children: [
            PPIconBtn(
              PPIcons.minus,
              label: 'One day less',
              bg: PP.bone,
              bordered: false,
              onTap: () => setState(() => _d = (_d - 1).clamp(2, 60)),
            ),
            Expanded(
              child: PPHeading('$_d days', size: 21, align: TextAlign.center),
            ),
            PPIconBtn(
              PPIcons.plus,
              label: 'One day more',
              bg: PP.bone,
              bordered: false,
              onTap: () => setState(() => _d = (_d + 1).clamp(2, 60)),
            ),
          ],
        ),
      ),
      FButton(onPress: () => _close(context), child: const Text('Save')),
    ],
  );
}

// ---------------------------------------------------------------- B14 Report

/// Report a community post (with block) or a Plant doctor answer.
Future<void> showReport(BuildContext context, {String? author}) =>
    showPPSheet(context, builder: (_) => _Report(author: author));

class _Report extends StatefulWidget {
  const _Report({this.author});
  final String? author;
  @override
  State<_Report> createState() => _ReportState();
}

class _ReportState extends State<_Report> {
  int _r = 0;
  int _step = 0; // 0 asking, 1 sent, 2 blocked

  bool get _post => widget.author != null;
  String get _first => widget.author?.split(' ').first ?? '';

  @override
  Widget build(BuildContext context) {
    if (_step > 0) {
      return PPSheet(
        children: [
          const SuccessBadge(),
          Padding(
            padding: const EdgeInsets.fromLTRB(48, 4, 48, 0),
            child: PPHeading(
              _step == 1 ? 'Report received' : '$_first is blocked',
              size: 22,
              height: 1.14,
              align: TextAlign.center,
            ),
          ),
          _note(
            _step == 1
                ? 'Thanks. We’ll review it.'
                : 'Undo it any time in Profile.',
          ),
          FButton(onPress: () => _close(context), child: const Text('Done')),
        ],
      );
    }
    final reasons = _post
        ? [
            'Spam or selling',
            'Harassment or hate',
            'Harmful plant advice',
            'Something else',
          ]
        : [
            'Wrong about my plant',
            'Could cause harm',
            'Offensive',
            'Something else',
          ];
    return PPSheet(
      title: _post ? 'Report this post' : 'What’s wrong?',
      children: [
        FSelectTileGroup<int>(
          control: .managedRadio(
            initial: _r,
            onChange: (v) => setState(() => _r = v.first),
          ),
          children: [
            for (final (i, l) in reasons.indexed)
              FSelectTile(title: Text(l), value: i),
          ],
        ),
        if (_post) ...[
          SheetActions(
            left: FButton(
              variant: .outline,
              onPress: () => setState(() => _step = 2),
              child: Text('Block $_first'),
            ),
            right: FButton(
              onPress: () => setState(() => _step = 1),
              child: const Text('Send'),
            ),
          ),
          _note('Blocking hides everything $_first posts.', top: -6),
        ] else
          FButton(
            onPress: () => setState(() => _step = 1),
            child: const Text('Send'),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- B15 Allow reminders

Future<bool?> showAllowReminders(BuildContext context, Plant plant) =>
    showPPSheet<bool>(
      context,
      builder: (c) => PPSheet(
        children: [
          StackedNotice(
            width: 262,
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: PP.card,
                    borderRadius: BorderRadius.circular(PP.radius),
                  ),
                  padding: const EdgeInsets.all(5),
                  child: Image.asset(PPImg.logo, height: 34),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      T('Water ${plant.name}', color: PP.white),
                      const T(
                        'Due today at 8:00',
                        size: 14,
                        color: PP.white,
                        height: 1.3,
                      ),
                    ],
                  ),
                ),
                const Icon(PPIcons.bellRing, size: 21, color: PP.lime),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(48, 4, 48, 0),
            child: PPHeading(
              'Want a nudge when it’s thirsty?',
              size: 22,
              height: 1.14,
              align: TextAlign.center,
            ),
          ),
          _note('Change this any time in Profile.'),
          SheetActions(
            left: FButton(
              variant: .outline,
              onPress: () => _close(c, false),
              child: const Text('Not now'),
            ),
            right: FButton(
              onPress: () => _close(c, true),
              child: const Text('Allow'),
            ),
          ),
        ],
      ),
    );

// ---------------------------------------------------------------- B16 Log out

Future<bool?> showLogOut(BuildContext context) => showPPSheet<bool>(
  context,
  builder: (c) => PPSheet(
    children: [
      const StackedNotice(
        color: PP.sand,
        child: Row(
          children: [
            Icon(PPIcons.smartphone, size: 21, color: PP.ink),
            SizedBox(width: 12),
            Expanded(child: T('2 notes not synced', size: 14)),
          ],
        ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(48, 4, 48, 0),
        child: PPHeading(
          'Log out?',
          size: 22,
          height: 1.14,
          align: TextAlign.center,
        ),
      ),
      _note('Sync first, or you may lose them.'),
      SheetActions(
        left: FButton(
          variant: .outline,
          onPress: () => _close(c, true),
          child: const Text('Log out'),
        ),
        right: FButton(
          onPress: () => _close(c, false),
          child: const Text('Sync first'),
        ),
      ),
    ],
  ),
);
