import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/pp.dart';

// ---------------------------------------------------------------- S19 Help

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  static const _faq = [
    (
      'Getting started',
      'Tap Scan and photograph the whole plant. Saving it sets up its care. You get 3 identifications and 5 diagnoses a day.',
    ),
    (
      'Daily care',
      'Home shows what’s due. Tap Done, and the next plant comes up.',
    ),
    ('The plant page', 'Care, Growth, Journal and Info, all in one place.'),
    (
      'Watering',
      'Feel the soil first. Water when the top few centimetres are dry.',
    ),
    ('Light', 'Bright, indirect light suits most house plants.'),
    ('Troubleshooting', 'Yellow leaves or spots? Scan in Diagnose mode.'),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PPHeader('Help'),
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              16,
              2,
              16,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              Tap(
                onTap: () => Navigator.of(context).pushNamed(R.scan),
                child: Container(
                  height: 128,
                  decoration: BoxDecoration(
                    color: PP.lime,
                    borderRadius: BorderRadius.circular(PP.radiusLg),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        right: 20,
                        bottom: -40,
                        height: 172,
                        child: Image.asset(PPImg.snake, height: 172),
                      ),
                      const Positioned(
                        left: 18,
                        top: 18,
                        width: 170,
                        child: PPHeading('Scan your first plant', size: 19),
                      ),
                      const Positioned(
                        left: 16,
                        bottom: 14,
                        child: IconTile(
                          PPIcons.scanLine,
                          size: 40,
                          iconSize: 19,
                          bg: PP.ink,
                          fg: PP.lime,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              FCard(
                style: const .delta(
                  padding: .value(EdgeInsets.symmetric(horizontal: 16)),
                ),
                child: FAccordion(
                  children: [
                    for (final (i, (q, a)) in _faq.indexed)
                      FAccordionItem(
                        title: Text(q),
                        initiallyExpanded: i == 0,
                        child: Text(a),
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

// ---------------------------------------------------------------- S20 Privacy

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Widget section(
      String title,
      List<(IconData, String)> rows, {
      Color color = PP.teal,
    }) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 10),
          child: PPHeading(title, size: 17),
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: cardDeco(),
          child: Column(
            children: [
              for (final (icon, text) in rows)
                Container(
                  constraints: const BoxConstraints(minHeight: 46),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: color),
                      const SizedBox(width: 13),
                      Expanded(child: T(text)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );

    return Scaffold(
      body: Column(
        children: [
          PPHeader('Privacy'),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                16,
                0,
                16,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                section('We keep', const [
                  (PPIcons.userRound, 'Name, email, photo, city'),
                  (PPIcons.sprout, 'Plants, care and scans'),
                  (PPIcons.bookOpen, 'Synced notes and posts'),
                ]),
                const SizedBox(height: 6),
                section('We never', const [
                  (PPIcons.mapPinOff, 'Track your location'),
                  (PPIcons.imageOff, 'Open your gallery alone'),
                  (PPIcons.megaphoneOff, '[CONFIRM: no ads, no selling data]'),
                ], color: PP.danger2),
                const SizedBox(height: 6),
                section('You control', const [
                  (PPIcons.smartphone, 'Notes that stay on this phone'),
                  (PPIcons.trash, 'Deleting any plant, note or post'),
                ]),
                const SizedBox(height: 6),
                section('Where it lives', const [
                  (PPIcons.server, 'Your phone and [SERVER LOCATION]'),
                  (
                    PPIcons.scanLine,
                    'Scans go to [AI SERVICE], which [KEEPS / DOES NOT KEEP] them',
                  ),
                ]),
                const SizedBox(height: 18),
                FButton(
                  variant: .destructive,
                  size: .sm,
                  onPress: () =>
                      Navigator.of(context).pushNamed(R.deleteAccount),
                  prefix: Icon(PPIcons.trash),
                  child: const Text('Delete account'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S21 Delete account

class DeleteAccountScreen extends StatelessWidget {
  const DeleteAccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const thumbs = [
      (PPImg.monstera, PP.mint, -.5),
      (PPImg.pothos, PP.mint, -.72),
      (PPImg.bird, PP.mint, -.88),
      (PPImg.snake, PP.sand, .1),
      (PPImg.monsteraTall, PP.sand, -.88),
    ];
    return Scaffold(
      body: Column(
        children: [
          PPHeader('Delete account'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                StackedNotice(
                  color: PP.mint,
                  child: SizedBox(
                    height: 46,
                    child: Stack(
                      children: [
                        for (final (i, (img, bg, y)) in thumbs.indexed)
                          Positioned(
                            left: i * 28.0,
                            child: PlantThumb(
                              img,
                              size: 46,
                              color: bg,
                              alignY: y,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const PPHeading(
                  'This can’t be undone',
                  size: 22,
                  align: TextAlign.center,
                ),
                const SizedBox(height: 18),
                const Row(
                  children: [
                    Expanded(
                      child: StatColumn(
                        PPIcons.sprout,
                        '5',
                        'plants',
                        iconSize: 27,
                        gap: 7,
                      ),
                    ),
                    Expanded(
                      child: StatColumn(
                        PPIcons.bookOpen,
                        '7',
                        'entries',
                        iconSize: 27,
                        gap: 7,
                      ),
                    ),
                    Expanded(
                      child: StatColumn(
                        PPIcons.users,
                        'All',
                        'posts',
                        iconSize: 27,
                        gap: 7,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const T(
                  'Finished within [N] days. We keep [WHAT AND WHY].',
                  size: 14,
                  color: PP.mute,
                  align: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FTextField.password(label: const Text('Your password')),
                const SizedBox(height: 10),
                Center(
                  child: PPLink('Use Google instead', size: 14, onTap: () {}),
                ),
              ],
            ),
          ),
          PPBottomBar(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
            child: Row(
              children: [
                Expanded(
                  child: FButton(
                    variant: .destructive,
                    size: .sm,
                    onPress: () => Navigator.of(
                      context,
                    ).pushNamedAndRemoveUntil(R.accountDeleted, (_) => false),
                    child: const Text('Delete'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FButton(
                    size: .sm,
                    onPress: () => Navigator.of(
                      context,
                    ).popUntil((r) => r.settings.name == R.home || r.isFirst),
                    child: const Text('Keep it'),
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

class AccountDeletedScreen extends StatelessWidget {
  const AccountDeletedScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        topGap(context, 28),
        16,
        18 + MediaQuery.paddingOf(context).bottom,
      ),
      child: StagePanel(
        title: 'Account deleted',
        subtitle: 'Thanks for growing with us.',
        image: PPImg.bird,
        imageHeight: 500,
        imageBottom: 62,
        action: PPTilePill(
          'Back to start',
          icon: PPIcons.check,
          onTap: () =>
              Navigator.of(context)
                  .pushNamedAndRemoveUntil(R.welcome, (_) => false),
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- Blocked people

class BlockedPeopleScreen extends StatefulWidget {
  const BlockedPeopleScreen({super.key});
  @override
  State<BlockedPeopleScreen> createState() => _BlockedPeopleScreenState();
}

class _BlockedPeopleScreenState extends State<BlockedPeopleScreen> {
  bool _blocked = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PPHeader('Blocked people'),
        Expanded(
          child: _blocked
              ? ListView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: cardDeco(),
                      child: Row(
                        children: [
                          const Avatar('B', size: 44, bg: PP.mint),
                          const SizedBox(width: 12),
                          const Expanded(child: T('Biruk Girma')),
                          FButton(
                            variant: .outline,
                            size: .xs,
                            mainAxisSize: .min,
                            onPress: () {
                              setState(() => _blocked = false);
                              showPPSnack(context, 'Biruk Girma unblocked');
                            },
                            child: const Text('Unblock'),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : const Padding(
                  padding: EdgeInsets.fromLTRB(28, 170, 28, 0),
                  child: Column(
                    children: [
                      IconTile(
                        PPIcons.users,
                        size: 88,
                        iconSize: 37,
                        bg: PP.card,
                        fg: PP.teal,
                      ),
                      SizedBox(height: 16),
                      PPHeading('No one blocked', size: 22),
                    ],
                  ),
                ),
        ),
      ],
    ),
  );
}
