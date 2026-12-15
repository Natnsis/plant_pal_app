import 'package:flutter/material.dart';

import 'screens/account_screens.dart';
import 'screens/auth_screens.dart';
import 'screens/catalog_screen.dart';
import 'screens/community_screens.dart';
import 'screens/garden_screens.dart';
import 'screens/onboarding_screens.dart';
import 'screens/plant_detail_screen.dart';
import 'screens/plant_doctor_screen.dart';
import 'screens/root_shell.dart';
import 'screens/scan_result_screen.dart';
import 'screens/scan_screen.dart';
import 'widgets/bottom_nav.dart';

/// Route names. Arguments, where a screen takes them, are noted.
class R {
  R._();

  static const splash = '/';
  static const welcome = '/welcome';
  static const onboarding = '/onboarding'; // int start page
  static const signUpStart = '/sign-up';
  static const signUp = '/sign-up/email';
  static const signUpVerify = '/sign-up/verify';
  static const login = '/login'; // bool failed
  static const forgot = '/forgot';
  static const forgotSent = '/forgot/sent';

  static const home = '/home'; // HomeArgs
  static const search = '/search'; // String query
  static const notifications = '/notifications'; // bool empty
  static const gardenHealth = '/garden-health'; // bool empty
  static const weather = '/weather';
  static const careSchedule = '/schedule'; // bool empty
  static const plantDetail = '/plant'; // String id, or PlantDetailArgs

  static const scan = '/scan'; // ScanArgs
  static const scanResult = '/scan/result';
  static const plantDoctor = '/doctor'; // PlantDoctorArgs

  static const communityPost = '/post'; // bool gone
  static const help = '/help';
  static const privacy = '/privacy';
  static const deleteAccount = '/account/delete';
  static const accountDeleted = '/account/deleted';
  static const blockedPeople = '/blocked';

  static const catalog = '/catalog';
}

enum HomeState { normal, empty, loading, slow, offline, caughtUp }

enum PlantsState { normal, empty, error }

class HomeArgs {
  const HomeArgs({
    this.tab = NavTab.home,
    this.home = HomeState.normal,
    this.feed = false,
    this.feedEmpty = false,
    this.plants = PlantsState.normal,
    this.diaryEmpty = false,
    this.alertsOff = false,
    bool empty = false,
  }) : _empty = empty; // ignore: prefer_initializing_formals

  final NavTab tab;
  final HomeState home;
  final bool feed;
  final bool feedEmpty;
  final PlantsState plants;
  final bool diaryEmpty;
  final bool alertsOff;
  final bool _empty;

  /// A brand-new account: no plants anywhere.
  HomeState get homeState => _empty ? HomeState.empty : home;
  PlantsState get plantsState => _empty ? PlantsState.empty : plants;
  bool get diaryIsEmpty => _empty || diaryEmpty;
}

class PlantDoctorArgs {
  const PlantDoctorArgs({this.noSession = false, this.detailsOpen = false});
  final bool noSession;
  final bool detailsOpen;
}

class PlantDetailArgs {
  const PlantDetailArgs(this.id, {this.tab = 0});
  final String id;
  final int tab;
}

Route<dynamic> onGenerateRoute(RouteSettings s) {
  final a = s.arguments;
  Widget page;
  switch (s.name) {
    case R.splash:
      page = const SplashScreen();
    case R.welcome:
      page = const WelcomeScreen();
    case R.onboarding:
      page = OnboardingScreen(initialPage: a is int ? a : 0);
    case R.signUpStart:
      page = const SignUpStartScreen();
    case R.signUp:
      page = const SignUpScreen();
    case R.signUpVerify:
      page = const SignUpVerifyScreen();
    case R.login:
      page = LoginScreen(failed: a == true);
    case R.forgot:
      page = const ForgotPasswordScreen();
    case R.forgotSent:
      page = const ForgotSentScreen();
    case R.home:
      page = RootShell(args: a is HomeArgs ? a : const HomeArgs());
    case R.search:
      page = SearchScreen(initialQuery: a is String ? a : '');
    case R.notifications:
      page = NotificationsScreen(empty: a == true);
    case R.gardenHealth:
      page = GardenHealthScreen(empty: a == true);
    case R.weather:
      page = const WeatherScreen();
    case R.careSchedule:
      page = CareScheduleScreen(empty: a == true);
    case R.plantDetail:
      final args = a is PlantDetailArgs
          ? a
          : PlantDetailArgs(a is String ? a : 'monstera');
      page = PlantDetailScreen(plantId: args.id, initialTab: args.tab);
    case R.scan:
      page = ScanScreen(args: a is ScanArgs ? a : const ScanArgs());
    case R.scanResult:
      page = const ScanResultScreen();
    case R.plantDoctor:
      final args = a is PlantDoctorArgs ? a : const PlantDoctorArgs();
      page = PlantDoctorScreen(
        noSession: args.noSession,
        detailsOpen: args.detailsOpen,
      );
    case R.communityPost:
      page = CommunityPostScreen(gone: a == true);
    case R.help:
      page = const HelpScreen();
    case R.privacy:
      page = const PrivacyScreen();
    case R.deleteAccount:
      page = const DeleteAccountScreen();
    case R.accountDeleted:
      page = const AccountDeletedScreen();
    case R.blockedPeople:
      page = const BlockedPeopleScreen();
    case R.catalog:
      page = const CatalogScreen();
    default:
      page = const WelcomeScreen();
  }
  if (s.name == R.scan) {
    return PageRouteBuilder(
      settings: s,
      transitionDuration: const Duration(milliseconds: 280),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, anim, _, child) => FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween(
            begin: 1.04,
            end: 1.0,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: child,
        ),
      ),
    );
  }
  return MaterialPageRoute(settings: s, builder: (_) => page);
}
