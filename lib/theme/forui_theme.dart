import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import 'icons.dart';
import 'styles/accordion_style.dart';
import 'styles/alert_styles.dart';
import 'styles/avatar_style.dart';
import 'styles/badge_styles.dart';
import 'styles/button_styles.dart';
import 'styles/card_style.dart';
import 'styles/divider_styles.dart';
import 'styles/header_styles.dart';
import 'styles/modal_sheet_style.dart';
import 'styles/otp_field_style.dart';
import 'styles/switch_style.dart';
import 'styles/tabs_style.dart';
import 'styles/text_field_style.dart';
import 'styles/tile_group_style.dart';
import 'styles/tile_styles.dart';
import 'styles/toaster_style.dart';
import 'tokens.dart';

/// PlantPal on forui. Colours, type and shape are set once here; each
/// component's look lives in its generated file under `styles/`
/// (`dart run forui style create <name>`), edited to match the design.
FThemeData buildForuiTheme() {
  const touch = true;
  final colors = FColors.neutralLight.copyWith(
    barrier: PP.scrim,
    background: PP.bone,
    foreground: PP.ink,
    primary: PP.teal,
    primaryForeground: PP.white,
    secondary: PP.lime,
    secondaryForeground: PP.ink,
    muted: PP.stone,
    mutedForeground: PP.mute,
    destructive: PP.danger2,
    destructiveForeground: PP.white,
    error: PP.danger2,
    errorForeground: PP.white,
    card: PP.card,
    border: PP.line,
  );
  final face = FTypeface.inherit(
    colors: colors,
    touch: touch,
    fontFamily: 'DynaPuff',
  );
  final typography = FTypography(display: face, body: face);
  final style =
      FStyle.inherit(
        colors: colors,
        typography: typography,
        touch: touch,
      ).copyWith(
        borderRadius: const FBorderRadius(
          xs: BorderRadius.all(Radius.circular(4)),
          sm: BorderRadius.all(Radius.circular(5)),
          md: BorderRadius.all(Radius.circular(PP.radius)),
          lg: BorderRadius.all(Radius.circular(PP.radiusLg)),
        ),
        borderWidth: 1.5,
        shadow: const [],
      );
  final buttons = buttonStyles(
    colors: colors,
    typography: typography,
    style: style,
  );

  return FThemeData(
    touch: touch,
    debugLabel: 'PlantPal',
    colors: colors,
    typography: typography,
    style: style,
    icons: ppForuiIcons,
    accordionStyle: accordionStyle(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    alertStyles: alertStyles(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    avatarStyle: avatarStyle(
      colors: colors,
      icons: ppForuiIcons,
      typography: typography,
    ),
    badgeStyles: badgeStyles(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    buttonStyles: buttons,
    cardStyle: cardStyle(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    dividerStyles: dividerStyles(colors: colors, style: style),
    headerStyles: headerStyles(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    modalSheetStyle: modalSheetStyle(),
    otpFieldStyle: otpFieldStyle(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
    switchStyle: switchStyle(colors: colors, style: style),
    tabsStyle: tabsStyle(colors: colors, typography: typography, style: style),
    textFieldStyles: FVariants(
      textFieldStyle(
        colors: colors,
        style: style,
        labelStyle: FLabelStyles.inherit(style: style).verticalStyle,
        textStyle: PPType.body(16),
        iconStyle: FVariants(
          const IconThemeData(color: PP.mute2, size: 20),
          variants: {},
        ),
        buttonStyle: buttons.ghost.xs,
        constraints: const BoxConstraints(minHeight: 56),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
      ),
      variants: {},
    ),
    tileStyles: tileStyles(
      colors: colors,
      typography: typography,
      style: style,
    ),
    tileGroupStyle: tileGroupStyle(
      colors: colors,
      typography: typography,
      style: style,
      hapticFeedback: const FHapticFeedback(),
    ),
    toasterStyle: toasterStyle(
      colors: colors,
      typography: typography,
      style: style,
      touch: touch,
    ),
  );
}
