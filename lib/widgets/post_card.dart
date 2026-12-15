import 'package:flutter/material.dart';

import '../theme/icons.dart';

import '../data/mock.dart';
import '../routes.dart';
import '../screens/sheets.dart';
import '../theme/tokens.dart';
import 'pp.dart';

/// Small bone pill used for like / comment / share.
class ActionPill extends StatelessWidget {
  const ActionPill({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.iconColor = PP.ink,
    this.semantic,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color iconColor;
  final String? semantic;

  @override
  Widget build(BuildContext context) => Tap(
    onTap: onTap,
    label: semantic,
    child: Container(
      height: 44,
      padding: const EdgeInsets.fromLTRB(13, 0, 15, 0),
      decoration: BoxDecoration(
        color: PP.bone,
        borderRadius: BorderRadius.circular(PP.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 19, color: iconColor),
          const SizedBox(width: 7),
          T(label, size: 14),
        ],
      ),
    ),
  );
}

class LikePill extends StatefulWidget {
  const LikePill({super.key, required this.count, required this.liked});
  final int count;
  final bool liked;
  @override
  State<LikePill> createState() => _LikePillState();
}

class _LikePillState extends State<LikePill> {
  late bool _on = widget.liked;

  @override
  Widget build(BuildContext context) {
    // The stored count excludes the viewer's own like.
    final base = widget.liked ? widget.count - 1 : widget.count;
    return ActionPill(
      icon: _on ? PPIcons.heartFilled : PPIcons.heart,
      iconColor: _on ? PP.like : PP.ink,
      label: '${base + (_on ? 1 : 0)}',
      semantic: _on ? 'Unlike' : 'Like',
      onTap: () => setState(() => _on = !_on),
    );
  }
}

/// Author row with the report/block overflow.
class PostAuthor extends StatelessWidget {
  const PostAuthor(this.post, {super.key, this.showMenu = true});
  final Post post;
  final bool showMenu;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Avatar(post.initial, bg: post.avatar),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            T(post.author, height: 1.2),
            T(
              '${post.tag} · ${post.time}',
              size: 14,
              color: PP.mute,
              height: 1.3,
            ),
          ],
        ),
      ),
      if (showMenu)
        Transform.translate(
          offset: const Offset(8, 0),
          child: PPIconBtn(
            PPIcons.ellipsisVertical,
            label: 'Report or block ${post.author}',
            bg: Colors.transparent,
            bordered: false,
            onTap: () => showReport(context, author: post.author),
          ),
        ),
    ],
  );
}

/// Photo block: plant cut-out rising from a coloured panel.
class PostPhoto extends StatelessWidget {
  const PostPhoto(this.post, {super.key, this.height = 232});
  final Post post;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: post.imageBg,
      borderRadius: BorderRadius.circular(PP.radius),
    ),
    clipBehavior: Clip.antiAlias,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: post.imageBottom,
          height: post.imageHeight,
          child: PlantImg(post.image!, height: post.imageHeight),
        ),
      ],
    ),
  );
}

class PostCard extends StatelessWidget {
  const PostCard(this.post, {super.key});
  final Post post;

  void _open(BuildContext context) =>
      Navigator.of(context).pushNamed(R.communityPost);

  @override
  Widget build(BuildContext context) {
    final question = post.image == null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      decoration: cardDeco(radius: PP.radiusLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PostAuthor(post),
          const SizedBox(height: 12),
          if (question)
            Tap(
              onTap: () => _open(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: T(post.text, size: 18, height: 1.38),
              ),
            )
          else
            Tap(
              onTap: () => _open(context),
              label: 'Open ${post.author}’s post',
              child: PostPhoto(post),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              LikePill(count: post.likes, liked: post.liked),
              const SizedBox(width: 8),
              ActionPill(
                icon: PPIcons.messageCircle,
                label: '${post.comments}',
                semantic: '${post.comments} comments',
                onTap: () => _open(context),
              ),
              const Spacer(),
              ActionPill(
                icon: PPIcons.forward,
                label: 'Share',
                onTap: () => showSharePost(context, post),
              ),
            ],
          ),
          if (!question) ...[
            const SizedBox(height: 12),
            Tap(
              onTap: () => _open(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: T(post.text, height: 1.38),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
