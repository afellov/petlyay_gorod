import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/liquid_glass.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/events/data/event_data.dart';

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
    final horizontalPad = r.screenWidth <= 500
        ? r.x(16)
        : (r.screenWidth * 0.04).clamp(16.0, 36.0);
    final twoColumns = r.screenWidth >= 740;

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
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1140),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: events.isEmpty
                                ? Center(
                                    child: Text(
                                      'По выбранным фильтрам событий нет',
                                      style: TextStyle(
                                        fontFamily: 'Arial',
                                        fontSize: r.f(14),
                                        color: visuals.muted,
                                      ),
                                    ),
                                  )
                                : SingleChildScrollView(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    padding: EdgeInsets.fromLTRB(
                                      horizontalPad,
                                      r.y(12) +
                                          r.s(32) +
                                          r.y(22) +
                                          r.y(40) +
                                          (_showSearch
                                              ? r.y(10) + r.y(54) + r.y(14)
                                              : r.y(22)),
                                      horizontalPad,
                                      scrollBottomPad,
                                    ),
                                    child: LayoutBuilder(
                                      builder: (context, constraints) {
                                        final gap = r.y(12);
                                        final itemWidth = twoColumns
                                            ? (constraints.maxWidth - gap) / 2
                                            : constraints.maxWidth;
                                        return Wrap(
                                          spacing: gap,
                                          runSpacing: gap,
                                          children: [
                                            for (
                                              var index = 0;
                                              index < events.length;
                                              index++
                                            )
                                              RepaintBoundary(
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 300,
                                                  ),
                                                  curve: Curves.easeInOutCubic,
                                                  width: _expandedIndex == index
                                                      ? constraints.maxWidth
                                                      : itemWidth,
                                                  child: SmoothExpandSwitcher(
                                                    duration: const Duration(
                                                      milliseconds: 300,
                                                    ),
                                                    expanded:
                                                        _expandedIndex == index,
                                                    collapsedChild:
                                                        GestureDetector(
                                                          behavior:
                                                              HitTestBehavior
                                                                  .opaque,
                                                          onTap: () => setState(
                                                            () =>
                                                                _expandedIndex =
                                                                    index,
                                                          ),
                                                          child: _EventListCard(
                                                            event:
                                                                events[index],
                                                            r: r,
                                                          ),
                                                        ),
                                                    expandedChild:
                                                        _ExpandedEventCard(
                                                          event: events[index],
                                                          r: r,
                                                          onCollapse: () =>
                                                              setState(
                                                                () =>
                                                                    _expandedIndex =
                                                                        null,
                                                              ),
                                                          onOpenMap:
                                                              widget.onOpenMap,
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
                                            visuals.page.withValues(
                                              alpha: 0.80,
                                            ),
                                            visuals.page.withValues(
                                              alpha: 0.42,
                                            ),
                                            visuals.page.withValues(alpha: 0.0),
                                          ],
                                          stops: const [0.0, 0.60, 1.0],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        horizontalPad,
                                        r.y(12),
                                        horizontalPad,
                                        0,
                                      ),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: _BackButton(
                                          r: r,
                                          onPressed: widget.onBack,
                                        ),
                                      ),
                                    ),
                                    Padding(
                                      padding: EdgeInsets.fromLTRB(
                                        horizontalPad,
                                        r.y(22),
                                        horizontalPad,
                                        _showSearch ? r.y(10) : r.y(16),
                                      ),
                                      child: _EventFilters(
                                        r: r,
                                        searchOpen: _showSearch,
                                        nearbyOnly: _nearbyOnly,
                                        selectedKind: _selectedKind,
                                        selectedDate: _selectedDate,
                                        onToggleSearch: () => setState(() {
                                          _showSearch = !_showSearch;
                                          if (!_showSearch) _query = '';
                                        }),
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
                                    AnimatedSize(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      curve: Curves.easeOutCubic,
                                      child: _showSearch
                                          ? Padding(
                                              padding: EdgeInsets.fromLTRB(
                                                horizontalPad,
                                                0,
                                                horizontalPad,
                                                r.y(14),
                                              ),
                                              child: TextField(
                                                onChanged: (v) =>
                                                    setState(() => _query = v),
                                                style: TextStyle(
                                                  color: visuals.heading,
                                                ),
                                                decoration: InputDecoration(
                                                  hintText:
                                                      'Поиск мероприятий…',
                                                  prefixIcon: const Icon(
                                                    Icons.search,
                                                  ),
                                                  isDense: true,
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          r.s(14),
                                                        ),
                                                  ),
                                                ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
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
      child: Material(
        color: visuals.card,
        elevation: visuals.dark ? 0 : 1,
        borderRadius: BorderRadius.circular(r.s(5)),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            Icons.chevron_left,
            size: r.s(24),
            color: visuals.heading,
          ),
        ),
      ),
    );
  }
}

class _EventFilters extends StatelessWidget {
  const _EventFilters({
    required this.r,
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
    return Row(
      children: [
        GestureDetector(
          onTap: onToggleSearch,
          child: _FilterIcon(
            icon: AppAssets.search,
            r: r,
            selected: searchOpen,
          ),
        ),
        SizedBox(width: r.x(12)),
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
            selected: true,
            activeTint: true,
          ),
        ),
        SizedBox(width: r.x(12)),
        GestureDetector(
          onTap: onToggleNearby,
          child: _FilterPill(
            r: r,
            selected: nearbyOnly,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: r.x(10)),
              child: Text(
                'Рядом',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: 'Arial',
                  color: nearbyOnly ? AppVisuals.accent : visuals.heading,
                  fontSize: r.f(14),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: r.x(12)),
        Expanded(
          child: PopupMenuButton<String>(
            initialValue: selectedDate,
            onSelected: onSelectDate,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Все', child: Text('Выбрать дату')),
              PopupMenuItem(value: '24 мая', child: Text('24 мая')),
              PopupMenuItem(value: '10 апреля', child: Text('10 апреля')),
              PopupMenuItem(value: '13 января', child: Text('13 января')),
            ],
            child: _FilterPill(
              r: r,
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
                        fontSize: r.f(14),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: r.x(4)),
                  Icon(
                    Icons.keyboard_arrow_down,
                    size: r.s(18),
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
    this.selected = false,
    this.activeTint = false,
  });

  final String icon;
  final AppResponsive r;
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
      width: r.x(50),
      height: r.y(40),
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(15)),
        fillColor: fillColor,
        frostBlur: 5.0,
        refraction: false,
        child: Center(
          child: SvgPicture.asset(
            icon,
            width: r.s(20),
            height: r.s(20),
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
    required this.child,
    this.selected = false,
  });

  final AppResponsive r;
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
      height: r.y(32),
      child: LiquidGlass(
        borderRadius: BorderRadius.circular(r.s(10)),
        fillColor: fillColor,
        frostBlur: 5.0,
        refraction: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: r.x(10)),
          child: Center(child: child),
        ),
      ),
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
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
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
    required this.onCollapse,
    required this.onOpenMap,
  });

  final EventData event;
  final AppResponsive r;
  final VoidCallback onCollapse;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: EdgeInsets.all(r.s(6)),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(r.s(15)),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 4)],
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
                      borderRadius: BorderRadius.circular(r.s(10)),
                      child: SizedBox(
                        height: r.y(140),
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
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        r.x(10),
                        r.y(10),
                        r.x(4),
                        r.y(6),
                      ),
                      child: Row(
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
                    ),
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: visuals.heading.withValues(alpha: 0.14),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        r.x(10),
                        r.y(8),
                        r.x(4),
                        r.y(6),
                      ),
                      child: Text(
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
                SizedBox(width: r.x(8)),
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
                      fontSize: r.f(15),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(width: r.x(10)),
                SizedBox(
                  width: r.x(134),
                  height: r.y(26),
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
