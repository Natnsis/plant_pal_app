import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';
import '../theme/tokens.dart';

// Shared building blocks. Interactive pieces are forui widgets styled with
// PlantPal tokens; screens use these wrappers rather than raw forui calls.

/// Any tappable surface that isn't a button.
class Tap extends StatelessWidget {
  const Tap({super.key, required this.child, this.onTap, this.label});

  final Widget child;
  final VoidCallback? onTap;
  final String? label;

  @override
  Widget build(BuildContext context) => FTappable(
    onPress: onTap,
    semanticsLabel: label,
    behavior: HitTestBehavior.opaque,
    child: child,
  );
}

/// Upper-case bold heading.
class PPHeading extends StatelessWidget {
  const PPHeading(
    this.text, {
    super.key,
    this.size = 22,
    this.color = PP.ink,
    this.align,
    this.height = 1.1,
    this.shadow = false,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color color;
  final TextAlign? align;
  final double height;
  final bool shadow;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: PPType.head(size, color: color, height: height).copyWith(
      shadows: shadow
          ? const [
              Shadow(
                color: Color(0xBF0A1E0E),
                blurRadius: 14,
                offset: Offset(0, 2),
              ),
            ]
          : null,
    ),
  );
}

/// Plain body text.
class T extends StatelessWidget {
  const T(
    this.text, {
    super.key,
    this.size = 15,
    this.color = PP.ink,
    this.weight = FontWeight.w400,
    this.height = 1.25,
    this.align,
    this.maxLines,
  });

  final String text;
  final double size;
  final Color color;
  final FontWeight weight;
  final double height;
  final TextAlign? align;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
    style: PPType.body(size, color: color, weight: weight, height: height),
  );
}

/// Card surface (light fill, thin warm outline) as a raw decoration, for the
/// few places that animate or clip a box themselves.
BoxDecoration cardDeco({double radius = PP.radius, Color color = PP.card}) =>
    BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: PP.line),
    );

/// Flat colour + optional outline for a forui button, with a darker pressed state.
FButtonStyleDelta ppButtonStyle(
  Color bg, {
  Color? border,
  double radius = PP.radius,
  BoxConstraints? constraints,
  EdgeInsets? padding,
}) {
  ShapeBorder shape(Color? side) => RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(radius),
    side: side == null ? BorderSide.none : BorderSide(color: side, width: 1.5),
  );
  final pressed = bg.a == 0
      ? const Color(0x14000000)
      : Color.lerp(bg, PP.ink, .12)!;
  return FButtonStyleDelta.delta(
    decoration: .delta([
      .all(.shapeDelta(color: bg, shape: shape(border))),
      .match({
        FTappableVariant.pressed,
      }, .shapeDelta(color: pressed, shape: shape(border))),
    ]),
    contentStyle: FButtonContentStyleDelta.delta(
      constraints: constraints,
      padding: padding == null ? null : EdgeInsetsGeometryDelta.value(padding),
    ),
    iconContentStyle: FButtonIconContentStyleDelta.delta(
      constraints: constraints,
      padding: const EdgeInsetsGeometryDelta.value(EdgeInsets.zero),
    ),
  );
}

/// Square icon button (back, menu, close…), an [FButton.icon].
class PPIconBtn extends StatelessWidget {
  const PPIconBtn(
    this.icon, {
    super.key,
    this.onTap,
    this.label,
    this.bg = PP.card,
    this.fg = PP.ink,
    this.bordered = true,
    this.size = 48,
    this.iconSize = 24,
    this.radius = PP.radius,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? label;
  final Color bg;
  final Color fg;
  final bool bordered;
  final double size;
  final double iconSize;
  final double radius;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final button = SizedBox.square(
      dimension: size,
      child: FButton.icon(
        onPress: onTap,
        semanticsLabel: label,
        style: ppButtonStyle(
          bg,
          border: bordered ? PP.line : null,
          radius: radius,
          constraints: BoxConstraints.tight(Size.square(size)),
        ),
        child: Icon(icon, size: iconSize, color: fg),
      ),
    );
    if (badge == null) return button;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        button,
        Positioned(
          top: 2,
          right: 0,
          child: IgnorePointer(
            child: FBadge(
              child: T(
                badge!,
                size: 12,
                color: PP.white,
                weight: FontWeight.w500,
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class BackBtn extends StatelessWidget {
  const BackBtn({super.key, this.onTap});
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => PPIconBtn(
    PPIcons.arrowLeft,
    label: 'Back',
    onTap: onTap ?? () => Navigator.of(context).maybePop(),
  );
}

/// Dark pill with a lime icon tile ("Scan", "New post", "Back to start").
class PPTilePill extends StatelessWidget {
  const PPTilePill(
    this.label, {
    super.key,
    required this.icon,
    this.onTap,
    this.height = 56,
    this.tile = 44,
    this.fontSize = 16,
    this.iconSize = 22,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final double height;
  final double tile;
  final double fontSize;
  final double iconSize;

  @override
  Widget build(BuildContext context) => FButton(
    onPress: onTap,
    mainAxisSize: MainAxisSize.min,
    style: ppButtonStyle(
      PP.ink,
      constraints: BoxConstraints(minHeight: height),
      padding: EdgeInsets.only(left: (height - tile) / 2, right: 24),
    ),
    prefix: IconTile(icon, size: tile, iconSize: iconSize),
    child: T(label, size: fontSize, color: PP.white),
  );
}

/// Underlined inline link ("Log in", "Sign up").
class PPLink extends StatelessWidget {
  const PPLink(
    this.label, {
    super.key,
    this.onTap,
    this.color = PP.teal,
    this.size = 15,
  });
  final String label;
  final VoidCallback? onTap;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Align(
        widthFactor: 1,
        child: Text(
          label,
          style: PPType.body(size, color: color).copyWith(
            decoration: TextDecoration.underline,
            decorationColor: color,
            decorationThickness: 1.4,
          ),
        ),
      ),
    ),
  );
}

/// "Have an account? Log in" row.
class PPPromptLink extends StatelessWidget {
  const PPPromptLink(
    this.prompt,
    this.link, {
    super.key,
    this.onTap,
    this.color = PP.ink,
    this.linkColor = PP.teal,
  });
  final String prompt;
  final String link;
  final VoidCallback? onTap;
  final Color color;
  final Color linkColor;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      T(prompt, color: color),
      const SizedBox(width: 6),
      PPLink(link, onTap: onTap, color: linkColor),
    ],
  );
}

/// Screen header: back button, centred title (+ subtitle), optional action.
/// Adds the status-bar inset itself.
class PPHeader extends StatelessWidget {
  const PPHeader(
    this.title, {
    super.key,
    this.trailing,
    this.subtitle,
    this.bottom = 12,
    this.top = 20,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final double top;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16, topGap(context, top), 16, bottom),
    child: FHeader.nested(
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PPHeading(
            title,
            size: 19,
            height: 1.2,
            align: TextAlign.center,
            maxLines: 2,
          ),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: T(
                subtitle!,
                size: 13,
                color: PP.mute,
                align: TextAlign.center,
              ),
            ),
        ],
      ),
      prefixes: const [BackBtn()],
      suffixes: [trailing ?? const SizedBox(width: 48)],
    ),
  );
}

/// Frosted panel used on the dark onboarding screens.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(PP.radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: PP.glass,
          borderRadius: BorderRadius.circular(PP.radius),
          border: Border.all(color: PP.glassLine),
        ),
        child: child,
      ),
    ),
  );
}

class StepDots extends StatelessWidget {
  const StepDots({super.key, required this.index, this.count = 4});
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Step ${index + 1} of $count',
    child: Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 7),
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == index ? 20 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? PP.lime : PP.dot,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ],
    ),
  );
}

/// Bottom toast with an optional action (Undo…), via [showFToast].
/// Its look lives in theme/styles/toast_style.dart.
void showPPSnack(
  BuildContext context,
  String text, {
  String? action,
  VoidCallback? onAction,
}) => showFToast(
  context: context,
  duration: const Duration(seconds: 4),
  title: Text(text),
  suffixBuilder: action == null
      ? null
      : (context, entry) => FButton(
          variant: .ghost,
          size: .sm,
          mainAxisSize: .min,
          onPress: () {
            entry.dismiss();
            onAction?.call();
          },
          child: Text(action, style: const TextStyle(color: PP.lime)),
        ),
);

/// Small rounded square holding an icon (list rows, stat tiles).
class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.size = 44,
    this.iconSize = 20,
    this.bg = PP.lime,
    this.fg = PP.ink,
    this.radius = PP.radius,
  });
  final IconData icon;
  final double size;
  final double iconSize;
  final Color bg;
  final Color fg;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: Icon(icon, size: iconSize, color: fg),
  );
}

/// Round letter avatar, an [FAvatar].
class Avatar extends StatelessWidget {
  const Avatar(
    this.letter, {
    super.key,
    this.size = 46,
    this.bg = PP.lime,
    this.fontSize,
  });
  final String letter;
  final double size;
  final Color bg;
  final double? fontSize;

  @override
  Widget build(BuildContext context) => FAvatar.raw(
    size: size,
    style: FAvatarStyleDelta.delta(
      backgroundColor: bg,
      foregroundColor: PP.ink,
    ),
    child: T(
      letter,
      size: fontSize ?? size * .37,
      weight: FontWeight.w500,
      height: 1,
    ),
  );
}

/// Plant cut-out image with the soft drop shadow used across the design.
class PlantImg extends StatelessWidget {
  const PlantImg(
    this.asset, {
    super.key,
    this.height,
    this.width,
    this.shadow = true,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.bottomCenter,
  });
  final String asset;
  final double? height;
  final double? width;
  final bool shadow;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    Image image() => Image.asset(
      asset,
      height: height,
      width: width,
      fit: fit,
      alignment: alignment,
      filterQuality: FilterQuality.medium,
    );
    if (!shadow) return image();
    return Stack(
      clipBehavior: Clip.none,
      alignment: alignment,
      children: [
        Transform.translate(
          offset: const Offset(0, 12),
          child: ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: ColorFiltered(
              colorFilter: const ColorFilter.mode(
                Color(0x47162412),
                BlendMode.srcIn,
              ),
              child: image(),
            ),
          ),
        ),
        image(),
      ],
    );
  }
}

/// Spinner matching the design: teal arc on a pale ring.
class PPSpinner extends StatelessWidget {
  const PPSpinner({
    super.key,
    this.size = 64,
    this.track = const Color(0xFFDFDDD1),
    this.color = PP.teal,
    this.stroke = 5,
  });
  final double size;
  final Color track;
  final Color color;
  final double stroke;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CircularProgressIndicator(
      strokeWidth: stroke,
      color: color,
      backgroundColor: track,
      strokeCap: StrokeCap.round,
    ),
  );
}

/// Health status line ("Healthy" / "Needs care").
class HealthTag extends StatelessWidget {
  const HealthTag({super.key, required this.ok, this.size = 13});
  final bool ok;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = ok ? PP.teal : PP.danger;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ok ? PPIcons.checkBold : PPIcons.warningBold, size: 14, color: c),
        const SizedBox(width: 5),
        T(ok ? 'Healthy' : 'Needs care', size: size, color: c, height: 1.2),
      ],
    );
  }
}

/// Fixed bar at the bottom of a screen (Plant detail, Post, Delete account).
class PPBottomBar extends StatelessWidget {
  const PPBottomBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 14, 16, 18),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding.copyWith(
      bottom: padding.bottom + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: const BoxDecoration(
      color: PP.card,
      borderRadius: BorderRadius.vertical(top: Radius.circular(PP.radiusLg)),
      border: Border(
        top: BorderSide(color: PP.line),
        left: BorderSide(color: PP.line),
        right: BorderSide(color: PP.line),
      ),
    ),
    child: child,
  );
}

/// Top spacing that accounts for the real status bar instead of the
/// 22px fake one in the design frames.
double topGap(BuildContext context, double designTop) {
  final inset = MediaQuery.paddingOf(context).top;
  return inset + (designTop - 22).clamp(0, double.infinity);
}

/// Bottom message box with a send button (post comments, plant doctor).
class PPComposer extends StatefulWidget {
  const PPComposer({super.key, required this.hint, this.onSend});
  final String hint;
  final ValueChanged<String>? onSend;

  @override
  State<PPComposer> createState() => _PPComposerState();
}

class _PPComposerState extends State<PPComposer> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _send() {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    widget.onSend?.call(t);
    _c.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) => PPBottomBar(
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
    child: Row(
      children: [
        Expanded(
          child: FTextField(
            control: .managed(controller: _c),
            hint: widget.hint,
            onSubmit: (_) => _send(),
          ),
        ),
        const SizedBox(width: 8),
        PPIconBtn(
          PPIcons.send,
          label: 'Send',
          bg: PP.teal,
          fg: PP.white,
          bordered: false,
          onTap: _send,
        ),
      ],
    ),
  );
}
