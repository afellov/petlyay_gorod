import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class FavoritesGalleryScreen extends StatefulWidget {
  const FavoritesGalleryScreen({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<FavoritesGalleryScreen> createState() => _FavoritesGalleryScreenState();
}

class _FavoritesGalleryScreenState extends State<FavoritesGalleryScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _collapseNotifier = ValueNotifier<double>(0.0);
  int _selectedFilter = 0; // 0 = Все, 1 = Места, 2 = Задания
  final Set<String> _removedIds = {};

  static const _filters = ['Все', 'Места', 'Задания'];

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final t = (_scrollController.offset / 56.0).clamp(0.0, 1.0);
    if ((_collapseNotifier.value - t).abs() > 0.005) {
      _collapseNotifier.value = t;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _collapseNotifier.dispose();
    super.dispose();
  }

  List<_FavoritePhotoItem> get _visibleItems {
    return _items.where((item) {
      if (_removedIds.contains(item.id)) return false;
      if (_selectedFilter == 1) return item.category == 'Места';
      if (_selectedFilter == 2) return item.category == 'Задания';
      return true;
    }).toList();
  }

  void _openViewer(List<_FavoritePhotoItem> items, int initialIndex) {
    Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: false,
        transitionDuration: AppMotion.overlayIn,
        reverseTransitionDuration: AppMotion.overlayOut,
        pageBuilder: (_, _, _) => _FavoritePhotoViewer(
          items: items,
          initialIndex: initialIndex,
        ),
        transitionsBuilder: (_, animation, _, child) {
          final opacity = CurvedAnimation(
            parent: animation,
            curve: const Interval(0.0, 0.72, curve: Curves.easeOut),
            reverseCurve: AppMotion.exit,
          );
          return FadeTransition(opacity: opacity, child: child);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(16) : 16.0;
    final visible = _visibleItems;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПОНРАВИВШЕЕСЯ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SideRailInset(
                    child: LayoutBuilder(
                    builder: (context, constraints) {
                      final availW = constraints.maxWidth;
                      final isLandscape =
                          CustomBottomNavBar.isLandscapeDock(context);
                      final maxColW = isLandscape ? 940.0 : 520.0;
                      final colW = math.min(availW, maxColW);
                      final colLeft = (availW - colW) * 0.5;

                      final topCtrlPad = r.y(12);
                      final backSize = r.s(32);
                      final filtersH = r.y(34);
                      final headerExpandedTop = topCtrlPad + backSize + r.y(16);
                      final listTopPad = headerExpandedTop + filtersH + 24.0;

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            controller: _scrollController,
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(
                              sidePad,
                              listTopPad,
                              sidePad,
                              BottomNavClearance.of(context) + 14.0,
                            ),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxColW),
                                child: SharedAxisSwitcher(
                                  axisIndex: _selectedFilter,
                                  child: visible.isEmpty
                                      ? Padding(
                                          key: ValueKey(
                                            'fav_empty_$_selectedFilter',
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            vertical: r.y(48),
                                          ),
                                          child: Column(
                                            children: [
                                              Icon(
                                                Icons.favorite_border_rounded,
                                                size: r.s(42),
                                                color: _pink.withValues(
                                                  alpha: 0.6,
                                                ),
                                              ),
                                              SizedBox(height: r.y(10)),
                                              Text(
                                                'В этой категории пока пусто',
                                                style: TextStyle(
                                                  fontFamily: 'Arial',
                                                  fontSize: r.f(14),
                                                  fontWeight: FontWeight.w700,
                                                  color: visuals.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        )
                                      : GridView.builder(
                                          key: ValueKey(
                                            'fav_grid_$_selectedFilter',
                                          ),
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: visible.length,
                                          gridDelegate:
                                              SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount:
                                                    isLandscape && availW >= 680
                                                    ? 3
                                                    : 2,
                                                crossAxisSpacing: r.x(12),
                                                mainAxisSpacing: r.y(12),
                                                childAspectRatio: 0.80,
                                              ),
                                          itemBuilder: (context, index) {
                                            final item = visible[index];
                                            return _GalleryTile(
                                              item: item,
                                              r: r,
                                              onTap: () =>
                                                  _openViewer(visible, index),
                                              onRemoveFavorite: () {
                                                setState(
                                                  () =>
                                                      _removedIds.add(item.id),
                                                );
                                                GlassToast.show(
                                                  context,
                                                  message:
                                                      'Убрано из понравившихся',
                                                  icon: Icons
                                                      .favorite_border_rounded,
                                                );
                                              },
                                            );
                                          },
                                        ),
                                ),
                              ),
                            ),
                          ),
                          // Collapsible filter bar that glides smoothly up beside
                          // the Back Arrow on scroll, matching EventsScreen.
                          Positioned(
                            top: 0,
                            left: 0,
                            right: 0,
                            child: ValueListenableBuilder<double>(
                              valueListenable: _collapseNotifier,
                              builder: (context, rawT, _) {
                                final t = Curves.easeOutCubic.transform(rawT);
                                final barTop = lerpDouble(
                                  headerExpandedTop,
                                  topCtrlPad,
                                  t,
                                )!;
                                final barLeft = lerpDouble(
                                  colLeft + sidePad,
                                  colLeft + sidePad + backSize + r.x(10),
                                  t,
                                )!;
                                final barRight = colLeft + sidePad;
                                final scrimH = barTop + filtersH + r.y(12);

                                return SizedBox(
                                  height: scrimH + r.y(8),
                                  child: Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        top: 0,
                                        left: 0,
                                        right: 0,
                                        height: scrimH,
                                        child: IgnorePointer(
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                begin: Alignment.topCenter,
                                                end: Alignment.bottomCenter,
                                                colors: [
                                                  visuals.page.withValues(
                                                    alpha: 0.96,
                                                  ),
                                                  visuals.page.withValues(
                                                    alpha: 0.86,
                                                  ),
                                                  visuals.page.withValues(
                                                    alpha: 0.0,
                                                  ),
                                                ],
                                                stops: const [0.0, 0.72, 1.0],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: colLeft + sidePad,
                                        top: topCtrlPad,
                                        child: _BackButtonBox(
                                          r: r,
                                          onTap: widget.onBack,
                                        ),
                                      ),
                                      Positioned(
                                        left: barLeft,
                                        right: barRight,
                                        top: barTop,
                                        child: SizedBox(
                                          height: filtersH,
                                          child: Row(
                                            children: [
                                              for (
                                                var i = 0;
                                                i < _filters.length;
                                                i++
                                              ) ...[
                                                if (i > 0)
                                                  SizedBox(width: r.x(8)),
                                                Expanded(
                                                  child: _FilterChip(
                                                    label: _filters[i],
                                                    r: r,
                                                    selected:
                                                        _selectedFilter == i,
                                                    onTap: () => setState(
                                                      () => _selectedFilter = i,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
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

class _BackButtonBox extends StatelessWidget {
  const _BackButtonBox({required this.r, required this.onTap});

  final AppResponsive r;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.92,
      child: Container(
        width: r.s(32),
        height: r.s(32),
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(6)),
          boxShadow: visuals.cardShadow,
        ),
        child: Icon(Icons.chevron_left, size: r.s(22), color: visuals.heading),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
              ? const Color(0xFF371727).withValues(alpha: 0.78)
              : const Color(0xFF2F2930).withValues(alpha: 0.70))
        : (selected
              ? visuals.pill.withValues(alpha: 0.78)
              : Colors.white.withValues(alpha: 0.78));

    return PressScale(
      onTap: onTap,
      pressedScale: 0.96,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(r.s(50)),
          boxShadow: selected ? null : visuals.cardShadow,
        ),
        child: LiquidGlass(
          borderRadius: BorderRadius.circular(r.s(50)),
          fillColor: fillColor,
          frostBlur: 6.0,
          refraction: false,
          child: SizedBox(
            height: r.y(34),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: r.f(13),
                  fontWeight: FontWeight.w700,
                  color: selected ? _pink : visuals.heading,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({
    required this.item,
    required this.r,
    required this.onTap,
    required this.onRemoveFavorite,
  });

  final _FavoritePhotoItem item;
  final AppResponsive r;
  final VoidCallback onTap;
  final VoidCallback onRemoveFavorite;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return PressScale(
      onTap: onTap,
      pressedScale: 0.97,
      child: Container(
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(14)),
          boxShadow: visuals.cardShadow,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'fav_hero_${item.id}',
                    createRectTween: (begin, end) =>
                        MaterialRectArcTween(begin: begin, end: end),
                    child: Image.asset(
                      item.asset,
                      fit: BoxFit.cover,
                      cacheWidth: 640,
                      gaplessPlayback: true,
                    ),
                  ),
                  Positioned(
                    left: r.x(8),
                    top: r.y(8),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: r.x(8),
                        vertical: r.y(3),
                      ),
                      decoration: BoxDecoration(
                        color: visuals.card.withValues(alpha: 0.90),
                        borderRadius: BorderRadius.circular(r.s(12)),
                      ),
                      child: Text(
                        item.category,
                        style: TextStyle(
                          fontFamily: 'UNCAGE',
                          fontSize: r.f(9),
                          fontWeight: FontWeight.w700,
                          color: _pink,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: r.x(8),
                    top: r.y(8),
                    child: GestureDetector(
                      onTap: onRemoveFavorite,
                      child: Container(
                        width: r.s(26),
                        height: r.s(26),
                        decoration: BoxDecoration(
                          color: visuals.card.withValues(alpha: 0.90),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: r.s(15),
                          color: _pink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(r.x(10), r.y(8), r.x(10), r.y(9)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(13),
                      fontWeight: FontWeight.w700,
                      color: visuals.heading,
                    ),
                  ),
                  SizedBox(height: r.y(2)),
                  Text(
                    item.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(10.5),
                      color: visuals.muted,
                    ),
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

class _FavoritePhotoViewer extends StatefulWidget {
  const _FavoritePhotoViewer({
    required this.items,
    required this.initialIndex,
  });

  final List<_FavoritePhotoItem> items;
  final int initialIndex;

  @override
  State<_FavoritePhotoViewer> createState() => _FavoritePhotoViewerState();
}

class _FavoritePhotoViewerState extends State<_FavoritePhotoViewer>
    with SingleTickerProviderStateMixin {
  late final PageController _controller;
  late final AnimationController _dismissAnim;
  late int _currentIndex;
  double _dragDy = 0.0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(initialPage: widget.initialIndex);
    _dismissAnim = AnimationController.unbounded(vsync: this, value: 0.0)
      ..addListener(() => setState(() => _dragDy = _dismissAnim.value));
  }

  @override
  void dispose() {
    _dismissAnim.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    _dismissAnim.stop();
    setState(() {
      _dragDy += details.delta.dy;
      _dismissAnim.value = _dragDy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    final vy = details.velocity.pixelsPerSecond.dy;
    if (_dragDy.abs() > 110.0 || vy.abs() > 620.0) {
      Navigator.of(context).pop();
      return;
    }
    _dismissAnim.animateWith(
      SpringSimulation(AppMotion.spatialFast, _dragDy, 0.0, vy),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_currentIndex];
    final r = AppResponsive(context);
    final dragRatio = (_dragDy.abs() / 320.0).clamp(0.0, 1.0);
    final bgAlpha = (1.0 - dragRatio * 0.72).clamp(0.18, 1.0);
    final dragScale = (1.0 - dragRatio * 0.14).clamp(0.84, 1.0);

    return Scaffold(
      backgroundColor: Colors.black.withValues(alpha: bgAlpha),
      body: SafeArea(
        child: GestureDetector(
          onVerticalDragUpdate: _onVerticalDragUpdate,
          onVerticalDragEnd: _onVerticalDragEnd,
          child: Stack(
            children: [
              Transform.translate(
                offset: Offset(0, _dragDy),
                child: Transform.scale(
                  scale: dragScale,
                  child: PageView.builder(
                    controller: _controller,
                    itemCount: widget.items.length,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemBuilder: (context, index) {
                      final media = MediaQuery.sizeOf(context);
                      final targetW = math.min(media.width - r.x(24), 760.0);
                      final targetH = math.min(media.height * 0.64, targetW);
                      return InteractiveViewer(
                        minScale: 1.0,
                        maxScale: 3.0,
                        child: Center(
                          child: SizedBox(
                            width: targetW,
                            height: targetH,
                            child: Hero(
                              tag: 'fav_hero_${widget.items[index].id}',
                              createRectTween: (begin, end) =>
                                  MaterialRectArcTween(begin: begin, end: end),
                              flightShuttleBuilder: (
                                _,
                                _,
                                _,
                                _,
                                _,
                              ) =>
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      r.s(16),
                                    ),
                                    child: Image.asset(
                                      widget.items[index].asset,
                                      fit: BoxFit.cover,
                                      cacheWidth: 640,
                                      gaplessPlayback: true,
                                    ),
                                  ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(r.s(16)),
                                child: Image.asset(
                                  widget.items[index].asset,
                                  fit: BoxFit.contain,
                                  cacheWidth: 640,
                                  gaplessPlayback: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            Positioned(
              top: r.y(12),
              left: r.x(16),
              right: r.x(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  PressScale(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: r.s(36),
                      height: r.s(36),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.6),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.25),
                        ),
                      ),
                      child: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: r.x(12),
                      vertical: r.y(6),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(r.s(20)),
                    ),
                    child: Text(
                      '${_currentIndex + 1} / ${widget.items.length}',
                      style: TextStyle(
                        fontFamily: 'UNCAGE',
                        fontSize: r.f(12),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: r.x(16),
              right: r.x(16),
              bottom: r.y(20),
              child: Container(
                padding: EdgeInsets.all(r.s(14)),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1A20).withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(r.s(16)),
                  border: Border.all(
                    color: _pink.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      item.category.toUpperCase(),
                      style: TextStyle(
                        fontFamily: 'UNCAGE',
                        fontSize: r.f(10),
                        fontWeight: FontWeight.w700,
                        color: _pink,
                      ),
                    ),
                    SizedBox(height: r.y(4)),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(16),
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: r.y(4)),
                    Text(
                      item.subtitle,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: r.f(12),
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _FavoritePhotoItem {
  const _FavoritePhotoItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.asset,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String asset;
}

const _items = [
  _FavoritePhotoItem(
    id: 'fortress',
    title: 'Кузнецкая крепость',
    subtitle: 'Вознесенская гора • Легенда дня',
    category: 'Места',
    asset: AppAssets.legendFortress,
  ),
  _FavoritePhotoItem(
    id: 'surf',
    title: 'Surf Coffee',
    subtitle: 'Скидка 20% • Пр. Металлургов',
    category: 'Места',
    asset: AppAssets.shopSurfCoffee,
  ),
  _FavoritePhotoItem(
    id: 'bardak',
    title: 'Бар «Бардак»',
    subtitle: 'Стальной характер города',
    category: 'Задания',
    asset: AppAssets.shopBardak,
  ),
  _FavoritePhotoItem(
    id: 'steel',
    title: 'Металлургический код',
    subtitle: 'Маршрут по достопримечательностям',
    category: 'Задания',
    asset: 'assets/images/tasks/steel_city.png',
  ),
  _FavoritePhotoItem(
    id: 'writer',
    title: 'По следам писателя',
    subtitle: 'Старый Кузнецк • 100 XP',
    category: 'Задания',
    asset: 'assets/images/tasks/writer.png',
  ),
  _FavoritePhotoItem(
    id: 'poet',
    title: 'Литературный сквер',
    subtitle: 'Центральный район • 150 Б.',
    category: 'Места',
    asset: 'assets/images/tasks/poet.png',
  ),
];
