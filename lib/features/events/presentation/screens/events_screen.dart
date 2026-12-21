import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/events/data/event_data.dart';

const _cardShadow = [BoxShadow(color: Color(0x40000000), blurRadius: 4)];

class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    required this.onBack,
    required this.onOpenMap,
    this.initialExpandedIndex,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenMap;
  final int? initialExpandedIndex;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<double> _collapseNotifier = ValueNotifier<double>(0.0);

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  int? _expandedIndex;
  bool _showSearch = false;
  bool _nearbyOnly = true;
  String _selectedKind = 'Все';
  String _selectedDate = 'Все';
  String _query = '';

  @override
  void initState() {
    super.initState();
    final target = widget.initialExpandedIndex;
    if (target != null && target >= 0 && target < allEvents.length) {
      _expandedIndex = target;
    }
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final t = (_scrollController.offset / 56.0).clamp(0.0, 1.0);
    if ((t - _collapseNotifier.value).abs() > 0.008) {
      _collapseNotifier.value = t;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _collapseNotifier.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<EventData> get _filteredEvents {
    return allEvents.where((e) {
      if (_selectedKind != 'Все' && e.kind != _selectedKind) return false;
      if (_selectedDate != 'Все' && '${e.day} ${e.month}' != _selectedDate) {
        return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        if (!e.title.toLowerCase().contains(q) &&
            !e.place.toLowerCase().contains(q) &&
            !e.kind.toLowerCase().contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final r = AppResponsive(context);
    final visuals = AppVisuals.of(context);
    final events = _filteredEvents;
    final scrollBottomPad = BottomNavClearance.of(context) + r.y(14);
    final sidePad = r.screenWidth <= 500
        ? r.x(23)
        : (r.screenWidth * 0.04).clamp(20.0, 36.0);
    final topCtrlLeft = r.screenWidth <= 500 ? r.x(20) : sidePad;
    final twoColumns = r.screenWidth >= 740;
    final backSize = r.s(32);
    final topCtrlPad = r.y(12);
    final headerExpandedTop = topCtrlPad + backSize + r.y(24); // Figma 178 - 110 = 68
    final searchExtraPad = _showSearch ? r.y(52) : 0.0;
    final listTopPad = headerExpandedTop + r.y(40) + r.y(24) + searchExtraPad; // Figma 242 - 110 = 132

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'АФИША'),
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
                              child: events.isEmpty
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.only(top: listTopPad * 0.4),
                                        child: Text(
                                          'По выбранным фильтрам событий нет',
                                          style: TextStyle(
                                            fontFamily: 'Arial',
                                            fontSize: r.f(14),
                                            color: visuals.muted,
                                          ),
                                        ),
                                      ),
                                    )
                                  : !twoColumns
                                  ? ListView.separated(
                                      controller: _scrollController,
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      padding: EdgeInsets.fromLTRB(
                                        sidePad,
                                        listTopPad,
                                        sidePad,
                                        scrollBottomPad,
                                      ),
                                      itemCount: events.length,
                                      separatorBuilder: (_, _) =>
                                          SizedBox(height: r.y(12)),
                                      itemBuilder: (context, index) => RepaintBoundary(
                                        child: SmoothExpandSwitcher(
                                          duration: AppMotion.expand,
                                          expanded: _expandedIndex == index,
                                          collapsedChild: GestureDetector(
                                            behavior: HitTestBehavior.opaque,
                                            onTap: () => setState(() => _expandedIndex = index),
                                            child: _EventListCard(
                                              event: events[index],
                                              r: r,
                                            ),
                                          ),
                                          expandedChild: _ExpandedEventCard(
                                            event: events[index],
                                            r: r,
                                            wideLayout: false,
                                            onCollapse: () => setState(() => _expandedIndex = null),
                                            onOpenMap: widget.onOpenMap,
                                          ),
                                        ),
                                      ),
                                    )
                                  : SingleChildScrollView(
                                      controller: _scrollController,
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      padding: EdgeInsets.fromLTRB(
                                        sidePad,
                                        listTopPad,
                                        sidePad,
                                        scrollBottomPad,
                                      ),
                                      child: LayoutBuilder(
                                        builder: (context, constraints) {
                                          final gap = r.y(12);
                                          // Keep 1px epsilon so float division never pushes 2nd column onto a new row in Wrap.
                                          final itemWidth = twoColumns
                                              ? (constraints.maxWidth - gap - 1.0) / 2
                                              : constraints.maxWidth;
                                          return Wrap(
                                            spacing: gap,
                                            runSpacing: gap,
                                            children: [
                                              for (var index = 0; index < events.length; index++)
                                                RepaintBoundary(
                                                  child: AnimatedContainer(
                                                    duration: AppMotion.expand,
                                                    curve: AppMotion.standard,
                                                    width: _expandedIndex == index
                                                        ? constraints.maxWidth
                                                        : itemWidth,
                                                    child: SmoothExpandSwitcher(
                                                      duration: AppMotion.expand,
                                                      expanded: _expandedIndex == index,
                                                      collapsedChild: GestureDetector(
                                                        behavior: HitTestBehavior.opaque,
                                                        onTap: () => setState(() => _expandedIndex = index),
                                                        child: _EventListCard(
                                                          event: events[index],
                                                          r: r,
                                                        ),
                                                      ),
                                                      expandedChild: _ExpandedEventCard(
                                                        event: events[index],
                                                        r: r,
                                                        wideLayout: twoColumns,
                                                        onCollapse: () => setState(() => _expandedIndex = null),
                                                        onOpenMap: widget.onOpenMap,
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
                            // Плавающая шапка (фон размытие + пристыковка поиска/фильтров к стрелке назад).
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              child: ValueListenableBuilder<double>(
                                valueListenable: _collapseNotifier,
                                builder: (context, t, _) {
                                  final barTop = lerpDouble(headerExpandedTop, topCtrlPad, t)!;
                                  final barLeft = lerpDouble(
                                    topCtrlLeft,
                                    topCtrlLeft + backSize + r.x(10),
                                    t,
                                  )!;
                                  final rowHeight = lerpDouble(r.y(40), backSize, t)!;
                                  final compactFactor = lerpDouble(1.0, 0.86, t)!;
                                  final blurHeight =
                                      barTop +
                                      rowHeight +
                                      (_showSearch ? r.y(58) : r.y(14));

                                  return BackdropGroup(
                                    child: SizedBox(
                                      height: blurHeight + r.y(16),
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            top: 0,
                                            left: 0,
                                            right: 0,
                                            height: blurHeight,
                                            child: IgnorePointer(
                                              child: DecoratedBox(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      visuals.page.withValues(alpha: 0.96),
                                                      visuals.page.withValues(alpha: 0.86),
                                                      visuals.page.withValues(alpha: 0.0),
                                                    ],
                                                    stops: const [0.0, 0.72, 1.0],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          left: topCtrlLeft,
                                          top: topCtrlPad,
                                          child: _BackButton(
                                            r: r,
                                            onPressed: widget.onBack,
                                          ),
                                        ),
                                        Positioned(
                                          left: barLeft,
                                          right: topCtrlLeft,
                                          top: barTop,
                                          child: Align(
                                            alignment: Alignment.topLeft,
                                            child: ConstrainedBox(
                                              constraints: BoxConstraints(
                                                maxWidth: twoColumns ? 500.0 : double.infinity,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                                children: [
                                                  SizedBox(
                                                    height: rowHeight,
                                                    child: _EventFilters(
                                                      r: r,
                                                      compactFactor: compactFactor,
                                                      rowHeight: rowHeight,
                                                      searchOpen: _showSearch,
                                                      nearbyOnly: _nearbyOnly,
                                                      selectedKind: _selectedKind,
                                                      selectedDate: _selectedDate,
                                                      onToggleSearch: () {
                                                        setState(() {
                                                          _showSearch = !_showSearch;
                                                          if (!_showSearch) {
                                                            _query = '';
                                                            _searchController.clear();
                                                            _searchFocusNode.unfocus();
                                                          } else {
                                                            WidgetsBinding.instance.addPostFrameCallback((_) {
                                                              if (mounted) {
                                                                _searchFocusNode.requestFocus();
                                                              }
                                                            });
                                                          }
                                                        });
                                                      },
                                                      onToggleNearby: () => setState(
                                                        () => _nearbyOnly = !_nearbyOnly,
                                                      ),
                                                      onSelectKind: (kind) => setState(() {
                                                        _selectedKind = kind;
                                                        _expandedIndex = null;
                                                      }),
                                                      onSelectDate: (date) => setState(() {
                                                        _selectedDate = date;
                                                        _expandedIndex = null;
                                                      }),
                                                    ),
                                                  ),
                                                  FluidCollapsible(
                                                    visible: _showSearch,
                                                    duration: AppMotion.expand,
                                                    child: Padding(
                                                      padding: EdgeInsets.only(top: r.y(10)),
                                                      child: Container(
                                                              height: r.y(40),
                                                              decoration: BoxDecoration(
                                                                color: visuals.card.withValues(alpha: 0.96),
                                                                borderRadius: BorderRadius.circular(r.s(15)),
                                                                border: Border.all(
                                                                  color: AppVisuals.accent.withValues(alpha: 0.30),
                                                                  width: 1,
                                                                ),
                                                                boxShadow: _cardShadow,
                                                              ),
                                                              child: Row(
                                                                children: [
                                                                  SizedBox(width: r.x(12)),
                                                                  SvgPicture.asset(
                                                                    AppAssets.search,
                                                                    width: r.s(18),
                                                                    height: r.s(18),
                                                                    colorFilter: const ColorFilter.mode(
                                                                      AppVisuals.accent,
                                                                      BlendMode.srcIn,
                                                                    ),
                                                                  ),
                                                                  SizedBox(width: r.x(8)),
                                                                  Expanded(
                                                                    child: TextField(
                                                                      controller: _searchController,
                                                                      focusNode: _searchFocusNode,
                                                                      onChanged: (v) => setState(() => _query = v),
                                                                      cursorColor: AppVisuals.accent,
                                                                      style: TextStyle(
                                                                        color: visuals.heading,
                                                                        fontFamily: 'Arial',
                                                                        fontSize: r.f(13),
                                                                      ),
                                                                      decoration: InputDecoration(
                                                                        hintText: 'Поиск мероприятий…',
                                                                        hintStyle: TextStyle(
                                                                          color: visuals.muted,
                                                                          fontFamily: 'Arial',
                                                                          fontSize: r.f(13),
                                                                        ),
                                                                        isDense: true,
                                                                        border: InputBorder.none,
                                                                        contentPadding: EdgeInsets.symmetric(
                                                                          vertical: r.y(8),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  if (_query.isNotEmpty)
                                                                    IconButton(
                                                                      onPressed: () => setState(() {
                                                                        _query = '';
                                                                        _searchController.clear();
                                                                      }),
                                                                      icon: Icon(
                                                                        Icons.close,
                                                                        size: r.s(16),
                                                                        color: visuals.muted,
                                                                      ),
                                                                      padding: EdgeInsets.zero,
                                                                      constraints: BoxConstraints.tightFor(
                                                                        width: r.s(32),
                                                                        height: r.s(32),
                                                                      ),
                                                                    )
                                                                    else
                                                                      SizedBox(width: r.x(10)),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                            },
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.r, required this.onPressed});

  final AppResponsive r;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final size = r.s(32);
    return PressScale(
      onTap: onPressed,
      pressedScale: 0.92,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: visuals.card,
          borderRadius: BorderRadius.circular(r.s(5)),
          boxShadow: _cardShadow,
        ),
        child: Icon(
          Icons.chevron_left,
          size: r.s(22),
          color: visuals.heading,
        ),
      ),
    );
  }
}

class _EventFilters extends StatelessWidget {
  const _EventFilters({
    required this.r,
    required this.compactFactor,
    required this.rowHeight,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.selectedKind,
    required this.selectedDate,
    required this.onToggleSearch,
    required this.onToggleNearby,
    required this.onSelectKind,
    required this.onSelectDate,
  });

  final AppResponsive r;
  final double compactFactor;
  final double rowHeight;
  final bool searchOpen;
  final bool nearbyOnly;
  final String selectedKind;
  final String selectedDate;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleNearby;
  final ValueChanged<String> onSelectKind;
  final ValueChanged<String> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final iconW = r.x(50) * compactFactor;
    final iconH = rowHeight;
    final pillH = (r.y(32) * (0.94 + 0.06 * compactFactor)).clamp(24.0, rowHeight);
    final gap = r.x(12) * (0.65 + 0.35 * compactFactor);
    final labelSize = r.f(14) * (0.86 + 0.14 * compactFactor);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: onToggleSearch,
          child: _FilterIcon(
            icon: AppAssets.search,
            r: r,
            width: iconW,
            height: iconH,
            selected: searchOpen,
          ),
        ),
        SizedBox(width: gap),
        PopupMenuButton<String>(
          initialValue: selectedKind,
          onSelected: onSelectKind,
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'Все', child: Text('Все типы')),
            PopupMenuItem(value: 'лекция', child: Text('Лекции')),
            PopupMenuItem(value: 'экскурсия', child: Text('Экскурсии')),
          ],
          child: _FilterIcon(
            icon: AppAssets.filter,
            r: r,
            width: iconW,
            height: iconH,
            selected: true,
            activeTint: true,
          ),
        ),
        SizedBox(width: gap),
        GestureDetector(
          onTap: onToggleNearby,
          child: _FilterPill(
            r: r,
            height: pillH,
            selected: nearbyOnly,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.x(8) * compactFactor),
              child: Text(
                'Рядом',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Arial',
                  color: nearbyOnly ? AppVisuals.accent : visuals.heading,
                  fontSize: labelSize,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: gap),
        Expanded(
          child: PopupMenuButton<String>(
            initialValue: selectedDate,
            onSelected: onSelectDate,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Все', child: Text('Выбрать дату')),
              PopupMenuItem(value: '24 мая', child: Text('24 мая')),
              PopupMenuItem(value: '10 апреля', child: Text('10 апреля')),
              PopupMenuItem(value: '13 января', child: Text('13 января')),
              PopupMenuItem(value: '28 мая', child: Text('28 мая')),
              PopupMenuItem(value: '15 июня', child: Text('15 июня')),
            ],
            child: _DateButtonPill(
              r: r,
              height: pillH,
              selected: selectedDate != 'Все',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      selectedDate == 'Все' ? 'Выбрать дату' : selectedDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Arial',
                        color: selectedDate != 'Все'
                            ? AppVisuals.accent
                            : visuals.heading,
                        fontSize: labelSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: r.x(4)),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: r.s(18) * (0.86 + 0.14 * compactFactor),
                    color: selectedDate != 'Все'
                        ? AppVisuals.accent
                        : visuals.heading,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FilterIcon extends StatelessWidget {
  const _FilterIcon({
    required this.icon,
    required this.r,
    required this.width,
    required this.height,
    this.selected = false,
    this.activeTint = false,
  });

  final String icon;
  final AppResponsive r;
  final double width;
  final double height;
  final bool selected;
  final bool activeTint;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = selected
        ? visuals.dark
              ? const Color(0xFF4D2639).withValues(alpha: 0.70)
              : const Color(0xFFFCEAF1).withValues(alpha: 0.80)
        : visuals.dark
        ? const Color(0xFF1F1A20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.80);

    return SizedBox(
      width: width,
      height: height,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(15)),
        fillColor: fillColor,
        frostBlur: 10.0,
        refraction: false,
        boxShadow: _cardShadow,
        child: Center(
          child: SvgPicture.asset(
            icon,
            width: r.s(20) * (height / r.y(40)).clamp(0.82, 1.0),
            height: r.s(20) * (height / r.y(40)).clamp(0.82, 1.0),
            colorFilter: ColorFilter.mode(
              (selected || activeTint) ? AppVisuals.accent : visuals.heading,
              BlendMode.srcIn,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.r,
    required this.height,
    required this.child,
    this.selected = false,
  });

  final AppResponsive r;
  final double height;
  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = selected
        ? visuals.dark
              ? const Color(0xFF4D2639).withValues(alpha: 0.70)
              : const Color(0xFFFAE1EA).withValues(alpha: 0.70)
        : visuals.dark
        ? const Color(0xFF1F1A20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.70);

    return SizedBox(
      height: height,
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(10)),
        fillColor: fillColor,
        frostBlur: 10.0,
        refraction: false,
        boxShadow: _cardShadow,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.x(8)),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _DateButtonPill extends StatelessWidget {
  const _DateButtonPill({
    required this.r,
    required this.height,
    required this.selected,
    required this.child,
  });

  final AppResponsive r;
  final double height;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final fillColor = selected
        ? visuals.dark
              ? const Color(0xFF4D2639).withValues(alpha: 0.70)
              : const Color(0xFFFAE1EA).withValues(alpha: 0.70)
        : visuals.dark
        ? const Color(0xFF1F1A20).withValues(alpha: 0.70)
        : Colors.white.withValues(alpha: 0.70);

    return Container(
      height: height,
      padding: EdgeInsets.symmetric(horizontal: r.x(10)),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(r.s(10)),
        border: visuals.dark || selected
            ? null
            : Border.all(color: const Color(0xFFF9FAFB), width: 1),
        boxShadow: _cardShadow,
      ),
      child: Center(child: child),
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event, required this.r});

  final EventData event;
  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);

    return Container(
      height: r.y(98),
      padding: EdgeInsets.fromLTRB(r.x(6), r.y(6), r.x(12), r.y(6)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(15)),
        boxShadow: _cardShadow,
      ),
      child: Row(
        children: [
          SizedBox(
            width: r.x(166),
            height: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(r.s(10)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    event.asset,
                    cacheWidth: 720,
                    gaplessPlayback: true,
                    fit: BoxFit.cover,
                  ),
                  Positioned(
                    left: r.x(4.5),
                    top: r.y(4.5),
                    child: _DateBadge(event: event, r: r),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: r.x(12)),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: r.y(2)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EventKind(event: event, r: r),
                  SizedBox(height: r.y(6)),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: visuals.heading,
                      fontSize: r.f(14),
                      height: 16 / 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.mapPin,
                        width: r.s(12),
                        height: r.s(12),
                      ),
                      SizedBox(width: r.x(5)),
                      Expanded(
                        child: Text(
                          event.place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Arial',
                            color: visuals.dark
                                ? visuals.heading
                                : Colors.black.withValues(alpha: 0.80),
                            fontSize: r.f(8),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: r.x(8)),
          Container(
            width: r.s(24),
            height: r.s(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: visuals.dark ? const Color(0xFF4D2639) : visuals.pill,
              border: Border.all(color: AppVisuals.accent, width: 0.5),
            ),
            child: Icon(
              Icons.chevron_right,
              size: r.s(14),
              color: AppVisuals.accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandedEventCard extends StatelessWidget {
  const _ExpandedEventCard({
    required this.event,
    required this.r,
    required this.wideLayout,
    required this.onCollapse,
    required this.onOpenMap,
  });

  final EventData event;
  final AppResponsive r;
  final bool wideLayout;
  final VoidCallback onCollapse;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final innerShadow = _cardShadow;
    final imageHeight = wideLayout ? r.y(148) : r.y(132);
    final sheetOverlap = r.y(28);

    return Container(
      padding: EdgeInsets.all(r.s(6)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(15)),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(r.s(10)),
                      ),
                      child: SizedBox(
                        height: imageHeight - sheetOverlap,
                        child: Stack(
                          fit: StackFit.expand,
                          clipBehavior: Clip.none,
                          children: [
                            Positioned(
                              top: 0,
                              left: 0,
                              right: 0,
                              height: imageHeight,
                              child: Image.asset(
                                event.asset,
                                cacheWidth: 720,
                                gaplessPlayback: true,
                                fit: BoxFit.cover,
                              ),
                            ),
                            Positioned(
                              left: r.x(4.5),
                              top: r.y(4.5),
                              child: _DateBadge(event: event, r: r),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(
                        r.x(16),
                        r.y(8),
                        r.x(12),
                        r.y(12),
                      ),
                      decoration: BoxDecoration(
                        color: visuals.card,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(r.s(10)),
                        ),
                        boxShadow: innerShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  event.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: 'Arial',
                                    color: visuals.heading,
                                    fontSize: r.f(14),
                                    height: 16 / 14,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              SizedBox(width: r.x(8)),
                              _EventKind(event: event, r: r, large: true),
                            ],
                          ),
                          SizedBox(height: r.y(8)),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: visuals.heading.withValues(alpha: 0.10),
                          ),
                          SizedBox(height: r.y(8)),
                          Text(
                            event.description,
                            style: TextStyle(
                              fontFamily: 'Arial',
                              color: visuals.dark
                                  ? visuals.heading
                                  : Colors.black.withValues(alpha: 0.70),
                              fontSize: r.f(12),
                              height: 16 / 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: r.x(8)),
              Padding(
                padding: EdgeInsets.fromLTRB(0, r.y(31), r.x(6), 0),
                child: InkWell(
                  onTap: onCollapse,
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: r.s(24),
                    height: r.s(24),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: visuals.dark
                          ? const Color(0xFF4D2639)
                          : visuals.pill,
                      border: Border.all(color: AppVisuals.accent, width: 0.5),
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: r.s(16),
                      color: AppVisuals.accent,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(r.x(10), r.y(10), r.x(8), r.y(6)),
            child: Row(
              children: [
                SvgPicture.asset(
                  AppAssets.mapPin,
                  width: r.s(16),
                  height: r.s(16),
                ),
                SizedBox(width: r.x(10)),
                Expanded(
                  child: Text(
                    event.place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      color: visuals.dark
                          ? visuals.heading
                          : Colors.black.withValues(alpha: 0.80),
                      fontSize: r.f(16),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: r.x(10)),
                SizedBox(
                  width: r.x(134),
                  height: r.y(24),
                  child: PressScale(
                    pressedScale: 0.95,
                    onTap: onOpenMap,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: r.x(10)),
                      decoration: const ShapeDecoration(
                        color: AppVisuals.accent,
                        shape: StadiumBorder(),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Начать маршрут',
                        maxLines: 1,
                        style: TextStyle(
                          fontFamily: 'Russo One',
                          color: visuals.dark ? visuals.heading : Colors.white,
                          fontSize: r.f(10),
                          fontWeight: FontWeight.w400,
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.event, required this.r});

  final EventData event;
  final AppResponsive r;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      constraints: BoxConstraints(minWidth: r.x(34)),
      padding: EdgeInsets.symmetric(horizontal: r.x(5), vertical: r.y(4)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(8)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            event.day,
            style: TextStyle(
              color: AppVisuals.accent,
              fontFamily: 'Russo One',
              fontSize: r.f(17),
              height: 1.0,
            ),
          ),
          SizedBox(height: r.y(2)),
          Text(
            event.month,
            style: TextStyle(
              fontFamily: 'Arial',
              color: visuals.heading,
              fontSize: r.f(10),
              fontWeight: FontWeight.w700,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }
}

class _EventKind extends StatelessWidget {
  const _EventKind({required this.event, required this.r, this.large = false});

  final EventData event;
  final AppResponsive r;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? r.x(12) : r.x(8),
        vertical: r.y(2),
      ),
      decoration: BoxDecoration(
        color: visuals.dark ? const Color(0xFF4D2639) : visuals.pill,
        borderRadius: BorderRadius.circular(r.s(50)),
      ),
      child: Text(
        event.kind,
        style: TextStyle(
          fontFamily: 'Arial',
          color: AppVisuals.accent,
          fontSize: large ? r.f(12) : r.f(10),
          height: 1.15,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
