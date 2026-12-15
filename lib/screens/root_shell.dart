import 'package:flutter/material.dart';

import '../routes.dart';
import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'tabs.dart';

/// Main app frame: the four tabs behind the floating bottom nav.
class RootShell extends StatefulWidget {
  const RootShell({super.key, this.args = const HomeArgs()});
  final HomeArgs args;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  late NavTab _tab = widget.args.tab;

  void _go(NavTab t) => setState(() => _tab = t);

  @override
  Widget build(BuildContext context) {
    final a = widget.args;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _tab.index,
            children: [
              HomeScreen(
                state: a.homeState,
                feed: a.feed,
                feedEmpty: a.feedEmpty,
                onTab: _go,
              ),
              PlantsTab(state: a.plantsState),
              DiaryTab(empty: a.diaryIsEmpty),
              ProfileTab(alertsOff: a.alertsOff),
            ],
          ),
          const Positioned(left: 0, right: 0, bottom: 0, child: NavFade()),
          Positioned(
            left: 14,
            right: 14,
            bottom: 14 + bottom,
            child: PPBottomNav(
              current: _tab,
              onTab: _go,
              onScan: () => Navigator.of(context).pushNamed(R.scan),
            ),
          ),
        ],
      ),
    );
  }
}
