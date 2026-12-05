import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/features/profile/presentation/widgets/rating_widgets.dart';

class RatingScreen extends StatelessWidget {
  const RatingScreen({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'РЕЙТИНГ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 130),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: visuals.dark
                              ? const Color(0xFF2D2530)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(6),
                          elevation: visuals.dark ? 0 : 2,
                          shadowColor: Colors.black.withValues(alpha: .25),
                          child: InkWell(
                            onTap: onBack,
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              width: 32,
                              height: 32,
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 20,
                                color: visuals.heading,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const RatingPodium(),
                      const SizedBox(height: 16),
                      for (final entry in ratingOthers) ...[
                        _RatingRow(entry: entry),
                        const SizedBox(height: 7),
                      ],
                      const _RatingRow(
                        entry: RatingEntry(
                          35,
                          'NAME',
                          70,
                          Icons.person_rounded,
                        ),
                        currentUser: true,
                      ),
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

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.entry, this.currentUser = false});
  final RatingEntry entry;
  final bool currentUser;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(11),
        border: currentUser
            ? Border.all(color: ratingAccent.withValues(alpha: .65))
            : null,
        boxShadow: currentUser
            ? [
                BoxShadow(
                  color: ratingAccent.withValues(alpha: .5),
                  blurRadius: 6,
                  spreadRadius: 2,
                ),
              ]
            : [BoxShadow(color: visuals.shadow, blurRadius: 4)],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '${entry.place}',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: visuals.heading,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 17,
            backgroundColor: visuals.dark
                ? const Color(0xFF462134)
                : visuals.pill,
            child: Icon(entry.icon, color: ratingAccent, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: visuals.heading,
                          fontFamily: 'Russo One',
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (currentUser)
                      const Text(
                        ' (ВЫ)',
                        style: TextStyle(
                          color: ratingAccent,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.xp} XP',
                  style: const TextStyle(
                    color: ratingAccent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: visuals.heading),
        ],
      ),
    );
  }
}
