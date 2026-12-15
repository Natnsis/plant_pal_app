import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../theme/tokens.dart';
import 'pp.dart';
import 'shapes.dart';

/// Selectable chip (filters, rooms, tasks): ink when on, outlined when off.
class PPChip extends StatelessWidget {
  const PPChip(
    this.label, {
    super.key,
    required this.on,
    this.onTap,
    this.icon,
    this.dense = false,
  });
  final String label;
  final bool on;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Tighter side padding, for several chips sharing one row.
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final fg = on ? PP.white : PP.ink;
    return FButton(
      onPress: onTap,
      selected: on,
      mainAxisSize: MainAxisSize.min,
      style: ppButtonStyle(
        on ? PP.ink : Colors.transparent,
        border: on ? null : PP.stone2,
        constraints: const BoxConstraints(minHeight: 44),
        padding: EdgeInsets.symmetric(horizontal: dense ? 6 : 16),
      ),
      prefix: icon == null ? null : Icon(icon, size: 17, color: fg),
      child: T(label, size: 14, color: fg, height: 1.2, maxLines: 1),
    );
  }
}

/// Horizontally scrolling chip row that bleeds to the sheet edges.
class ChipScroller extends StatelessWidget {
  const ChipScroller({
    super.key,
    required this.children,
    this.bleed = 20,
    this.gap = 8,
  });
  final List<Widget> children;
  final double bleed;
  final double gap;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          children[i],
        ],
        SizedBox(width: bleed),
      ],
    ),
  );
}

/// Group label + content, as used in sheets ("Room", "Task", "When").
class FieldGroup extends StatelessWidget {
  const FieldGroup(this.label, {super.key, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      T(label, size: 14, color: PP.mute),
      const SizedBox(height: 9),
      child,
    ],
  );
}

/// 84px lime tile with a tick, for "done" sheet states.
class SuccessBadge extends StatelessWidget {
  const SuccessBadge({super.key, this.icon = PPIcons.checkBold});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: PP.lime,
        borderRadius: BorderRadius.circular(PP.radiusLg),
      ),
      child: Icon(icon, size: 36, color: PP.ink),
    ),
  );
}

/// A front notice card with two ghost cards peeking above it.
class StackedNotice extends StatelessWidget {
  const StackedNotice({
    super.key,
    required this.child,
    this.width = 236,
    this.color = PP.teal,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  });
  final Widget child;
  final double width;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 6),
      child: SizedBox(
        width: width,
        child: Stack(
          children: [
            Positioned(
              left: 30,
              right: 30,
              top: 0,
              height: 44,
              child: DecoratedBox(decoration: cardDeco()),
            ),
            Positioned(
              left: 15,
              right: 15,
              top: 11,
              height: 40,
              child: DecoratedBox(decoration: cardDeco(color: PP.paper)),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 22),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(PP.radius),
                ),
                child: child,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Icon over a value and caption ("7 / days", "Care plan / and reminders").
class StatColumn extends StatelessWidget {
  const StatColumn(
    this.icon,
    this.value,
    this.caption, {
    super.key,
    this.iconSize = 29,
    this.gap = 8,
    this.iconColor = PP.teal,
    this.valueColor = PP.ink,
  });
  final IconData icon;
  final String value;
  final String caption;
  final double iconSize;
  final double gap;
  final Color iconColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: iconSize, color: iconColor),
      SizedBox(height: gap),
      T(
        value,
        size: 15,
        weight: FontWeight.w500,
        height: 1.2,
        color: valueColor,
        align: TextAlign.center,
      ),
      T(
        caption,
        size: 13,
        color: PP.mute,
        height: 1.3,
        align: TextAlign.center,
      ),
    ],
  );
}

/// Mint tile showing a plant cut-out (sheet headers, small previews).
class PlantTile extends StatelessWidget {
  const PlantTile(
    this.asset, {
    super.key,
    this.width = 190,
    this.height = 160,
    this.imageHeight = 140,
    this.color = PP.mint,
    this.bottom = 8,
  });
  final String asset;
  final double width;
  final double height;
  final double imageHeight;
  final Color color;
  final double bottom;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(PP.radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: bottom,
            height: imageHeight,
            child: PlantImg(asset, height: imageHeight),
          ),
        ],
      ),
    ),
  );
}

/// Square thumbnail crop of a plant image (avatars in lists, pickers).
class PlantThumb extends StatelessWidget {
  const PlantThumb(
    this.asset, {
    super.key,
    this.size = 48,
    this.color = PP.mint,
    this.alignY = -.5,
    this.radius = PP.radius,
  });
  final String asset;
  final double size;
  final Color color;
  final double alignY;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset(
      asset,
      fit: BoxFit.cover,
      alignment: Alignment(0, alignY),
    ),
  );
}

/// Large mint "stage" for empty, error and done states: title at the top,
/// a plant in the middle and a dark call to action at the bottom.
class StagePanel extends StatelessWidget {
  const StagePanel({
    super.key,
    required this.title,
    required this.image,
    this.subtitle,
    this.imageHeight = 230,
    this.imageBottom = 104,
    this.action,
    this.grey = false,
    this.color = PP.mint,
  });

  final String title;
  final String? subtitle;
  final String image;
  final double imageHeight;
  final double imageBottom;
  final Widget? action;
  final bool grey;
  final Color color;

  @override
  Widget build(BuildContext context) {
    Widget img = PlantImg(image, height: imageHeight);
    if (grey) {
      img = Opacity(
        opacity: .42,
        child: ColorFiltered(
          colorFilter: const ColorFilter.matrix([
            .2126, .7152, .0722, 0, 0, //
            .2126, .7152, .0722, 0, 0,
            .2126, .7152, .0722, 0, 0,
            0, 0, 0, 1, 0,
          ]),
          child: img,
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(PP.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, c) {
          // Shrink the plant on short screens so it never covers the title.
          final room = c.maxHeight - imageBottom - 90;
          final h = room < imageHeight
              ? room.clamp(80.0, imageHeight)
              : imageHeight;
          return Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: imageBottom,
                height: h,
                child: Center(
                  child: SizedBox(height: h, child: img),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                top: 26,
                child: Column(
                  children: [
                    PPHeading(title, size: 26, align: TextAlign.center),
                    if (subtitle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: T(
                          subtitle!,
                          size: 14,
                          color: PP.mute,
                          height: 1.35,
                          align: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
              if (action != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 20,
                  child: Center(child: action),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// [StagePanel] under a pair of folder tabs, as on the empty tab screens.
class TabbedStage extends StatelessWidget {
  const TabbedStage({super.key, required this.child});
  final StagePanel child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned(
        left: 0,
        right: 0,
        top: 0,
        height: 170,
        child: CustomPaint(painter: _TwoTabs()),
      ),
      Positioned.fill(top: 58, child: child),
    ],
  );
}

class _TwoTabs extends CustomPainter {
  const _TwoTabs();
  @override
  void paint(Canvas canvas, Size size) => TabStackPainter(
    layers: const [PP.lime, PP.teal],
    frontTop: 15,
  ).paint(canvas, size);
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
