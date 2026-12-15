import 'package:flutter/material.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../theme/assets.dart';
import '../theme/tokens.dart';
import '../widgets/bits.dart';
import '../widgets/post_card.dart';
import '../widgets/pp.dart';
import 'sheets.dart';

class _Comment {
  const _Comment(
    this.name,
    this.initial,
    this.bg,
    this.text, {
    this.mine = false,
  });
  final String name;
  final String initial;
  final Color bg;
  final String text;
  final bool mine;
}

/// S16 Community post with its comments, or the "gone" state.
class CommunityPostScreen extends StatefulWidget {
  const CommunityPostScreen({super.key, this.gone = false});
  final bool gone;
  @override
  State<CommunityPostScreen> createState() => _CommunityPostScreenState();
}

class _CommunityPostScreenState extends State<CommunityPostScreen> {
  final _comments = <_Comment>[
    const _Comment('Hanna', 'H', PP.sand, 'Mine did the same.'),
    const _Comment('Meron', 'M', PP.lime, 'I switched to rainwater.'),
    const _Comment('You', 'S', PP.lime, 'Trying a mister first.', mine: true),
    const _Comment('Yonas', 'Y', PP.mint, 'Could be dry air too.'),
    const _Comment('Hanna', 'H', PP.sand, 'Good point!'),
  ];

  void _send(String text) => setState(
    () =>
        _comments.add(_Comment('You', userFirst[0], PP.lime, text, mine: true)),
  );

  @override
  Widget build(BuildContext context) {
    const header = PPHeader('Post');
    if (widget.gone) {
      return Scaffold(
        body: Column(
          children: [
            header,
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  16,
                  6,
                  16,
                  18 + MediaQuery.paddingOf(context).bottom,
                ),
                child: StagePanel(
                  title: 'This post is gone',
                  image: PPImg.pot,
                  imageHeight: 250,
                  imageBottom: 180,
                  action: PPTilePill(
                    'Community',
                    icon: PPIcons.users,
                    onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                      R.home,
                      (_) => false,
                      arguments: const HomeArgs(feed: true),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final post = posts[1];
    return Scaffold(
      body: Column(
        children: [
          header,
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
              children: [
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                  decoration: cardDeco(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PostAuthor(post),
                      const SizedBox(height: 11),
                      T(post.text, size: 18, height: 1.35),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _Like(count: post.likes),
                          const SizedBox(width: 14),
                          Semantics(
                            label: '${_comments.length} comments',
                            child: SizedBox(
                              height: 44,
                              child: Row(
                                children: [
                                  const Icon(
                                    PPIcons.messageCircle,
                                    size: 20,
                                    color: PP.ink,
                                  ),
                                  const SizedBox(width: 6),
                                  T('${_comments.length}', size: 14),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          Transform.translate(
                            offset: const Offset(12, 0),
                            child: PPIconBtn(
                              PPIcons.share2,
                              label: 'Share',
                              bg: Colors.transparent,
                              bordered: false,
                              onTap: () => showSharePost(context, post),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: cardDeco(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PPHeading('${_comments.length} comments', size: 16),
                      for (final (i, c) in _comments.indexed) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Avatar(c.initial, size: 34, bg: c.bg),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    T(c.name, size: 13, color: PP.mute),
                                    T(c.text, size: 14),
                                  ],
                                ),
                              ),
                            ),
                            Transform.translate(
                              offset: const Offset(10, 0),
                              child: c.mine
                                  ? PPIconBtn(
                                      PPIcons.trash,
                                      label: 'Delete your comment',
                                      bg: Colors.transparent,
                                      fg: const Color(0xFF6B7384),
                                      bordered: false,
                                      onTap: () =>
                                          setState(() => _comments.removeAt(i)),
                                    )
                                  : PPIconBtn(
                                      PPIcons.ellipsisVertical,
                                      label: 'Report or block ${c.name}',
                                      bg: Colors.transparent,
                                      fg: const Color(0xFF6B7384),
                                      bordered: false,
                                      onTap: () =>
                                          showReport(context, author: c.name),
                                    ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          PPComposer(hint: 'Add a comment…', onSend: _send),
        ],
      ),
    );
  }
}

class _Like extends StatefulWidget {
  const _Like({required this.count});
  final int count;
  @override
  State<_Like> createState() => _LikeState();
}

class _LikeState extends State<_Like> {
  bool _on = false;

  @override
  Widget build(BuildContext context) => Tap(
    label: 'Like',
    onTap: () => setState(() => _on = !_on),
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          Icon(
            _on ? PPIcons.heartFilled : PPIcons.heart,
            size: 20,
            color: _on ? PP.like : PP.ink,
          ),
          const SizedBox(width: 6),
          T('${widget.count + (_on ? 1 : 0)}', size: 14),
        ],
      ),
    ),
  );
}
