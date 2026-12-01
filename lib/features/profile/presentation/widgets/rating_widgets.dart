import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

const ratingAccent = AppVisuals.accent;

class RatingEntry {
  const RatingEntry(this.place, this.name, this.xp, this.icon);
  final int place;
  final String name;
  final int xp;
  final IconData icon;
}

const ratingLeaders = <RatingEntry>[
  RatingEntry(1, 'КОТ', 2450, Icons.pets_rounded),
  RatingEntry(2, 'СОБАЧКА', 1950, Icons.pets_outlined),
  RatingEntry(3, 'КОТИК', 1900, Icons.cruelty_free_rounded),
];

const ratingOthers = <RatingEntry>[
  RatingEntry(4, 'НЕ ПОМНЮ ИМЯ', 1850, Icons.face_rounded),
  RatingEntry(5, 'МИСТЕР БИСТ', 1700, Icons.person_rounded),
  RatingEntry(6, 'ЕГОР КРИД', 980, Icons.face_6_rounded),
  RatingEntry(7, 'ИГОРЬ СИНЯК', 950, Icons.person_outline_rounded),
  RatingEntry(8, 'УРАЛЬСКИЕ ПЕЛЬМ...', 850, Icons.sentiment_satisfied_alt),
];

class RatingPodium extends StatelessWidget {
  const RatingPodium({super.key, this.compact = false});
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          flex: 10,
          child: _Leader(entry: ratingLeaders[1], compact: compact),
        ),
        Expanded(
          flex: compact ? 13 : 15,
          child: _Leader(entry: ratingLeaders[0], compact: compact),
        ),
        Expanded(
          flex: 10,
          child: _Leader(entry: ratingLeaders[2], compact: compact),
        ),
      ],
    );
  }
}

class _Leader extends StatelessWidget {
  const _Leader({required this.entry, required this.compact});
  final RatingEntry entry;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final first = entry.place == 1;
    final size = compact ? (first ? 76.0 : 54.0) : (first ? 134.0 : 90.0);
    final badgeColor = entry.place == 1
        ? const Color(0xFFFFA7CC)
        : entry.place == 2
        ? const Color(0xFFD9D9D9)
        : const Color(0xFFFFD527);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            CustomPaint(
              painter: first
                  ? _DashedCirclePainter(color: visuals.heading)
                  : null,
              child: SizedBox(
                width: size + (first ? 12 : 0),
                height: size + (first ? 12 : 0),
                child: Center(
                  child: Container(
                    width: size,
                    height: size,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: visuals.card,
                      border: first
                          ? null
                          : Border.all(color: visuals.heading, width: 1),
                    ),
                    child: Center(
                      child: Icon(
                        entry.icon,
                        size: size * .55,
                        color: ratingAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: -10,
              child: CircleAvatar(
                radius: compact ? 9 : 13,
                backgroundColor: badgeColor,
                child: Text(
                  '${entry.place}',
                  style: TextStyle(
                    color: entry.place == 1 ? ratingAccent : Colors.black,
                    fontSize: compact ? 10 : 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 5 : 10),
        Text(
          entry.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: visuals.heading,
            fontFamily: 'Russo One',
            fontSize: compact ? (first ? 16 : 10) : (first ? 25 : 17),
          ),
        ),
        SizedBox(height: compact ? 3 : 6),
        Text(
          '${entry.xp} XP',
          style: TextStyle(
            color: ratingAccent,
            fontWeight: FontWeight.w700,
            fontSize: compact ? 9 : 14,
          ),
        ),
      ],
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.shortestSide - 2) / 2;
    final bounds = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: radius,
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final dashSweep = 11 / radius;
    final step = 18 / radius;
    for (var angle = -math.pi / 2; angle < math.pi * 1.5; angle += step) {
      canvas.drawArc(bounds, angle, dashSweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter oldDelegate) =>
      oldDelegate.color != color;
}

class RatingPreview extends StatelessWidget {
  const RatingPreview({super.key});

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        children: [
          Container(
            width: 112,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: visuals.dark ? const Color(0xFF462134) : visuals.pill,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Ваше место',
                  style: TextStyle(color: ratingAccent, fontSize: 11),
                ),
                const SizedBox(height: 4),
                const Text(
                  '35 место',
                  style: TextStyle(
                    color: ratingAccent,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Divider(color: ratingAccent, height: 22),
                const Text(
                  'Ваш опыт',
                  style: TextStyle(color: ratingAccent, fontSize: 11),
                ),
                const SizedBox(height: 5),
                const Text(
                  '70 XP',
                  style: TextStyle(color: ratingAccent, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(child: RatingPodium(compact: true)),
        ],
      ),
    );
  }
}
