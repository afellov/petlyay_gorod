import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

class ProfileStatsCard extends StatelessWidget {
  final int tasksCompleted;
  final double kmPassed;

  const ProfileStatsCard({
    super.key,
    this.tasksCompleted = 0,
    this.kmPassed = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final r = AppResponsive(context);
    return Container(
      padding: EdgeInsets.symmetric(vertical: r.y(10)),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(r.s(10)),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: [
          BoxShadow(color: AppVisuals.of(context).shadow, blurRadius: 4),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              children: [
                Text(
                  'Выполнено заданий',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(12),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.y(4)),
                Text(
                  '$tasksCompleted',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(17),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1.5,
            height: r.y(36),
            color: Colors.grey.shade300,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'Пройдено километров',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(12),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: r.y(4)),
                Text(
                  kmPassed.toStringAsFixed(kmPassed % 1 == 0 ? 0 : 1),
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(17),
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
