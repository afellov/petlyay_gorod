import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';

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
  bool repliesExpanded = false;
  bool lowerThreadExpanded = true;
  final Set<int> liked = {0, 3};
  final Map<int, List<String>> postedReplies = {};

  void _replyTo(int index, String name) {
    var draft = '';
    final visuals = AppVisuals.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: visuals.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.viewInsetsOf(sheetContext).bottom + 16,
        ),
        child: Row(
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
                  () => postedReplies.putIfAbsent(index, () => []).add(message),
                );
                Navigator.of(sheetContext).pop();
              },
              icon: const Icon(Icons.send_rounded, color: AppVisuals.accent),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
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
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 128),
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton.filledTonal(
                            onPressed: widget.onBack,
                            icon: const Icon(Icons.arrow_back_ios_new_rounded),
                            style: IconButton.styleFrom(
                              backgroundColor: visuals.card,
                              foregroundColor: visuals.heading,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(7),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: PopupMenuButton<bool>(
                              initialValue: newestFirst,
                              onSelected: (value) =>
                                  setState(() => newestFirst = value),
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
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 9,
                                ),
                                decoration: BoxDecoration(
                                  color: visuals.card,
                                  borderRadius: BorderRadius.circular(10),
                                  boxShadow: [
                                    BoxShadow(
                                      color: visuals.shadow,
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        newestFirst
                                            ? 'Сначала новые'
                                            : 'Сначала старые',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: visuals.heading,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Icon(
                                      Icons.keyboard_arrow_down,
                                      color: visuals.heading,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      for (final index in comments) ...[
                        _CommentCard(
                          index: index,
                          own: index == 0,
                          liked: liked.contains(index),
                          onLike: () => setState(
                            () => liked.contains(index)
                                ? liked.remove(index)
                                : liked.add(index),
                          ),
                          onReply: () => _replyTo(
                            index,
                            index == 0 ? 'Вы' : 'Мистер Бист',
                          ),
                        ),
                        for (
                          var reply = 0;
                          reply < (postedReplies[index]?.length ?? 0);
                          reply++
                        )
                          Padding(
                            padding: const EdgeInsets.only(left: 20, top: 10),
                            child: _CommentCard(
                              index: -1,
                              own: true,
                              nested: true,
                              text: postedReplies[index]![reply],
                              likesLabel: '0',
                              liked: liked.contains(1000 + index * 100 + reply),
                              onLike: () => setState(() {
                                final key = 1000 + index * 100 + reply;
                                liked.contains(key)
                                    ? liked.remove(key)
                                    : liked.add(key);
                              }),
                              onReply: () => _replyTo(index, 'Вы'),
                            ),
                          ),
                        if (index == 1)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: TextButton.icon(
                              onPressed: () => setState(
                                () => repliesExpanded = !repliesExpanded,
                              ),
                              icon: Icon(
                                repliesExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                              ),
                              label: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  repliesExpanded
                                      ? 'Скрыть'
                                      : '—  Посмотреть 4 ответа',
                                ),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: visuals.muted,
                              ),
                            ),
                          ),
                        if (index == 1 && repliesExpanded)
                          for (var reply = 0; reply < 4; reply++)
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 20,
                                bottom: 10,
                              ),
                              child: _CommentCard(
                                index: 10 + reply,
                                nested: true,
                                liked: liked.contains(10 + reply),
                                onLike: () => setState(
                                  () => liked.contains(10 + reply)
                                      ? liked.remove(10 + reply)
                                      : liked.add(10 + reply),
                                ),
                                onReply: () => _replyTo(index, 'Мистер Бист'),
                              ),
                            ),
                        if (index == 2 && lowerThreadExpanded) ...[
                          Padding(
                            padding: const EdgeInsets.only(left: 20, top: 10),
                            child: _CommentCard(
                              index: 3,
                              nested: true,
                              liked: liked.contains(3),
                              onLike: () => setState(
                                () => liked.contains(3)
                                    ? liked.remove(3)
                                    : liked.add(3),
                              ),
                              onReply: () => _replyTo(index, 'Мистер Бист'),
                            ),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () =>
                                  setState(() => lowerThreadExpanded = false),
                              label: const Text('Скрыть'),
                              icon: const Icon(Icons.keyboard_arrow_up),
                              style: TextButton.styleFrom(
                                foregroundColor: visuals.muted,
                              ),
                            ),
                          ),
                        ],
                        if (index == 2 && !lowerThreadExpanded)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () =>
                                  setState(() => lowerThreadExpanded = true),
                              child: const Text('Показать ответ'),
                            ),
                          ),
                        if (index != 1) const SizedBox(height: 18),
                      ],
                    ],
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

class _CommentCard extends StatelessWidget {
  const _CommentCard({
    required this.index,
    required this.liked,
    required this.onLike,
    required this.onReply,
    this.own = false,
    this.nested = false,
    this.text = _commentText,
    this.likesLabel = '15.6к',
  });
  final int index;
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onReply;
  final bool own;
  final bool nested;
  final String text;
  final String likesLabel;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: EdgeInsets.all(nested ? 10 : 12),
      decoration: BoxDecoration(
        color: own
            ? visuals.dark
                  ? const Color(0xFF462134)
                  : const Color(0xFFF8D7E5)
            : visuals.card,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: nested ? 17 : 20,
            backgroundColor: visuals.dark
                ? const Color(0xFF462134)
                : visuals.pill,
            child: Icon(
              own ? Icons.person_rounded : Icons.face_rounded,
              color: AppVisuals.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        own ? 'Вы' : 'Мистер Бист',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: own ? AppVisuals.accent : visuals.heading,
                          fontWeight: FontWeight.w800,
                          fontSize: nested ? 13 : 15,
                        ),
                      ),
                    ),
                    Text(
                      '12 октября 2026',
                      style: TextStyle(
                        color: visuals.muted,
                        fontSize: nested ? 9 : 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  text,
                  style: TextStyle(
                    color: visuals.heading,
                    fontSize: nested ? 11 : 12,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    InkWell(
                      onTap: onLike,
                      child: Row(
                        children: [
                          Icon(
                            Icons.favorite,
                            size: 18,
                            color: liked ? AppVisuals.accent : visuals.muted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            likesLabel,
                            style: TextStyle(
                              color: liked ? AppVisuals.accent : visuals.muted,
                              fontWeight: FontWeight.w700,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 25),
                    InkWell(
                      onTap: onReply,
                      child: Text(
                        'Ответить',
                        style: TextStyle(color: visuals.muted, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
