import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/tokens.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/pp.dart';
import 'scan_screen.dart';
import 'sheets.dart';

/// Every artboard state from the design, one tap away. Start the app with
/// `--dart-define=CATALOG=true` to land here.
class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void go(String route, [Object? args]) =>
        Navigator.of(context).pushNamed(route, arguments: args);
    final monstera = plantById('monstera');

    final groups = <(String, List<(String, VoidCallback)>)>[
      (
        'Start',
        [
          ('Splash', () => go(R.splash)),
          ('Welcome', () => go(R.welcome)),
          for (var i = 0; i < 4; i++)
            ('Onboarding ${i + 1}', () => go(R.onboarding, i)),
          ('Sign up, choose how', () => go(R.signUpStart)),
          ('Sign up', () => go(R.signUp)),
          ('Sign up, enter code', () => go(R.signUpVerify)),
          ('Log in', () => go(R.login)),
          ('Log in, failed', () => go(R.login, true)),
          ('Forgot password', () => go(R.forgot)),
          ('Reset link sent', () => go(R.forgotSent)),
        ],
      ),
      (
        'Home',
        [
          ('Home', () => go(R.home)),
          ('Home, empty', () => go(R.home, const HomeArgs(empty: true))),
          (
            'Home, loading',
            () => go(R.home, const HomeArgs(home: HomeState.loading)),
          ),
          (
            'Home, slow',
            () => go(R.home, const HomeArgs(home: HomeState.slow)),
          ),
          (
            'Home, offline',
            () => go(R.home, const HomeArgs(home: HomeState.offline)),
          ),
          (
            'Home, caught up',
            () => go(R.home, const HomeArgs(home: HomeState.caughtUp)),
          ),
          ('Community feed', () => go(R.home, const HomeArgs(feed: true))),
          (
            'Community, empty',
            () => go(R.home, const HomeArgs(feed: true, feedEmpty: true)),
          ),
          ('Search', () => go(R.search, 'bed')),
          ('Search, no match', () => go(R.search, 'cactus')),
          ('Notifications', () => go(R.notifications)),
          ('Notifications, empty', () => go(R.notifications, true)),
          ('Garden health', () => go(R.gardenHealth)),
          ('Garden health, empty', () => go(R.gardenHealth, true)),
          ('Weather', () => go(R.weather)),
          ('Schedule', () => go(R.careSchedule)),
          ('Schedule, empty', () => go(R.careSchedule, true)),
        ],
      ),
      (
        'Plants',
        [
          ('Plants', () => go(R.home, const HomeArgs(tab: NavTab.plants))),
          (
            'Plants, empty',
            () => go(
              R.home,
              const HomeArgs(tab: NavTab.plants, plants: PlantsState.empty),
            ),
          ),
          (
            'Plants, error',
            () => go(
              R.home,
              const HomeArgs(tab: NavTab.plants, plants: PlantsState.error),
            ),
          ),
          ('Plant detail', () => go(R.plantDetail, 'monstera')),
          (
            'Plant detail, info',
            () => go(R.plantDetail, const PlantDetailArgs('monstera', tab: 3)),
          ),
        ],
      ),
      (
        'Scan',
        [
          for (final s in ScanState.values)
            ('Scan, ${s.name}', () => go(R.scan, ScanArgs(state: s))),
          (
            'Scan, diagnose',
            () => go(R.scan, const ScanArgs(mode: ScanMode.diagnose)),
          ),
          ('Scan result', () => go(R.scanResult)),
          ('Plant doctor', () => go(R.plantDoctor)),
          (
            'Plant doctor, details',
            () => go(R.plantDoctor, const PlantDoctorArgs(detailsOpen: true)),
          ),
          (
            'Plant doctor, no session',
            () => go(R.plantDoctor, const PlantDoctorArgs(noSession: true)),
          ),
        ],
      ),
      (
        'Diary & community',
        [
          ('Diary', () => go(R.home, const HomeArgs(tab: NavTab.diary))),
          (
            'Diary, empty',
            () =>
                go(R.home, const HomeArgs(tab: NavTab.diary, diaryEmpty: true)),
          ),
          ('Community post', () => go(R.communityPost)),
          ('Post gone', () => go(R.communityPost, true)),
        ],
      ),
      (
        'Profile',
        [
          ('Profile', () => go(R.home, const HomeArgs(tab: NavTab.profile))),
          (
            'Profile, alerts off',
            () => go(
              R.home,
              const HomeArgs(tab: NavTab.profile, alertsOff: true),
            ),
          ),
          ('Help', () => go(R.help)),
          ('Privacy', () => go(R.privacy)),
          ('Delete account', () => go(R.deleteAccount)),
          ('Account deleted', () => go(R.accountDeleted)),
          ('Blocked people', () => go(R.blockedPeople)),
        ],
      ),
      (
        'Sheets',
        [
          ('Log care', () => showLogCare(context, monstera)),
          ('Log growth', () => showLogGrowth(context)),
          ('Change photo', () => showChangePhoto(context, monstera)),
          ('Delete plant', () => showDeletePlant(context, monstera)),
          ('Edit plant', () => showEditPlant(context, monstera)),
          ('Add reminder', () => showAddReminder(context)),
          (
            'Add reminder, no plants',
            () => showAddReminder(context, noPlants: true),
          ),
          (
            'Reminder time',
            () =>
                showReminderTime(context, const TimeOfDay(hour: 8, minute: 0)),
          ),
          ('Allow reminders', () => showAllowReminders(context, monstera)),
          ('New note', () => showNewNote(context)),
          (
            'Delete note',
            () => showDeleteNote(
              context,
              text: 'New leaf at the top',
              synced: true,
            ),
          ),
          (
            'Delete note, on device',
            () => showDeleteNote(
              context,
              text: 'Leaf edges look crisp',
              synced: false,
            ),
          ),
          ('Edit profile', () => showEditProfile(context)),
          ('Choose city', () => showChooseCity(context, userCity)),
          ('Log out', () => showLogOut(context)),
          ('New post', () => showNewPost(context)),
          ('Share post', () => showSharePost(context, posts[0])),
          ('Report post', () => showReport(context, author: 'Dawit Alemu')),
          ('Report answer', () => showReport(context)),
        ],
      ),
    ];

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topGap(context, 24), 16, 32),
        children: [
          const PPHeading('PlantPal screens', size: 26),
          const SizedBox(height: 4),
          const T(
            'Every state from the design, with mock data.',
            size: 14,
            color: PP.mute,
          ),
          for (final (title, items) in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 22, 4, 10),
              child: PPHeading(title, size: 17),
            ),
            FTileGroup(
              children: [
                for (final (label, onTap) in items)
                  FTile(
                    title: Text(label),
                    suffix: const Icon(PPIcons.chevronRight),
                    onPress: onTap,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
