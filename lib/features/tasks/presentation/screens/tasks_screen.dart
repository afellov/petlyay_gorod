import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_widgets.dart';
import 'package:walk_city/features/tasks/data/task_routes.dart';
import 'package:walk_city/features/tasks/presentation/widgets/mission_content.dart';
import 'package:walk_city/features/tasks/presentation/widgets/random_markers_banner.dart';
import 'package:walk_city/features/tasks/presentation/widgets/route_preview_card.dart';
import 'package:walk_city/features/tasks/presentation/widgets/task_search_filters.dart';
import 'package:walk_city/features/tasks/presentation/widgets/tasks_tabs.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({
    super.key,
    this.onOpenMap,
    this.onOpenEvraz,
    this.onOpenShop,
  });

  final VoidCallback? onOpenMap;
  final VoidCallback? onOpenEvraz;
  final VoidCallback? onOpenShop;

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  bool _showMissions = false;
  bool _showSearch = false;
  bool _nearbyOnly = false;
  bool _fastOnly = false;
  String _query = '';

  bool get _showEvrazCard {
    if (_query.isEmpty) return true;
    final q = _query.toLowerCase();
    return 'металлургический код'.contains(q) ||
        'евраз'.contains(q) ||
        'пройди маршрут по достопримечательностям евраза'.contains(q);
  }

  List<MissionPreview> get _filteredMissions {
    return defaultMissions.where((m) {
      if (_fastOnly && m.venue == 'БАРДАК') return false;
      if (_nearbyOnly && m.venue == 'SURF COFFEE') return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!m.title.toLowerCase().contains(q) &&
            !m.description.toLowerCase().contains(q) &&
            !m.venue.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<RoutePreview> get _filteredRoutes {
    return figmaTaskRoutes.where((r) {
      if (_fastOnly && r.difficulty == 'Сложный') return false;
      if (_nearbyOnly && r.difficulty == 'Средний') return false;
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!r.title.toLowerCase().contains(q) &&
            !r.summary.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  void _startRouteOnMap(String spotId) {
    AppProgressController.instance.requestOpenSpotOnMap(
      spotId,
      autoStartRoute: true,
    );
    widget.onOpenMap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;
    final scale = r.scale;
    final routes = _filteredRoutes;
    final missions = _filteredMissions;
    final progress = AppProgressController.instance;

    return Scaffold(
      backgroundColor: AppVisuals.of(context).page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ЗАДАНИЯ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1140),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: SingleChildScrollView(
                                padding: EdgeInsets.fromLTRB(
                                  sidePad,
                                  r.y(32) + r.y(40) + r.y(24),
                                  sidePad,
                                  BottomNavClearance.of(context) + r.y(14),
                                ),
                                child: SharedAxisSwitcher(
                                  axisIndex: _showMissions ? 1 : 0,
                                  child: Column(
                                    key: ValueKey<bool>(_showMissions),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      if (_showMissions)
                                        MissionBanner(
                                          r: r,
                                          onSpendPoints: widget.onOpenShop,
                                        )
                                      else
                                        RandomMarkersBanner(
                                          r: r,
                                          onFindMarkers: widget.onOpenMap,
                                        ),
                                      SizedBox(height: r.y(24)),
                                      Padding(
                                        padding: EdgeInsets.only(left: r.x(3)),
                                        child: TaskSearchFilters(
                                          r: r,
                                          searchOpen: _showSearch,
                                          nearbyOnly: _nearbyOnly,
                                          fastOnly: _fastOnly,
                                          onToggleSearch: () => setState(() {
                                            _showSearch = !_showSearch;
                                            if (!_showSearch) _query = '';
                                          }),
                                          onResetFilters: () => setState(() {
                                            _nearbyOnly = false;
                                            _fastOnly = false;
                                          }),
                                          onToggleNearby: () => setState(
                                            () => _nearbyOnly = !_nearbyOnly,
                                          ),
                                          onToggleFast: () => setState(
                                            () => _fastOnly = !_fastOnly,
                                          ),
                                        ),
                                      ),
                                      FluidCollapsible(
                                        visible: _showSearch,
                                        duration: AppMotion.expand,
                                        child: Padding(
                                          padding: EdgeInsets.only(
                                            top: 10 * scale,
                                          ),
                                          child: TextField(
                                            onChanged: (v) =>
                                                setState(() => _query = v),
                                            style: TextStyle(
                                              color: AppVisuals.of(
                                                context,
                                              ).heading,
                                            ),
                                            decoration: InputDecoration(
                                              hintText: _showMissions
                                                  ? 'Поиск миссий…'
                                                  : 'Поиск маршрутов…',
                                              prefixIcon: const Icon(
                                                Icons.search,
                                              ),
                                              isDense: true,
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(height: r.y(12)),
                                      if (_showMissions)
                                        MissionList(
                                          r: r,
                                          missions: missions,
                                          onOpenMap: widget.onOpenMap,
                                        )
                                      else
                                        ListenableBuilder(
                                          listenable: progress,
                                          builder: (context, _) =>
                                              LayoutBuilder(
                                            builder: (context, constraints) {
                                              final gap = r.y(12);
                                              final twoCols =
                                                  constraints.maxWidth >= 720.0;
                                              final itemW = twoCols
                                                  ? (constraints.maxWidth -
                                                          gap -
                                                          1.0) /
                                                      2
                                                  : constraints.maxWidth;
                                              return Wrap(
                                                spacing: gap,
                                                runSpacing: gap,
                                                children: [
                                                  if (_showEvrazCard)
                                                    SizedBox(
                                                      width: twoCols
                                                          ? constraints.maxWidth
                                                          : itemW,
                                                      child: EvrazTaskCard(
                                                        r: r,
                                                        onStart:
                                                            widget.onOpenEvraz ??
                                                                widget
                                                                    .onOpenMap ??
                                                                () {},
                                                      ),
                                                    ),
                                                  for (final route in routes)
                                                    SizedBox(
                                                      width: itemW,
                                                      child: RoutePreviewCard(
                                                        route: route,
                                                        r: r,
                                                        favorite: progress
                                                            .isSpotFavorite(
                                                              route.spotId,
                                                            ),
                                                        onToggleFavorite: () =>
                                                            progress
                                                                .toggleFavoriteSpot(
                                                                  route.spotId,
                                                                ),
                                                        onStart: () =>
                                                            _startRouteOnMap(
                                                              route.spotId,
                                                            ),
                                                      ),
                                                    ),
                                                ],
                                              );
                                            },
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: Stack(
                                children: [
                                  Positioned.fill(
                                    child: IgnorePointer(
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              AppVisuals.of(context).page
                                                  .withValues(alpha: 0.82),
                                              AppVisuals.of(context).page
                                                  .withValues(alpha: 0.38),
                                              AppVisuals.of(context).page
                                                  .withValues(alpha: 0.0),
                                            ],
                                            stops: const [0.0, 0.55, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.fromLTRB(
                                      sidePad,
                                      r.y(32),
                                      sidePad,
                                      r.y(16),
                                    ),
                                    child: TasksTabs(
                                      r: r,
                                      showMissions: _showMissions,
                                      onSelect: (value) =>
                                          setState(() => _showMissions = value),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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
