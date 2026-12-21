import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);
const _commentText =
    'Очень красивое место! Особенно вечером, когда включается подсветка. Рекомендую пройти на закате';

class CommentsScreen extends StatefulWidget {
  const CommentsScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  State<CommentsScreen> createState() => _CommentsScreenState();
}

class _CommentsScreenState extends State<CommentsScreen> {
  bool newestFirst = true;
  int _visibleRepliesCount = 0;
  bool lowerThreadExpanded = true;
  final Set<int> liked = {0, 3};
  final Map<int, List<String>> postedReplies = {};

  static const _threadReplies = <({String author, String date, String text, String likes})>[
    (
      author: 'Мистер Бист',
      date: '12 октября 2026',
      text: 'Полностью согласен! Особенно красиво со стороны смотровой площадки ближе к 8 вечера.',
      likes: '24',
    ),
    (
      author: 'Алина К.',
      date: '12 октября 2026',
      text: 'Мы ходили на выходных с друзьями — маршрут занял около часа, впечатления супер!',
      likes: '18',
    ),
    (
      author: 'Дмитрий В.',
      date: '13 октября 2026',
      text: 'Подтверждаю, подсветка стен просто топ, берите с собой термос.',
      likes: '11',
    ),
    (
      author: 'Лера М.',
      date: '13 октября 2026',
      text: 'А вечером ворота открыты или только снаружи гулять?',
      likes: '7',
    ),
  ];

  void _replyTo(int index, String name) {
    var draft = '';
    final visuals = AppVisuals.of(context);
    showFluidModalSheet<void>(
      context: context,
      barrierLabel: 'Закрыть ответ',
      builder: (sheetContext) => Material(
        color: Colors.transparent,
        child: SafeArea(
          top: false,
          child: Container(
            decoration: BoxDecoration(
              color: visuals.card,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 38,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: visuals.heading.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        autofocus: true,
                        style: TextStyle(color: visuals.heading),
                        onChanged: (value) => draft = value,
                        decoration: InputDecoration(hintText: 'Ответить $name'),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final message = draft.trim();
                        if (message.isEmpty) return;
                        setState(
                          () => postedReplies
                              .putIfAbsent(index, () => [])
                              .add(message),
                        );
                        Navigator.of(sheetContext).pop();
                      },
                      icon: const Icon(Icons.send_rounded, color: _pink),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final comments = newestFirst ? <int>[0, 1, 2] : <int>[2, 1, 0];

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'КОММЕНТАРИИ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: LayoutBuilder(
                    builder: (context, constraints) {
                      final isLandscape =
                          CustomBottomNavBar.isLandscapeDock(context);
                      final frameW = math.min(
                        constraints.maxWidth,
                        isLandscape ? 820.0 : 520.0,
                      );
                      // Соотношение к базовому макету Figma 440 px шириной.
                      final s = isLandscape ? 1.0 : frameW / 440.0;
                      final topLeft = 20.0 * s;
                      final topRight = 17.0 * s;
                      final listSide = 24.0 * s;
                      final backShadow = isDark
                          ? visuals.cardShadow
                          : const [
                              BoxShadow(
                                color: Color(0x40000000),
                                blurRadius: 4,
                              ),
                            ];

                      final frameLeft = (constraints.maxWidth - frameW) * 0.5;

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            padding: EdgeInsets.only(
                              top: 19.0 * s,
                              bottom: BottomNavClearance.of(context) + 18.0 * s,
                            ),
                            child: Center(
                              child: SizedBox(
                                width: frameW,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: topLeft + 40.0 * s,
                                        right: topRight,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          Flexible(
                                            child: PopupMenuButton<bool>(
                                              initialValue: newestFirst,
                                              onSelected: (value) => setState(
                                                () => newestFirst = value,
                                              ),
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(
                                                  value: true,
                                                  child: Text('Сначала новые'),
                                                ),
                                                PopupMenuItem(
                                                  value: false,
                                                  child: Text('Сначала старые'),
                                                ),
                                              ],
                                              child: Container(
                                                height: 33.74 * s,
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 14.0 * s,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? visuals.card.withValues(
                                                          alpha: 0.70,
                                                        )
                                                      : Colors.white.withValues(
                                                          alpha: 0.70,
                                                        ),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        10.0 * s,
                                                      ),
                                                  border: isDark
                                                      ? null
                                                      : Border.all(
                                                          color: const Color(
                                                            0xFFF9FAFB,
                                                          ),
                                                          width: 1,
                                                        ),
                                                  boxShadow: visuals.cardShadow,
                                                ),
                                                child: Row(
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: [
                                                    Flexible(
                                                      child: Text(
                                                        newestFirst
                                                            ? 'Сначала новые'
                                                            : 'Сначала старые',
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: TextStyle(
                                                          fontFamily: 'Arial',
                                                          color:
                                                              visuals.heading,
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          fontSize: 14.0 * s,
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 8.0 * s),
                                                    Icon(
                                                      Icons
                                                          .keyboard_arrow_down_rounded,
                                                      size: 18.0 * s,
                                                      color: visuals.heading,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 23.6 * s),
                                    Padding(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: listSide,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          for (final index in comments) ...[
                                            _CommentCard(
                                              s: s,
                                              own: index == 0,
                                              liked: liked.contains(index),
                                              onLike: () => setState(
                                                () => liked.contains(index)
                                                    ? liked.remove(index)
                                                    : liked.add(index),
                                              ),
                                              onReply: () => _replyTo(
                                                index,
                                                index == 0
                                                    ? 'Вы'
                                                    : 'Мистер Бист',
                                              ),
                                            ),
                                            for (
                                              var reply = 0;
                                              reply <
                                                  (postedReplies[index]
                                                          ?.length ??
                                                      0);
                                              reply++
                                            )
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  left: 21.0 * s,
                                                  right: 5.0 * s,
                                                  top: 12.0 * s,
                                                ),
                                                child: _CommentCard(
                                                  s: s,
                                                  own: true,
                                                  nested: true,
                                                  text: postedReplies[index]![
                                                      reply],
                                                  likesLabel: '0',
                                                  liked: liked.contains(
                                                    1000 + index * 100 + reply,
                                                  ),
                                                  onLike: () => setState(() {
                                                    final key =
                                                        1000 +
                                                        index * 100 +
                                                        reply;
                                                    liked.contains(key)
                                                        ? liked.remove(key)
                                                        : liked.add(key);
                                                  }),
                                                  onReply: () =>
                                                      _replyTo(index, 'Вы'),
                                                ),
                                              ),
                                            if (index == 1) ...[
                                              for (
                                                var reply = 0;
                                                reply < _threadReplies.length;
                                                reply++
                                              )
                                                FluidCollapsible(
                                                  key: ValueKey<String>(
                                                    'thread_reply_$reply',
                                                  ),
                                                  visible:
                                                      reply <
                                                      _visibleRepliesCount,
                                                  child: Padding(
                                                    padding: EdgeInsets.only(
                                                      left: 21.0 * s,
                                                      right: 5.0 * s,
                                                      top: 12.0 * s,
                                                      bottom: 5.0 * s,
                                                    ),
                                                    child: _CommentCard(
                                                      s: s,
                                                      nested: true,
                                                      authorName:
                                                          _threadReplies[reply]
                                                              .author,
                                                      dateLabel:
                                                          _threadReplies[reply]
                                                              .date,
                                                      text:
                                                          _threadReplies[reply]
                                                              .text,
                                                      likesLabel:
                                                          _threadReplies[reply]
                                                              .likes,
                                                      liked: liked.contains(
                                                        10 + reply,
                                                      ),
                                                      onLike: () => setState(
                                                        () =>
                                                            liked.contains(
                                                              10 + reply,
                                                            )
                                                            ? liked.remove(
                                                                10 + reply,
                                                              )
                                                            : liked.add(
                                                                10 + reply,
                                                              ),
                                                      ),
                                                      onReply: () => _replyTo(
                                                        index,
                                                        _threadReplies[reply]
                                                            .author,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top:
                                                      (_visibleRepliesCount > 0
                                                          ? 9
                                                          : 12) *
                                                      s,
                                                  right: 16.0 * s,
                                                  bottom: 24.0 * s,
                                                ),
                                                child: Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: Wrap(
                                                    alignment: WrapAlignment.end,
                                                    crossAxisAlignment:
                                                        WrapCrossAlignment
                                                            .center,
                                                    spacing: 14.0 * s,
                                                    runSpacing: 6.0 * s,
                                                    children: [
                                                      if (_visibleRepliesCount >
                                                              0 &&
                                                          _visibleRepliesCount <
                                                              _threadReplies
                                                                  .length)
                                                        GestureDetector(
                                                          onTap: () => setState(
                                                            () =>
                                                                _visibleRepliesCount =
                                                                    0,
                                                          ),
                                                          behavior:
                                                              HitTestBehavior
                                                                  .opaque,
                                                          child: Text(
                                                            'Скрыть',
                                                            style: TextStyle(
                                                              fontFamily:
                                                                  'Arial',
                                                              fontSize:
                                                                  13.0 * s,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700,
                                                              color: const Color(
                                                                0xFF888888,
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      _ThreadToggleButton(
                                                        s: s,
                                                        label:
                                                            _visibleRepliesCount ==
                                                                0
                                                            ? 'Посмотреть ${_threadReplies.length} ответа'
                                                            : _visibleRepliesCount <
                                                                  _threadReplies
                                                                      .length
                                                            ? 'Посмотреть ещё ${_threadReplies.length - _visibleRepliesCount} ответа'
                                                            : 'Скрыть',
                                                        expanded:
                                                            _visibleRepliesCount >=
                                                            _threadReplies
                                                                .length,
                                                        onTap: () => setState(() {
                                                          if (_visibleRepliesCount >=
                                                              _threadReplies
                                                                  .length) {
                                                            _visibleRepliesCount =
                                                                0;
                                                          } else {
                                                            _visibleRepliesCount =
                                                                (_visibleRepliesCount +
                                                                        2)
                                                                    .clamp(
                                                                      0,
                                                                      _threadReplies
                                                                          .length,
                                                                    );
                                                          }
                                                        }),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                            if (index == 2) ...[
                                              FluidCollapsible(
                                                visible: lowerThreadExpanded,
                                                child: Padding(
                                                  padding: EdgeInsets.only(
                                                    left: 21.0 * s,
                                                    right: 5.0 * s,
                                                    top: 12.0 * s,
                                                    bottom: 5.0 * s,
                                                  ),
                                                  child: _CommentCard(
                                                    s: s,
                                                    nested: true,
                                                    liked: liked.contains(3),
                                                    onLike: () => setState(
                                                      () => liked.contains(3)
                                                          ? liked.remove(3)
                                                          : liked.add(3),
                                                    ),
                                                    onReply: () => _replyTo(
                                                      index,
                                                      'Мистер Бист',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Padding(
                                                padding: EdgeInsets.only(
                                                  top:
                                                      (lowerThreadExpanded
                                                          ? 9
                                                          : 12) *
                                                      s,
                                                  right: 16.0 * s,
                                                  bottom: 24.0 * s,
                                                ),
                                                child: Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: _ThreadToggleButton(
                                                    s: s,
                                                    label: lowerThreadExpanded
                                                        ? 'Скрыть'
                                                        : 'Посмотреть ответ',
                                                    expanded:
                                                        lowerThreadExpanded,
                                                    onTap: () => setState(
                                                      () =>
                                                          lowerThreadExpanded =
                                                              !lowerThreadExpanded,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                            if (index == 0)
                                              SizedBox(height: 24.0 * s),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: frameLeft + topLeft,
                            top: 19.0 * s,
                            child: PressScale(
                              onTap: widget.onBack,
                              pressedScale: 0.92,
                              child: Container(
                                width: 32.0 * s,
                                height: 32.0 * s,
                                decoration: BoxDecoration(
                                  color: visuals.card,
                                  borderRadius: BorderRadius.circular(5.0 * s),
                                  boxShadow: backShadow,
                                ),
                                alignment: const Alignment(-0.12, 0),
                                child: CustomPaint(
                                  size: Size(11.23 * s, 16.84 * s),
                                  painter: _BackChevronPainter(
                                    color: visuals.heading,
                                    strokeWidth: 2.0 * s,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThreadToggleButton extends StatelessWidget {
  const _ThreadToggleButton({
    required this.s,
    required this.label,
    required this.expanded,
    required this.onTap,
  });

  final double s;
  final String label;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 33.0 * s,
            height: 1.0,
            color: const Color(0xFF888888),
          ),
          SizedBox(width: 8.0 * s),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: 14.0 * s,
                height: 16 / 14,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF888888),
              ),
            ),
          ),
          SizedBox(width: 8.0 * s),
          Icon(
            expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
            size: 16.0 * s,
            color: const Color(0xFF888888),
          ),
        ],
      ),
    );
  }
}

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.s,
    required this.liked,
    required this.onLike,
    required this.onReply,
    this.own = false,
    this.nested = false,
    this.authorName,
    this.dateLabel = '12 октября 2026',
    this.text = _commentText,
    this.likesLabel = '15.6к',
  });

  final double s;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final bool own;
  final bool nested;
  final String? authorName;
  final String dateLabel;
  final String text;
  final String likesLabel;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final cardBg = own && !isDark ? const Color(0xFFF7D6E3) : visuals.card;
    final avatarSize = (nested ? 32.0 : 42.0) * s;
    final mutedText = visuals.heading.withValues(alpha: 0.50);

    return RepaintBoundary(
      child: Container(
        padding: EdgeInsets.fromLTRB(
          12.0 * s,
          12.0 * s,
          15.0 * s,
          (nested ? 12.0 : 14.0) * s,
        ),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15.0 * s),
          boxShadow: visuals.cardShadow,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: avatarSize,
              height: avatarSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFD9D9D9),
                border: own ? Border.all(color: _pink, width: 2.0 * s) : null,
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                own ? AppAssets.profileAvatarSample : AppAssets.ratingRow5,
                fit: BoxFit.cover,
                cacheWidth: 160,
                gaplessPlayback: true,
              ),
            ),
          SizedBox(width: (nested ? 12.0 : 16.0) * s),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        own ? 'Вы' : (authorName ?? 'Мистер Бист'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Arial',
                          color: own ? _pink : visuals.heading,
                          fontWeight: FontWeight.w700,
                          fontSize: (nested ? 14.0 : 16.0) * s,
                          height: 16 / (nested ? 14 : 16),
                        ),
                      ),
                    ),
                    Text(
                      dateLabel,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        color: mutedText,
                        fontWeight: FontWeight.w500,
                        fontSize: (nested ? 10.0 : 12.0) * s,
                        height: 16 / (nested ? 10 : 12),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.0 * s),
                Text(
                  text,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    color: visuals.heading,
                    fontSize: (nested ? 12.0 : 14.0) * s,
                    height: 16 / (nested ? 12 : 14),
                  ),
                ),
                SizedBox(height: 12.0 * s),
                Row(
                  children: [
                    GestureDetector(
                      onTap: onLike,
                      child: Row(
                        children: [
                          Icon(
                            Icons.favorite,
                            size: (nested ? 22.0 : 24.0) * s,
                            color: liked
                                ? const Color(0xFFE56999)
                                : const Color(0xFF888888),
                          ),
                          SizedBox(width: 4.0 * s),
                          Text(
                            likesLabel,
                            style: TextStyle(
                              fontFamily: 'Arial',
                              color: liked ? _pink : const Color(0xFF808080),
                              fontWeight: FontWeight.w700,
                              fontSize: (nested ? 10.0 : 12.0) * s,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 32.0 * s),
                    GestureDetector(
                      onTap: onReply,
                      child: Text(
                        'Ответить',
                        style: TextStyle(
                          fontFamily: 'Arial',
                          color: mutedText,
                          fontWeight: FontWeight.w500,
                          fontSize: (nested ? 10.0 : 12.0) * s,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.85, size.height * 0.1)
      ..lineTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.9);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BackChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
