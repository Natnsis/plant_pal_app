import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/pp.dart';

/// A plant cut-out placed in a hero header.
class _HeroPlant {
  const _HeroPlant(
    this.asset,
    this.height, {
    this.left,
    this.right,
    required this.top,
    this.deg = 0,
  });
  final String asset;
  final double height;
  final double? left;
  final double? right;
  final double top;
  final double deg;
}

/// Teal header with plants and a centred title; the form card overlaps it.
class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({
    required this.title,
    required this.heroHeight,
    required this.plants,
    required this.titleTop,
    required this.children,
    this.titleSize = 26,
    this.step,
    this.gap = 12,
  });

  final String title;
  final double heroHeight;
  final List<_HeroPlant> plants;
  final double titleTop;
  final double titleSize;
  final String? step;
  final double gap;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final extra = topGap(context, 0);
    // Short screens get a shorter header so the form keeps its room.
    final h = MediaQuery.sizeOf(context).height;
    final shrink = h < 760
        ? (760 - h).clamp(0, heroHeight - 200).toDouble()
        : 0.0;
    final hero = heroHeight - shrink + extra;
    return Scaffold(
      backgroundColor: PP.deep,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: hero,
            child: ClipRect(
              child: ColoredBox(
                color: PP.teal,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (final p in plants)
                      Positioned(
                        left: p.left,
                        right: p.right,
                        top: p.top + extra - shrink * .5,
                        height: p.height,
                        child: Transform.rotate(
                          angle: p.deg * 3.14159 / 180,
                          child: Image.asset(p.asset, height: p.height),
                        ),
                      ),
                    Positioned(
                      top: topGap(context, 28),
                      left: 16,
                      right: 20,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const BackBtn(),
                          if (step != null)
                            T(step!, size: 14, color: PP.white, height: 1.2),
                        ],
                      ),
                    ),
                    Positioned(
                      left: 64,
                      right: 64,
                      top: titleTop + extra - shrink * .6,
                      child: PPHeading(
                        title,
                        size: titleSize,
                        color: PP.white,
                        align: TextAlign.center,
                        shadow: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            top: hero - 34,
            child: Container(
              decoration: const BoxDecoration(
                color: PP.card,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(PP.radiusLg),
                ),
                border: Border(top: BorderSide(color: PP.line)),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      26,
                      20,
                      16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            c.maxHeight -
                            42 -
                            MediaQuery.paddingOf(context).bottom,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < children.length; i++) ...[
                              if (i > 0 && children[i] is! _Spacer)
                                SizedBox(height: gap),
                              children[i],
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pushes what follows to the bottom of the auth card.
class _Spacer extends StatelessWidget {
  const _Spacer();
  @override
  Widget build(BuildContext context) =>
      const Expanded(child: SizedBox(height: 12));
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();
  @override
  Widget build(BuildContext context) => const Row(
    children: [
      Expanded(child: FDivider()),
      SizedBox(width: 14),
      T('or', size: 14, color: PP.mute, height: 1),
      SizedBox(width: 14),
      Expanded(child: FDivider()),
    ],
  );
}

/// "By continuing you agree to our Terms and Privacy Policy."
class _Legal extends StatelessWidget {
  const _Legal({
    required this.lead,
    required this.color,
    required this.linkColor,
    this.tail = '',
  });
  final String lead;
  final String tail;
  final Color color;
  final Color linkColor;

  @override
  Widget build(BuildContext context) {
    final base = PPType.body(14, color: color, height: 1.4);
    final link = base.copyWith(
      color: linkColor,
      decoration: TextDecoration.underline,
      decorationColor: linkColor,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(text: '$lead '),
          TextSpan(text: 'Terms', style: link),
          const TextSpan(text: ' and '),
          TextSpan(text: 'Privacy Policy', style: link),
          TextSpan(text: '.$tail'),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

// ---------------------------------------------------------------- S04 Sign up, choose how

class SignUpStartScreen extends StatelessWidget {
  const SignUpStartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    Widget dim(
      String asset,
      double h, {
      double? left,
      double? right,
      required double top,
      double b = .55,
      bool blur = true,
      bool flip = false,
    }) {
      Widget img = Image.asset(asset, height: h);
      img = ColorFiltered(
        colorFilter: ColorFilter.matrix([
          b,
          0,
          0,
          0,
          0,
          0,
          b,
          0,
          0,
          0,
          0,
          0,
          b,
          0,
          0,
          0,
          0,
          0,
          1,
          0,
        ]),
        child: img,
      );
      if (blur) {
        img = ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
          child: img,
        );
      }
      if (flip) img = Transform.flip(flipX: true, child: img);
      return Positioned(
        left: left,
        right: right,
        top: top,
        height: h,
        child: img,
      );
    }

    return Scaffold(
      backgroundColor: PP.forest,
      body: Column(
        children: [
          Expanded(
            child: Semantics(
              label: 'A group of house plants',
              child: ClipRect(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: Alignment(.1, -.4),
                            radius: 1.1,
                            colors: [
                              Color(0xFF0F7F6E),
                              Color(0xFF0A4A41),
                              PP.forest,
                            ],
                            stops: [0, .62, 1],
                          ),
                        ),
                      ),
                    ),
                    dim(PPImg.pothos, 640, left: -38, top: -120),
                    dim(
                      PPImg.pothos,
                      600,
                      right: -20,
                      top: -150,
                      b: .5,
                      flip: true,
                    ),
                    dim(
                      PPImg.bird,
                      470,
                      left: -62,
                      top: 44,
                      b: .86,
                      blur: false,
                    ),
                    dim(
                      PPImg.monsteraTall,
                      470,
                      right: -74,
                      top: 30,
                      b: .82,
                      blur: false,
                    ),
                    Positioned(
                      left: 44,
                      top: 74,
                      height: 430,
                      child: Image.asset(PPImg.monstera, height: 430),
                    ),
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 230,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Color(0x0008332D), PP.forest],
                            stops: [0, .78],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: topGap(context, 28),
                      left: 16,
                      child: const BackBtn(),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 4,
                      child: Column(
                        children: [
                          Container(
                            width: 76,
                            height: 76,
                            decoration: cardDeco(),
                            alignment: Alignment.center,
                            child: Image.asset(PPImg.logo, height: 56),
                          ),
                          const SizedBox(height: 12),
                          const PPHeading(
                            'PlantPal',
                            size: 33,
                            color: PP.white,
                            height: 1.05,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, 26, 20, 18 + pad.bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FButton(
                  variant: .outline,
                  onPress: () => Navigator.of(context).pushNamedAndRemoveUntil(
                    R.home,
                    (_) => false,
                    arguments: const HomeArgs(empty: true),
                  ),
                  child: const Text('Continue with Google'),
                ),
                const SizedBox(height: 12),
                FButton(
                  onPress: () => Navigator.of(context).pushNamed(R.signUp),
                  child: const Text('Continue with email'),
                ),
                const SizedBox(height: 12),
                PPPromptLink(
                  'Have an account?',
                  'Log in',
                  color: PP.fog,
                  linkColor: PP.lime,
                  onTap: () => Navigator.of(context).pushNamed(R.login),
                ),
                const _Legal(
                  lead: 'By continuing you agree to our',
                  color: PP.fog,
                  linkColor: PP.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S04 Sign up

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Create your garden profile',
    heroHeight: 234,
    titleTop: 86,
    step: '1 / 2',
    gap: 14,
    plants: const [
      _HeroPlant(PPImg.bird, 340, left: -56, top: 42, deg: 8),
      _HeroPlant(PPImg.monstera, 330, right: -112, top: 58),
    ],
    children: [
      FButton(
        variant: .outline,
        onPress: () => Navigator.of(context).pushNamedAndRemoveUntil(
          R.home,
          (_) => false,
          arguments: const HomeArgs(empty: true),
        ),
        child: const Text('Continue with Google'),
      ),
      const _OrDivider(),
      FTextField(
        control: .managed(initial: TextEditingValue(text: userName)),
        label: const Text('Full name'),
      ),
      FTextField.email(
        control: .managed(initial: TextEditingValue(text: userEmail)),
        label: const Text('Email'),
      ),
      FTextField.password(
        control: .managed(initial: TextEditingValue(text: 'greenleaf7')),
        label: const Text('Password'),
      ),
      const _Strength(level: 2),
      const SizedBox(height: 0),
      FButton(
        onPress: () => Navigator.of(context).pushNamed(R.signUpVerify),
        child: const Text('Send code'),
      ),
      const _Legal(
        lead: 'By signing up you agree to the',
        tail: ' Next, we’ll email you a code to confirm it’s you.',
        color: PP.mute,
        linkColor: PP.ink,
      ),
      PPPromptLink(
        'Have an account?',
        'Log in',
        onTap: () => Navigator.of(context).pushReplacementNamed(R.login),
      ),
    ],
  );
}

class _Strength extends StatelessWidget {
  const _Strength({required this.level});
  final int level;

  @override
  Widget build(BuildContext context) {
    const labels = ['Weak', 'Okay', 'Good', 'Strong'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: i < level ? PP.teal : PP.stone,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
          SizedBox(
            width: 50,
            child: T(
              labels[level],
              size: 14,
              color: PP.teal,
              height: 1,
              align: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- S04 Sign up, enter code

class SignUpVerifyScreen extends StatefulWidget {
  const SignUpVerifyScreen({super.key});
  @override
  State<SignUpVerifyScreen> createState() => _SignUpVerifyScreenState();
}

class _SignUpVerifyScreenState extends State<SignUpVerifyScreen> {
  int _left = 45;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left = (_left - 1).clamp(0, 60));
      if (_left == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Check your email',
    heroHeight: 344,
    titleTop: 132,
    titleSize: 31,
    step: '2 / 2',
    gap: 16,
    plants: const [
      _HeroPlant(PPImg.snake, 440, left: -75, top: 93, deg: 10),
      _HeroPlant(PPImg.monsteraTall, 427, right: -88, top: 83),
    ],
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
        child: Text.rich(
          TextSpan(
            style: PPType.body(16, height: 1.4),
            children: const [
              TextSpan(text: 'We sent a 6-digit code to\n'),
              TextSpan(text: userEmail),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
      const _CodeInput(initial: '4827'),
      const T(
        'The code expires in 10 minutes. Check your spam folder if it hasn’t arrived.',
        size: 14,
        color: PP.mute,
        height: 1.4,
        align: TextAlign.center,
      ),
      const SizedBox(height: 0),
      FButton(
        onPress: () => Navigator.of(context).pushNamedAndRemoveUntil(
          R.home,
          (_) => false,
          arguments: const HomeArgs(empty: true),
        ),
        child: const Text('Verify and create account'),
      ),
      FButton(
        variant: .outline,
        onPress: _left > 0
            ? null
            : () => setState(() {
                _left = 45;
                _t?.cancel();
                _t = Timer.periodic(const Duration(seconds: 1), (t) {
                  if (!mounted) return;
                  setState(() => _left = (_left - 1).clamp(0, 60));
                  if (_left == 0) t.cancel();
                });
              }),
        child: Text(
          _left > 0
              ? 'Resend code in 0:${_left.toString().padLeft(2, '0')}'
              : 'Resend code',
        ),
      ),
      const _Spacer(),
      PPPromptLink(
        'Wrong email?',
        'Change it',
        onTap: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

/// Six-digit email code, an [FOtpField].
class _CodeInput extends StatelessWidget {
  const _CodeInput({this.initial = ''});
  final String initial;

  @override
  Widget build(BuildContext context) => FOtpField(
    control: FOtpFieldControl.managed(initial: TextEditingValue(text: initial)),
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
  );
}

// ---------------------------------------------------------------- S03 Login

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.failed = false});
  final bool failed;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool _failed = widget.failed;
  late final _email = TextEditingController(
    text: widget.failed ? userEmail : '',
  );
  late final _pw = TextEditingController(
    text: widget.failed ? 'wrongpass' : '',
  );

  @override
  void dispose() {
    _email.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _login() {
    // UI only: an empty or "wrongpass" password shows the failed state.
    if (_pw.text.isEmpty || _pw.text == 'wrongpass') {
      setState(() => _failed = true);
      return;
    }
    Navigator.of(context).pushNamedAndRemoveUntil(R.home, (_) => false);
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Welcome back.',
    heroHeight: 250,
    titleTop: 92,
    plants: const [
      _HeroPlant(PPImg.snake, 350, left: -52, top: 68, deg: 10),
      _HeroPlant(PPImg.monsteraTall, 340, right: -66, top: 56),
    ],
    children: [
      if (_failed)
        FAlert(
          icon: const Icon(PPIcons.triangleAlert),
          title: Row(
            children: [
              const Expanded(child: Text('Email or password doesn’t match.')),
              FButton(
                variant: .ghost,
                size: .xs,
                mainAxisSize: .min,
                onPress: () => Navigator.of(context).pushNamed(R.forgot),
                child: const Text('Reset', style: TextStyle(color: PP.teal)),
              ),
            ],
          ),
        ),
      FButton(
        variant: .outline,
        onPress: () =>
            Navigator.of(context).pushNamedAndRemoveUntil(R.home, (_) => false),
        child: const Text('Continue with Google'),
      ),
      const _OrDivider(),
      FTextField.email(
        control: .managed(controller: _email),
        label: const Text('Email'),
        hint: 'you@example.com',
      ),
      FTextField.password(
        control: .managed(controller: _pw),
        label: const Text('Password'),
      ),
      Transform.translate(
        offset: const Offset(-8, -6),
        child: Align(
          alignment: Alignment.centerRight,
          child: PPLink(
            'Forgot password',
            size: 14,
            onTap: () => Navigator.of(context).pushNamed(R.forgot),
          ),
        ),
      ),
      FButton(onPress: _login, child: const Text('Log in')),
      const _Spacer(),
      PPPromptLink(
        'New to PlantPal?',
        'Sign up',
        onTap: () => Navigator.of(context).pushReplacementNamed(R.signUpStart),
      ),
    ],
  );
}

// ---------------------------------------------------------------- S05 Forgot password

class ForgotPasswordScreen extends StatelessWidget {
  const ForgotPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Reset your password',
    heroHeight: 400,
    titleTop: 155,
    titleSize: 31,
    plants: const [
      _HeroPlant(PPImg.pothos, 611, left: -45, top: 4),
      _HeroPlant(PPImg.bird, 495, right: -70, top: 92, deg: -8),
    ],
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: T(
          'Enter your email and we’ll send a link to set a new password.',
          size: 16,
          height: 1.4,
          align: TextAlign.center,
        ),
      ),
      FTextField.email(label: const Text('Email'), hint: 'you@example.com'),
      const SizedBox(height: 0),
      FButton(
        onPress: () => Navigator.of(context).pushReplacementNamed(R.forgotSent),
        child: const Text('Send reset link'),
      ),
      const _Spacer(),
      PPPromptLink(
        'Remembered it?',
        'Log in',
        onTap: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

class ForgotSentScreen extends StatefulWidget {
  const ForgotSentScreen({super.key});
  @override
  State<ForgotSentScreen> createState() => _ForgotSentScreenState();
}

class _ForgotSentScreenState extends State<ForgotSentScreen> {
  int _left = 60;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => _left--);
      if (_left <= 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AuthScaffold(
    title: 'Check your email',
    heroHeight: 380,
    titleTop: 147,
    titleSize: 31,
    plants: const [
      _HeroPlant(PPImg.pothos, 585, left: -45, top: -2),
      _HeroPlant(PPImg.bird, 474, right: -70, top: 86, deg: -8),
    ],
    children: [
      Center(
        child: Container(
          margin: const EdgeInsets.only(top: 8, bottom: 6),
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            color: PP.lime,
            borderRadius: BorderRadius.circular(PP.radius),
          ),
          child: const Icon(PPIcons.mail, size: 38, color: PP.ink),
        ),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(horizontal: 12),
        child: T(
          'If that email has an account, a link is on its way.',
          size: 17,
          height: 1.4,
          align: TextAlign.center,
        ),
      ),
      FButton(
        onPress: () => Navigator.of(context).maybePop(),
        child: const Text('Back to log in'),
      ),
      FButton(
        variant: .outline,
        onPress: _left > 0 ? null : () => setState(() => _left = 60),
        child: Text(_left > 0 ? 'Send again in $_left seconds' : 'Send again'),
      ),
    ],
  );
}
