import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/tasks/presentation/widgets/mission_content.dart';

const _pink = Color(0xFFDC3978);
const _darkTaskSurface = Color(0xFF462134);

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key, this.onOpenMap, this.onOpenShop});

  final VoidCallback? onOpenMap;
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
  final Set<int> _favorites = {1};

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

  List<_RoutePreview> get _filteredRoutes {
    return _figmaRoutes.where((r) {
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

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;
    final scale = r.scale;
    final routes = _filteredRoutes;
    final missions = _filteredMissions;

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
                          child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 280),
                          reverseDuration: const Duration(milliseconds: 220),
                          switchInCurve: kFluidCurve,
                          switchOutCurve: Curves.easeInCubic,
                          child: Column(
                            key: ValueKey<bool>(_showMissions),
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (_showMissions)
                                MissionBanner(
                                  r: r,
                                  onSpendPoints: widget.onOpenShop,
                                )
                              else
                                _RandomMarkersBanner(
                                  r: r,
                                  onFindMarkers: widget.onOpenMap,
                                ),
                              SizedBox(height: r.y(24)),
                              Padding(
                                padding: EdgeInsets.only(left: r.x(3)),
                                child: _SearchFilters(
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
                                  onToggleFast: () =>
                                      setState(() => _fastOnly = !_fastOnly),
                                ),
                              ),
                              AnimatedSize(
                                duration: const Duration(milliseconds: 240),
                                curve: kFluidCurve,
                                child: _showSearch
                                    ? Padding(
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
                                      )
                                    : const SizedBox.shrink(),
                              ),
                              SizedBox(height: r.y(12)),
                              if (_showMissions)
                                MissionList(
                                  r: r,
                                  missions: missions,
                                  onOpenMap: widget.onOpenMap,
                                )
                              else
                                for (var i = 0; i < routes.length; i++) ...[
                                  _RouteCard(
                                    route: routes[i],
                                    r: r,
                                    favorite: _favorites.contains(i),
                                    onToggleFavorite: () => setState(
                                      () => _favorites.contains(i)
                                          ? _favorites.remove(i)
                                          : _favorites.add(i),
                                    ),
                                    onStart: widget.onOpenMap,
                                  ),
                                  if (i < routes.length - 1)
                                    SizedBox(height: r.y(12)),
                                ],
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
                              child: _Tabs(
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
            ],
          ),
        ],
      ),
    );
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({
    required this.r,
    required this.showMissions,
    required this.onSelect,
  });
  final AppResponsive r;
  final bool showMissions;
  final ValueChanged<bool> onSelect;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _GlassTaskTab(
          label: 'Маршруты',
          r: r,
          selected: !showMissions,
          onTap: () => onSelect(false),
        ),
      ),
      SizedBox(width: r.x(12)),
      Expanded(
        child: _GlassTaskTab(
          label: 'Миссии',
          r: r,
          selected: showMissions,
          onTap: () => onSelect(true),
        ),
      ),
    ],
  );
}

class _GlassTaskTab extends StatelessWidget {
  const _GlassTaskTab({
    required this.label,
    required this.r,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final AppResponsive r;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = visuals.dark
        ? (selected
              ? visuals.pill.withValues(alpha: .70)
              : const Color(0xFF2F2930).withValues(alpha: .70))
        : (selected
              ? visuals.pill.withValues(alpha: .70)
              : Colors.white.withValues(alpha: .80));

    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(50)),
        fillColor: fillColor,
        frostBlur: 5.0,
        refraction: false,
        child: SizedBox(
          height: r.y(40),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              curve: kFluidCurve,
              style: TextStyle(
                fontFamily: 'Arial',
                fontWeight: FontWeight.w700,
                fontSize: r.f(17),
                height: 22 / 17,
                color: selected ? _pink : visuals.heading,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

const _mapAssetLight = 'assets/images/tasks/route_map.png';
const _mapAssetDark = 'assets/images/tasks/route_map_dark.png';

class _RandomMarkersBanner extends StatelessWidget {
  const _RandomMarkersBanner({required this.r, this.onFindMarkers});
  final AppResponsive r;
  final VoidCallback? onFindMarkers;
  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      width: double.infinity,
      height: r.y(152),
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(context, r.s(20)),
      child: LayoutBuilder(
        builder: (context, bounds) {
          final textWidth = (bounds.maxWidth * 0.54).clamp(0.0, r.x(191));
          return Stack(
            children: [
              Positioned(
                right: -r.x(1.7),
                top: -r.y(1),
                width: r.x(211.7),
                height: r.y(153.3),
                child: IgnorePointer(
                  child: Image.asset(
                    AppAssets.bannerSplatter,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Positioned(
                right: r.x(11),
                top: r.y(11),
                bottom: r.y(11),
                width: r.x(126),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(r.s(11)),
                  child: Image.asset(
                    isDark ? _mapAssetDark : _mapAssetLight,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _MapArtworkPlaceholder(),
                  ),
                ),
              ),
              Positioned(
                left: r.x(14),
                top: r.y(18),
                right: r.x(140),
                child: Text(
                  'Случайные метки',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(20),
                    height: 22 / 20,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
              ),
              Positioned(
                left: r.x(14),
                top: r.y(52),
                width: textWidth,
                child: Text(
                  'Ищите случайные метки на карте города и получайте награды за каждую пройденную точку!',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(12),
                    height: 16 / 12,
                    color: isDark
                        ? const Color(0xFFE8E3E6)
                        : const Color(0xFF4C4C4C),
                  ),
                ),
              ),
              Positioned(
                left: r.x(12),
                bottom: r.y(12),
                child: PressScale(
                  onTap: onFindMarkers,
                  pressedScale: 0.96,
                  child: Container(
                    width: r.x(143),
                    height: r.y(28),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isDark
                          ? _darkTaskSurface
                          : const Color(0xFFE56999),
                      borderRadius: BorderRadius.circular(r.s(50)),
                    ),
                    child: Text(
                      'Искать метки',
                      style: TextStyle(
                        fontFamily: 'Russo One',
                        fontSize: r.f(12),
                        height: 22 / 12,
                        color: isDark ? const Color(0xFFE8D6DD) : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MapArtworkPlaceholder extends StatelessWidget {
  const _MapArtworkPlaceholder();
  @override
  Widget build(BuildContext context) => const CustomPaint(
    painter: _MapArtworkPainter(),
    child: SizedBox.expand(),
  );
}

class _MapArtworkPainter extends CustomPainter {
  const _MapArtworkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(bounds, Paint()..color = const Color(0xFFF5E4E8));
    final street = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 4;
    final blocks = [
      const Color(0xFFD7CDD7),
      const Color(0xFFE6D6D9),
      const Color(0xFFCDC1CE),
      const Color(0xFFD5DDBB),
    ];
    for (var column = -2; column < 9; column++) {
      for (var row = -2; row < 9; row++) {
        final rect = Rect.fromLTWH(
          column * 23.0 + (row.isEven ? 9 : 0),
          row * 21.0,
          19,
          17,
        );
        canvas.drawRect(
          rect,
          Paint()..color = blocks[(column.abs() + row.abs()) % blocks.length],
        );
      }
    }
    for (var x = -size.height; x < size.width + size.height; x += 24) {
      canvas.drawLine(
        Offset(x.toDouble(), 0),
        Offset(x + size.height, size.height),
        street,
      );
    }
    final river = Path()
      ..moveTo(size.width * .38, size.height)
      ..cubicTo(
        size.width * .65,
        size.height * .73,
        size.width * .67,
        size.height * .61,
        size.width,
        size.height * .5,
      );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFFF2EBCD)
        ..strokeWidth = 26
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(
      river,
      Paint()
        ..color = const Color(0xFF91B3D5)
        ..strokeWidth = 19
        ..style = PaintingStyle.stroke,
    );
    final points = [
      Offset(size.width * .75, size.height * .18),
      Offset(size.width * .36, size.height * .51),
      Offset(size.width * .79, size.height * .79),
    ];
    final route = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..quadraticBezierTo(
        size.width * .78,
        size.height * .4,
        points[1].dx,
        points[1].dy,
      )
      ..quadraticBezierTo(
        size.width * .35,
        size.height * .83,
        points[2].dx,
        points[2].dy,
      );
    final metrics = route.computeMetrics();
    final dash = Paint()
      ..color = const Color(0xFFD84980)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    for (final metric in metrics) {
      for (double d = 0; d < metric.length; d += 8) {
        canvas.drawPath(
          metric.extractPath(d, (d + 4).clamp(0, metric.length)),
          dash,
        );
      }
    }
    for (final point in points) {
      canvas.drawCircle(point, 12, Paint()..color = const Color(0xFFD84980));
      canvas.drawCircle(point, 5, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant _MapArtworkPainter oldDelegate) => false;
}

class _SearchFilters extends StatelessWidget {
  const _SearchFilters({
    required this.r,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.fastOnly,
    required this.onToggleSearch,
    required this.onResetFilters,
    required this.onToggleNearby,
    required this.onToggleFast,
  });
  final AppResponsive r;
  final bool searchOpen;
  final bool nearbyOnly;
  final bool fastOnly;
  final VoidCallback onToggleSearch;
  final VoidCallback onResetFilters;
  final VoidCallback onToggleNearby;
  final VoidCallback onToggleFast;
  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final hasFilters = nearbyOnly || fastOnly;
    return Row(
      children: [
        PressScale(
          onTap: onToggleSearch,
          pressedScale: 0.94,
          child: _FilterBox(
            width: r.x(50),
            height: r.y(40),
            radius: r.s(15),
            highlighted: searchOpen,
            child: SvgPicture.asset(
              AppAssets.search,
              width: r.s(24),
              colorFilter: ColorFilter.mode(
                searchOpen ? _pink : visuals.heading,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onResetFilters,
          pressedScale: 0.94,
          child: _FilterBox(
            width: r.x(50),
            height: r.y(40),
            radius: r.s(15),
            highlighted: hasFilters,
            child: SvgPicture.asset(
              AppAssets.filter,
              width: r.s(24),
              colorFilter: ColorFilter.mode(
                hasFilters ? _pink : visuals.heading,
                BlendMode.srcIn,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onToggleNearby,
          pressedScale: 0.95,
          child: _FilterBox(
            width: r.x(88),
            height: r.y(32),
            radius: r.s(10),
            highlighted: nearbyOnly,
            child: Text(
              'Рядом',
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(14),
                height: 16 / 14,
                fontWeight: FontWeight.w700,
                color: nearbyOnly ? _pink : visuals.heading,
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        PressScale(
          onTap: onToggleFast,
          pressedScale: 0.95,
          child: _FilterBox(
            width: r.x(99),
            height: r.y(32),
            radius: r.s(10),
            highlighted: fastOnly,
            child: Text(
              'До 30 мин',
              style: TextStyle(
                fontFamily: 'Arial',
                fontSize: r.f(14),
                height: 16 / 14,
                fontWeight: FontWeight.w700,
                color: fastOnly ? _pink : visuals.heading,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterBox extends StatelessWidget {
  const _FilterBox({
    required this.width,
    required this.height,
    required this.radius,
    required this.child,
    this.highlighted = false,
  });
  final double width, height, radius;
  final Widget child;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: highlighted
            ? (visuals.dark
                  ? visuals.pill.withValues(alpha: .70)
                  : const Color(0xFFFCEAF1).withValues(alpha: .80))
            : (visuals.dark
                  ? AppVisuals.darkBase.withValues(alpha: .70)
                  : Colors.white.withValues(alpha: .80)),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4)],
      ),
      child: child,
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({
    required this.route,
    required this.r,
    required this.favorite,
    required this.onToggleFavorite,
    this.onStart,
  });
  final _RoutePreview route;
  final AppResponsive r;
  final bool favorite;
  final VoidCallback onToggleFavorite;
  final VoidCallback? onStart;
  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Container(
      width: double.infinity,
      height: r.y(163),
      padding: EdgeInsets.fromLTRB(r.x(8), r.y(10), r.x(16), r.y(10)),
      decoration: _cardDecoration(context, r.s(15)),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(r.s(10)),
            child: SizedBox(
              width: r.x(142),
              height: r.y(143),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: route.asset == null
                        ? const ColoredBox(
                            color: Color(0xFFF0E2E7),
                            child: Center(
                              child: Icon(
                                Icons.directions_walk,
                                color: Color(0xFF665A60),
                                size: 38,
                              ),
                            ),
                          )
                        : Image.asset(
                            route.asset!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: Color(0xFFF0E2E7),
                              child: Center(
                                child: Icon(
                                  Icons.directions_walk,
                                  color: Color(0xFF665A60),
                                  size: 38,
                                ),
                              ),
                            ),
                          ),
                  ),
                  if (route.venue != null)
                    Positioned(
                      left: r.x(4),
                      top: r.y(4),
                      child: Container(
                        height: r.y(17),
                        constraints: BoxConstraints(
                          minWidth: r.x(route.venue == 'бардак' ? 64 : 85),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: r.x(6)),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: visuals.card,
                          borderRadius: BorderRadius.circular(r.s(10)),
                        ),
                        child: Text(
                          route.venue!,
                          style: TextStyle(
                            fontFamily: 'UNCAGE',
                            fontSize: r.f(11),
                            height: 1.0,
                            color: visuals.heading,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          SizedBox(width: r.x(14)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: r.y(2)),
                Row(
                  children: [
                    SizedBox(width: r.x(4)),
                    Container(
                      width: r.s(4),
                      height: r.s(4),
                      decoration: BoxDecoration(
                        color: route.difficultyColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: r.x(6)),
                    Expanded(
                      child: Text(
                        route.difficulty,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Arial',
                          fontSize: r.f(12),
                          height: 14 / 12,
                          color: route.difficultyColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (var idx = 0; idx < route.rewards.length; idx++)
                      Padding(
                        padding: EdgeInsets.only(
                          left: idx == 0 ? 0 : r.x(6),
                        ),
                        child: Container(
                          width: r.x(58),
                          height: r.y(17),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: visuals.pill,
                            borderRadius: BorderRadius.circular(r.s(50)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              route.rewards[idx],
                              maxLines: 1,
                              style: TextStyle(
                                fontFamily: 'Arial',
                                color: _pink,
                                fontSize: r.f(12),
                                height: 1.0,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: r.y(10)),
                Text(
                  route.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(14),
                    height: 16 / 14,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                SizedBox(height: r.y(8)),
                Expanded(
                  child: Text(
                    route.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(11),
                      height: 16 / 11,
                      color: isDark
                          ? const Color(0xFFE8E3E6)
                          : Colors.black.withValues(alpha: 0.80),
                    ),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: PressScale(
                        onTap: onStart,
                        pressedScale: 0.96,
                        child: Container(
                          height: r.y(30),
                          padding: EdgeInsets.symmetric(horizontal: r.x(8)),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _pink,
                            borderRadius: BorderRadius.circular(r.s(16)),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Начать маршрут',
                              style: TextStyle(
                                fontFamily: 'Russo One',
                                fontSize: r.f(12),
                                height: 14 / 12,
                                color: isDark
                                    ? const Color(0xFFE8E3E6)
                                    : Colors.white,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x40000000),
                                    blurRadius: 11.7,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: r.x(28)),
                    PressScale(
                      onTap: onToggleFavorite,
                      pressedScale: 0.90,
                      child: Container(
                        width: r.s(30),
                        height: r.s(30),
                        decoration: BoxDecoration(
                          color: visuals.pill,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          favorite ? Icons.favorite : Icons.favorite_border,
                          color: favorite
                              ? _pink
                              : const Color(0xFFE56999),
                          size: r.s(17),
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
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context, double radius) =>
    BoxDecoration(
      color: AppVisuals.of(context).card,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(color: AppVisuals.of(context).shadow, blurRadius: 4),
      ],
    );

class _RoutePreview {
  const _RoutePreview(
    this.title,
    this.summary,
    this.difficulty,
    this.difficultyColor,
    this.rewards, {
    this.venue,
    this.asset,
    this.favorite = false,
  });
  final String title, summary, difficulty;
  final Color difficultyColor;
  final List<String> rewards;
  final String? venue, asset;
  final bool favorite;
}

const _figmaRoutes = <_RoutePreview>[
  _RoutePreview(
    'Стальной характер города',
    'Разгадайте, как строительство комбината изменило Новокузнецк.',
    'Средний',
    Color(0xFFD98200),
    ['+100 XP', '+150 Б.'],
    venue: 'бардак',
    asset: 'assets/images/tasks/steel_city.png',
  ),
  _RoutePreview(
    'По следам великого писателя',
    'Пройдите по старой части города и раскройте историю его жизни в Кузнецке',
    'Легкий',
    Color(0xFF15B300),
    ['+100 XP'],
    favorite: true,
    asset: 'assets/images/tasks/writer.png',
  ),
  _RoutePreview(
    'Город, воспетый поэтом',
    'Пройдите по центру и соберите знаменитые строки Маяковского о городе.',
    'Сложный',
    Color(0xFFD90000),
    ['+90 XP', '+95 Б.'],
    venue: 'surf coffee',
    asset: 'assets/images/tasks/poet.png',
  ),
];