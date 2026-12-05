import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/features/events/data/event_data.dart';

const _darkFilterFill = Color(0xFF4D2639);
const _lightShadows = [BoxShadow(color: Color(0x40000000), blurRadius: 4)];

class EventsScreen extends StatefulWidget {
  const EventsScreen({
    super.key,
    required this.onBack,
    required this.onOpenMap,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenMap;

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  int? expandedIndex;
  bool _showSearch = false;
  bool _nearbyOnly = true;
  String _selectedKind = 'Все';
  String _query = '';

  List<EventData> get _filteredEvents {
    return allEvents.where((e) {
      if (_selectedKind != 'Все' && e.kind != _selectedKind) return false;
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
    final width = MediaQuery.sizeOf(context).width;
    final scale = ((width - 32) / 408).clamp(.78, 1.1);
    final events = _filteredEvents;

    return Scaffold(
      backgroundColor: AppVisuals.of(context).page,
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
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20 * scale,
                          8,
                          20 * scale,
                          0,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _BackButton(onPressed: widget.onBack),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          20 * scale,
                          16 * scale,
                          20 * scale,
                          _showSearch ? 10 : 20 * scale,
                        ),
                        child: _EventFilters(
                          scale: scale,
                          searchOpen: _showSearch,
                          nearbyOnly: _nearbyOnly,
                          selectedKind: _selectedKind,
                          onToggleSearch: () => setState(() {
                            _showSearch = !_showSearch;
                            if (!_showSearch) _query = '';
                          }),
                          onToggleNearby: () =>
                              setState(() => _nearbyOnly = !_nearbyOnly),
                          onSelectKind: (kind) => setState(() {
                            _selectedKind = kind;
                            expandedIndex = null;
                          }),
                        ),
                      ),
                      if (_showSearch)
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            20 * scale,
                            0,
                            20 * scale,
                            14 * scale,
                          ),
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: TextStyle(
                              color: AppVisuals.of(context).heading,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Поиск мероприятий…',
                              prefixIcon: const Icon(Icons.search),
                              isDense: true,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                            20 * scale,
                            0,
                            20 * scale,
                            118,
                          ),
                          itemCount: events.length,
                          separatorBuilder: (_, _) =>
                              SizedBox(height: 12 * scale),
                          itemBuilder: (context, index) => AnimatedCrossFade(
                            duration: const Duration(milliseconds: 320),
                            sizeCurve: Curves.easeInOutCubic,
                            firstCurve: Curves.easeOut,
                            secondCurve: Curves.easeIn,
                            crossFadeState: expandedIndex == index
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: GestureDetector(
                              onTap: () =>
                                  setState(() => expandedIndex = index),
                              child: _EventListCard(
                                event: events[index],
                                scale: scale,
                              ),
                            ),
                            secondChild: _ExpandedEventCard(
                              event: events[index],
                              scale: scale,
                              onCollapse: () =>
                                  setState(() => expandedIndex = null),
                              onOpenMap: widget.onOpenMap,
                            ),
                          ),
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

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppVisuals.of(context).card,
    elevation: AppVisuals.of(context).dark ? 0 : 1,
    borderRadius: BorderRadius.circular(7),
    child: InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(7),
      child: SizedBox(
        width: 30,
        height: 30,
        child: Icon(
          Icons.chevron_left,
          size: 26,
          color: AppVisuals.of(context).heading,
        ),
      ),
    ),
  );
}

class _EventFilters extends StatelessWidget {
  const _EventFilters({
    required this.scale,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.selectedKind,
    required this.onToggleSearch,
    required this.onToggleNearby,
    required this.onSelectKind,
  });

  final double scale;
  final bool searchOpen;
  final bool nearbyOnly;
  final String selectedKind;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleNearby;
  final ValueChanged<String> onSelectKind;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      GestureDetector(
        onTap: onToggleSearch,
        child: _FilterIcon(
          icon: AppAssets.search,
          scale: scale,
          selected: searchOpen,
        ),
      ),
      SizedBox(width: 10 * scale),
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
          scale: scale,
          selected: selectedKind != 'Все',
        ),
      ),
      SizedBox(width: 10 * scale),
      GestureDetector(
        onTap: onToggleNearby,
        child: _FilterPill(
          scale: scale,
          height: 36,
          selected: nearbyOnly,
          child: Text(
            'Рядом',
            maxLines: 1,
            style: TextStyle(
              color: nearbyOnly
                  ? AppVisuals.accent
                  : AppVisuals.of(context).heading,
              fontSize: 12 * scale,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
      SizedBox(width: 10 * scale),
      Expanded(
        child: PopupMenuButton<String>(
          initialValue: selectedKind,
          onSelected: onSelectKind,
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'Все', child: Text('Любая дата')),
            PopupMenuItem(value: 'лекция', child: Text('24 мая')),
            PopupMenuItem(value: 'экскурсия', child: Text('10 апреля')),
          ],
          child: _FilterPill(
            scale: scale,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    selectedKind == 'Все' ? 'Выбрать дату' : selectedKind,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppVisuals.of(context).heading,
                      fontSize: 12 * scale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 17 * scale,
                  color: AppVisuals.of(context).heading,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _FilterIcon extends StatelessWidget {
  const _FilterIcon({
    required this.icon,
    required this.scale,
    this.selected = false,
  });

  final String icon;
  final double scale;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      width: 50 * scale,
      height: 40 * scale,
      decoration: BoxDecoration(
        color: selected
            ? visuals.dark
                  ? _darkFilterFill.withValues(alpha: .7)
                  : visuals.pill
            : visuals.card,
        borderRadius: BorderRadius.circular(10 * scale),
        boxShadow: visuals.dark ? null : _lightShadows,
      ),
      alignment: Alignment.center,
      child: SvgPicture.asset(
        icon,
        width: 18 * scale,
        height: 18 * scale,
        colorFilter: ColorFilter.mode(
          selected ? AppVisuals.accent : visuals.heading,
          BlendMode.srcIn,
        ),
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.scale,
    required this.child,
    this.height = 36,
    this.selected = false,
  });

  final double scale;
  final Widget child;
  final double height;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: height * scale,
      padding: EdgeInsets.symmetric(horizontal: 9 * scale),
      decoration: BoxDecoration(
        color: selected
            ? visuals.dark
                  ? _darkFilterFill.withValues(alpha: .7)
                  : visuals.pill
            : visuals.card,
        borderRadius: BorderRadius.circular(10 * scale),
        boxShadow: visuals.dark ? null : _lightShadows,
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event, required this.scale});

  final EventData event;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final imageWidth = (MediaQuery.sizeOf(context).width - 32) * .42;
    final cardHeight = 98 * scale;

    return Container(
      height: cardHeight,
      padding: EdgeInsets.fromLTRB(
        5 * scale,
        6.5 * scale,
        12 * scale,
        6.5 * scale,
      ),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(16 * scale),
        boxShadow: visuals.dark ? null : _lightShadows,
      ),
      child: Row(
        children: [
          SizedBox(
            width: imageWidth,
            height: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(11 * scale),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(event.asset, fit: BoxFit.cover),
                  Positioned(
                    left: 5 * scale,
                    top: 4 * scale,
                    child: _DateBadge(event: event, scale: scale),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 9 * scale),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 2 * scale),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _EventKind(event: event, scale: scale),
                  SizedBox(height: 6 * scale),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topLeft,
                      child: Text(
                        event.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: visuals.heading,
                          fontSize: 15 * scale,
                          height: 1.05,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      SvgPicture.asset(
                        AppAssets.mapPin,
                        width: 11 * scale,
                        height: 11 * scale,
                      ),
                      SizedBox(width: 4 * scale),
                      Expanded(
                        child: Text(
                          event.place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: visuals.heading,
                            fontSize: 7.5 * scale,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 5 * scale),
          Container(
            width: 24 * scale,
            height: 24 * scale,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: visuals.dark
                  ? _darkFilterFill.withValues(alpha: .7)
                  : visuals.pill,
              border: Border.all(color: AppVisuals.accent, width: .5 * scale),
            ),
            child: Icon(
              Icons.chevron_right,
              size: 14 * scale,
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
    required this.scale,
    required this.onCollapse,
    required this.onOpenMap,
  });

  final EventData event;
  final double scale;
  final VoidCallback onCollapse;
  final VoidCallback onOpenMap;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      height: 308 * scale,
      padding: EdgeInsets.all(6 * scale),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(16 * scale),
        border: Border.all(color: visuals.heading.withValues(alpha: .1)),
        boxShadow: visuals.dark ? null : _lightShadows,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10 * scale),
                      child: SizedBox(
                        height: 100 * scale,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(event.asset, fit: BoxFit.cover),
                            Positioned(
                              left: 5 * scale,
                              top: 4 * scale,
                              child: _DateBadge(event: event, scale: scale),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        10 * scale,
                        7 * scale,
                        10 * scale,
                        7 * scale,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              event.title,
                              maxLines: 2,
                              style: TextStyle(
                                color: visuals.heading,
                                fontSize: 14 * scale,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          _EventKind(event: event, scale: scale),
                        ],
                      ),
                    ),
                    Container(
                      height: 121 * scale,
                      padding: EdgeInsets.all(10 * scale),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: visuals.heading.withValues(alpha: .12),
                        ),
                        borderRadius: BorderRadius.circular(10 * scale),
                      ),
                      child: Text(
                        event.description,
                        style: TextStyle(
                          color: visuals.body,
                          fontSize: 11 * scale,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 13 * scale),
              Padding(
                padding: EdgeInsets.only(top: 36 * scale),
                child: InkWell(
                  onTap: onCollapse,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 24 * scale,
                    height: 24 * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: visuals.dark
                          ? _darkFilterFill.withValues(alpha: .7)
                          : visuals.pill,
                      border: Border.all(color: AppVisuals.accent, width: .5),
                    ),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      size: 16 * scale,
                      color: AppVisuals.accent,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 6 * scale),
            ],
          ),
          SizedBox(height: 12 * scale),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 7 * scale),
            child: Row(
              children: [
                SvgPicture.asset(
                  AppAssets.mapPin,
                  width: 17 * scale,
                  height: 17 * scale,
                ),
                SizedBox(width: 7 * scale),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      event.place,
                      maxLines: 1,
                      style: TextStyle(
                        color: visuals.heading,
                        fontSize: 16 * scale,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8 * scale),
                SizedBox(
                  width: (MediaQuery.sizeOf(context).width - 32) * .40,
                  height: 22 * scale,
                  child: ElevatedButton(
                    onPressed: onOpenMap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppVisuals.accent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: EdgeInsets.symmetric(horizontal: 15 * scale),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Начать маршрут',
                      style: TextStyle(
                        fontSize: 9 * scale,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4 * scale),
        ],
      ),
    );
  }
}

class _DateBadge extends StatelessWidget {
  const _DateBadge({required this.event, required this.scale});

  final EventData event;
  final double scale;

  @override
  Widget build(BuildContext context) => Container(
    width: 36 * scale,
    padding: EdgeInsets.symmetric(vertical: 2 * scale),
    decoration: BoxDecoration(
      color: AppVisuals.of(context).card,
      borderRadius: BorderRadius.circular(7 * scale),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          event.day,
          style: TextStyle(
            color: AppVisuals.accent,
            fontFamily: 'Russo One',
            fontSize: 15 * scale,
            height: 1,
          ),
        ),
        Text(
          event.month,
          style: TextStyle(
            color: AppVisuals.of(context).heading,
            fontSize: 8 * scale,
            fontWeight: FontWeight.w700,
            height: 1.1,
          ),
        ),
      ],
    ),
  );
}

class _EventKind extends StatelessWidget {
  const _EventKind({required this.event, required this.scale});

  final EventData event;
  final double scale;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 6 * scale, vertical: 2 * scale),
    decoration: BoxDecoration(
      color: AppVisuals.of(context).dark
          ? _darkFilterFill.withValues(alpha: .7)
          : AppVisuals.of(context).pill,
      borderRadius: BorderRadius.circular(10 * scale),
    ),
    child: Text(
      event.kind,
      style: TextStyle(
        color: AppVisuals.accent,
        fontSize: 8 * scale,
        height: 1,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
