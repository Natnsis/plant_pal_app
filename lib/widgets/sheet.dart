import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';
import '../theme/tokens.dart';
import 'pp.dart';

/// Bottom sheet via forui's [showFSheet] (drag to dismiss, blurred scrim from
/// theme/styles/modal_sheet_style.dart). The card floats 12px from the edges.
Future<V?> showPPSheet<V>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) => showFSheet<V>(
  context: context,
  side: .btt,
  mainAxisMaxRatio: null,
  barrierDismissible: dismissible,
  draggable: dismissible,
  builder: (context) => Padding(
    padding: EdgeInsets.fromLTRB(
      12,
      12 + MediaQuery.paddingOf(context).top,
      12,
      14 + MediaQuery.paddingOf(context).bottom,
    ),
    child: Builder(builder: builder),
  ),
);

/// The sheet card body. [children] are laid out in a column with 18px gaps.
class PPSheet extends StatelessWidget {
  const PPSheet({
    super.key,
    this.title,
    required this.children,
    this.showClose = true,
    this.gap = 18,
    this.padding = const EdgeInsets.fromLTRB(20, 26, 20, 20),
    this.scroll = false,
  });

  final String? title;
  final List<Widget> children;
  final bool showClose;
  final double gap;
  final EdgeInsets padding;
  final bool scroll;

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[
      if (title != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(48, 4, 48, 0),
          child: PPHeading(
            title!,
            size: 22,
            height: 1.14,
            align: TextAlign.center,
          ),
        ),
      ...children,
    ];
    Widget col = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) SizedBox(height: gap),
          items[i],
        ],
      ],
    );
    if (scroll) col = SingleChildScrollView(child: col);
    return Container(
      decoration: BoxDecoration(
        color: PP.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x4D121C10),
            blurRadius: 50,
            offset: Offset(0, 24),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(padding: padding, child: col),
          if (showClose)
            Positioned(
              top: 12,
              right: 12,
              child: PPIconBtn(
                PPIcons.xBold,
                label: 'Close',
                bg: PP.bone,
                bordered: false,
                size: 44,
                iconSize: 18,
                onTap: () => Navigator.of(context).maybePop(),
              ),
            ),
        ],
      ),
    );
  }
}

/// Two buttons side by side, as at the bottom of most sheets.
class SheetActions extends StatelessWidget {
  const SheetActions({super.key, required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: left),
      const SizedBox(width: 10),
      Expanded(child: right),
    ],
  );
}
