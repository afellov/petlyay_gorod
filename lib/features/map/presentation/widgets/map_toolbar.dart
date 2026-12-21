import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';

class MapSearchToolbar extends StatelessWidget {
  const MapSearchToolbar({
    super.key,
    required this.r,
    required this.isLandscape,
    required this.selectedCategory,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.query,
    required this.visibleCount,
    required this.onToggleSearch,
    required this.onToggleFilter,
    required this.onCategorySelected,
    required this.onQueryChanged,
    required this.onClearQuery,
  });

  final AppResponsive r;
  final bool isLandscape;
  final String selectedCategory;
  final bool searchOpen;
  final bool nearbyOnly;
  final String query;
  final int visibleCount;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleFilter;
  final ValueChanged<String> onCategorySelected;
  final ValueChanged<String> onQueryChanged;
  final VoidCallback onClearQuery;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final tasksChip = _MapCategoryTool(
      r: r,
      label: 'Задания',
      selected: selectedCategory == 'ЗАДАНИЯ',
      onTap: () => onCategorySelected('ЗАДАНИЯ'),
    );
    final partnersChip = _MapCategoryTool(
      r: r,
      label: 'Партнёры',
      selected: selectedCategory == 'ПАРТНЁРЫ',
      onTap: () => onCategorySelected('ПАРТНЁРЫ'),
    );

    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _MapIconTool(
                r: r,
                asset: AppAssets.search,
                label: 'Поиск',
                selected: searchOpen,
                onTap: onToggleSearch,
              ),
              SizedBox(width: isLandscape ? 10.0 : r.x(12)),
              _MapIconTool(
                r: r,
                asset: AppAssets.filter,
                label: 'Фильтры',
                selected: nearbyOnly,
                onTap: onToggleFilter,
              ),
              if (isLandscape) ...[
                const Spacer(),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 108,
                    maxWidth: 138,
                  ),
                  child: tasksChip,
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(
                    minWidth: 108,
                    maxWidth: 138,
                  ),
                  child: partnersChip,
                ),
              ] else ...[
                SizedBox(width: r.x(14)),
                Expanded(child: tasksChip),
                SizedBox(width: r.x(12)),
                Expanded(child: partnersChip),
              ],
            ],
          ),
          if (nearbyOnly) ...[
            SizedBox(height: r.y(6)),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: r.x(10),
                  vertical: r.y(4),
                ),
                decoration: BoxDecoration(
                  color: visuals.card.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppVisuals.accent.withValues(alpha: 0.45),
                  ),
                ),
                child: Text(
                  'Рядом до 1.2 км · Найдено: $visibleCount',
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(11),
                    fontWeight: FontWeight.w700,
                    color: visuals.accentText,
                  ),
                ),
              ),
            ),
          ],
          if (searchOpen) ...[
            SizedBox(height: r.y(8)),
            Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isLandscape ? 440.0 : double.infinity,
                ),
                child: Material(
                  color: visuals.card,
                  borderRadius: BorderRadius.circular(r.s(14)),
                  elevation: 3,
                  child: TextField(
                    onChanged: onQueryChanged,
                    style: TextStyle(
                      color: visuals.heading,
                      fontSize: r.f(14),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Поиск на карте… ($visibleCount)',
                      prefixIcon: Icon(Icons.search, size: r.s(22)),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              onPressed: onClearQuery,
                              icon: Icon(Icons.close_rounded, size: r.s(18)),
                            )
                          : null,
                      border: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(
                        vertical: r.y(12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MapIconTool extends StatelessWidget {
  const _MapIconTool({
    required this.r,
    required this.asset,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppResponsive r;
  final String asset;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: r.x(50),
          height: r.y(40),
          alignment: Alignment.center,
          decoration: _toolDecoration(
            context,
            r: r,
            selected: selected,
            radius: 15,
          ),
          child: SvgPicture.asset(
            asset,
            width: r.s(24),
            height: r.s(24),
            colorFilter: ColorFilter.mode(
              selected ? AppVisuals.accent : theme.colorScheme.onSurface,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

class _MapCategoryTool extends StatelessWidget {
  const _MapCategoryTool({
    required this.r,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final AppResponsive r;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visuals = AppVisuals.of(context);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: r.y(36),
          alignment: Alignment.center,
          decoration: _toolDecoration(
            context,
            r: r,
            selected: selected,
            radius: 10,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(14),
              fontWeight: FontWeight.w700,
              color: selected
                  ? visuals.accentText
                  : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

BoxDecoration _toolDecoration(
  BuildContext context, {
  required AppResponsive r,
  required bool selected,
  double radius = 14,
}) {
  final visuals = AppVisuals.of(context);
  final theme = Theme.of(context);
  return BoxDecoration(
    color: selected
        ? (visuals.dark ? const Color(0xFF462134) : visuals.pill)
        : visuals.card,
    borderRadius: BorderRadius.circular(r.s(radius)),
    border: Border.all(
      color: theme.colorScheme.onSurface.withValues(alpha: .1),
    ),
    boxShadow: visuals.dark
        ? null
        : [BoxShadow(color: visuals.shadow, blurRadius: 4)],
  );
}
