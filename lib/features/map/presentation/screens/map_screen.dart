import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:latlong2/latlong.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';

class _MapSpot {
  const _MapSpot({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.distance,
    required this.xp,
    required this.points,
    required this.point,
    this.partner = false,
  });

  final String id;
  final String category;
  final String title;
  final String subtitle;
  final String distance;
  final String xp;
  final String points;
  final LatLng point;
  final bool partner;
}

const _spots = <_MapSpot>[
  _MapSpot(
    id: 'evraz',
    category: 'ЗАДАНИЯ',
    title: 'Металлургический код',
    subtitle: 'Пройди маршрут по достопримечательностям Евраза',
    distance: '1 км',
    xp: '+100 XP',
    points: '+150 Б.',
    point: LatLng(53.7575, 87.1361),
  ),
  _MapSpot(
    id: 'fortress',
    category: 'ЗАДАНИЯ',
    title: 'Кузнецкая крепость',
    subtitle: 'Познакомься с историей южного форпоста Кузбасса',
    distance: '1.8 км',
    xp: '+120 XP',
    points: '+180 Б.',
    point: LatLng(53.7689, 87.1812),
  ),
  _MapSpot(
    id: 'surf',
    category: 'ПАРТНЁРЫ',
    title: 'Surf Coffee',
    subtitle: 'Скидка 20% и +70 баллов за покупку кофе',
    distance: '450 м',
    xp: '+40 XP',
    points: '+70 Б.',
    point: LatLng(53.7556, 87.1165),
    partner: true,
  ),
  _MapSpot(
    id: 'bardak',
    category: 'ПАРТНЁРЫ',
    title: 'Бардак',
    subtitle: 'Выполни задание партнёра и получи +90 баллов',
    distance: '650 м',
    xp: '+50 XP',
    points: '+90 Б.',
    point: LatLng(53.7528, 87.1249),
    partner: true,
  ),
  _MapSpot(
    id: 'museum',
    category: 'ПАРТНЁРЫ',
    title: 'Краеведческий музей',
    subtitle: 'Сад Металлургов и выставка истории Новокузнецка',
    distance: '900 м',
    xp: '+80 XP',
    points: '+100 Б.',
    point: LatLng(53.7611, 87.1112),
    partner: true,
  ),
];

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen>
    with SingleTickerProviderStateMixin {
  final MapController _mapController = MapController();
  late final AnimationController _zoomAnimation;
  Animation<double>? _zoomTween;
  LatLng? _zoomCenter;
  String _selectedCategory = 'ЗАДАНИЯ';
  bool _searchOpen = false;
  bool _nearbyOnly = false;
  String _query = '';
  _MapSpot? _selectedSpot;
  bool _routeActive = false;
  int _completedPoints = 3;

  @override
  void initState() {
    super.initState();
    _zoomAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(_applyZoomFrame);
  }

  void _applyZoomFrame() {
    final zoom = _zoomTween;
    final center = _zoomCenter;
    if (zoom == null || center == null) return;
    _mapController.move(center, zoom.value);
  }

  void _changeZoom(double delta) {
    final camera = _mapController.camera;
    final targetZoom = (camera.zoom + delta).clamp(4.0, 18.0);
    if (targetZoom == camera.zoom) return;

    _zoomAnimation.stop();
    _zoomCenter = camera.center;
    _zoomTween = Tween<double>(begin: camera.zoom, end: targetZoom).animate(
      CurvedAnimation(parent: _zoomAnimation, curve: Curves.easeOutCubic),
    );
    _zoomAnimation.forward(from: 0);
  }

  List<_MapSpot> get _visibleSpots => _spots.where((s) {
    if (s.category != _selectedCategory) return false;
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      if (!s.title.toLowerCase().contains(q) &&
          !s.subtitle.toLowerCase().contains(q)) {
        return false;
      }
    }
    return true;
  }).toList();

  @override
  void dispose() {
    _zoomAnimation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final spots = _visibleSpots;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Column(
        children: [
          const CustomAppBar(title: 'КАРТА'),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: FlutterMap(
                      mapController: _mapController,
                      options: const MapOptions(
                        initialCenter: LatLng(53.7596, 87.1216),
                        initialZoom: 12.6,
                        minZoom: 4,
                        maxZoom: 18,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'ru.gulyai_gorod.app',
                          tileBuilder: visuals.dark ? _darkTileBuilder : null,
                        ),
                        MarkerLayer(
                          markers: [
                            for (final spot in spots)
                              Marker(
                                point: spot.point,
                                width: 46,
                                height: 46,
                                child: GestureDetector(
                                  onTap: () => setState(() {
                                    _selectedSpot = spot;
                                    _routeActive = false;
                                    _completedPoints = 3;
                                  }),
                                  child: _MapPin(
                                    selected: _selectedSpot?.id == spot.id,
                                    partner: spot.partner,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 16,
                    right: 16,
                    child: Column(
                      children: [
                        _MapToolbar(
                          selectedCategory: _selectedCategory,
                          searchOpen: _searchOpen,
                          nearbyOnly: _nearbyOnly,
                          onToggleSearch: () => setState(() {
                            _searchOpen = !_searchOpen;
                            if (!_searchOpen) _query = '';
                          }),
                          onToggleFilter: () => setState(
                            () => _nearbyOnly = !_nearbyOnly,
                          ),
                          onCategorySelected: (category) => setState(() {
                            _selectedCategory = category;
                            _selectedSpot = null;
                            _routeActive = false;
                          }),
                        ),
                        if (_searchOpen) ...[
                          const SizedBox(height: 8),
                          Material(
                            color: visuals.card,
                            borderRadius: BorderRadius.circular(14),
                            elevation: 3,
                            child: TextField(
                              onChanged: (v) => setState(() => _query = v),
                              style: TextStyle(color: visuals.heading),
                              decoration: const InputDecoration(
                                hintText: 'Поиск на карте…',
                                prefixIcon: Icon(Icons.search),
                                border: InputBorder.none,
                                filled: false,
                                contentPadding: EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Positioned(
                    right: 16,
                    top: 0,
                    bottom: _selectedSpot != null ? 140 : 0,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ZoomButton(
                            icon: Icons.add_rounded,
                            label: 'Увеличить масштаб карты',
                            onPressed: () => _changeZoom(1),
                          ),
                          const SizedBox(height: 10),
                          _ZoomButton(
                            icon: Icons.remove_rounded,
                            label: 'Уменьшить масштаб карты',
                            onPressed: () => _changeZoom(-1),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_selectedSpot != null)
                    Positioned(
                      left: 16,
                      right: 16,
                      bottom: 106,
                      child: _SpotPreviewCard(
                        spot: _selectedSpot!,
                        routeActive: _routeActive,
                        completedPoints: _completedPoints,
                        onClose: () => setState(() {
                          _selectedSpot = null;
                          _routeActive = false;
                        }),
                        onStart: () => setState(() => _routeActive = true),
                        onStop: () => setState(() => _routeActive = false),
                        onCheckPoint: () => setState(() {
                          if (_completedPoints < 5) {
                            _completedPoints++;
                          }
                        }),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.selected, required this.partner});

  final bool selected;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final pinColor = partner ? const Color(0xFFED7817) : AppVisuals.accent;
    return AnimatedScale(
      scale: selected ? 1.18 : 1.0,
      duration: const Duration(milliseconds: 180),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pinColor,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.30),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          partner ? Icons.storefront_rounded : Icons.flag_rounded,
          color: Colors.white,
          size: 20,
        ),
      ),
    );
  }
}

class _SpotPreviewCard extends StatelessWidget {
  const _SpotPreviewCard({
    required this.spot,
    required this.routeActive,
    required this.completedPoints,
    required this.onClose,
    required this.onStart,
    required this.onStop,
    required this.onCheckPoint,
  });

  final _MapSpot spot;
  final bool routeActive;
  final int completedPoints;
  final VoidCallback onClose;
  final VoidCallback onStart;
  final VoidCallback onStop;
  final VoidCallback onCheckPoint;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final progress = completedPoints / 5;
    final pct = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: visuals.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: visuals.shadow, blurRadius: 10)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Pill(text: spot.xp),
              const SizedBox(width: 6),
              _Pill(text: spot.points),
              const SizedBox(width: 6),
              _Pill(text: spot.distance, neutral: true),
              const Spacer(),
              GestureDetector(
                onTap: onClose,
                child: Icon(Icons.close_rounded, color: visuals.muted, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            spot.title,
            style: TextStyle(
              fontFamily: 'UNCAGE',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: visuals.heading,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            spot.subtitle,
            style: TextStyle(fontSize: 12, color: visuals.body),
          ),
          const SizedBox(height: 10),
          if (!routeActive)
            SizedBox(
              width: double.infinity,
              height: 36,
              child: ElevatedButton(
                onPressed: onStart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppVisuals.accent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                child: const Text(
                  'Начать маршрут',
                  style: TextStyle(fontFamily: 'Russo One', fontSize: 13),
                ),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Пройдено $completedPoints/5 точек',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: visuals.heading,
                  ),
                ),
                Text(
                  '$pct%',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppVisuals.accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: visuals.pill,
                valueColor: const AlwaysStoppedAnimation(AppVisuals.accent),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: onCheckPoint,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppVisuals.accent,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      child: const FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Отметить точку',
                          style: TextStyle(
                            fontFamily: 'Russo One',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  height: 34,
                  child: OutlinedButton(
                    onPressed: onStop,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppVisuals.accent,
                      side: const BorderSide(color: AppVisuals.accent),
                      shape: const StadiumBorder(),
                    ),
                    child: const Text(
                      'Остановить',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.neutral = false});

  final String text;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: neutral ? visuals.page : visuals.pill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: neutral ? visuals.heading : visuals.accentText,
        ),
      ),
    );
  }
}

// Recolour the OSM layer with a restrained blue-grey palette. The default
// darkModeTileBuilder boosts saturation and leaves parks and roads too vivid.
Widget _darkTileBuilder(
  BuildContext context,
  Widget tile,
  TileImage tileImage,
) => ColorFiltered(
  colorFilter: const ColorFilter.matrix([
    .84,
    -1.54,
    -.05,
    0,
    230,
    .44,
    -1.14,
    -.05,
    0,
    242,
    .94,
    -1.64,
    -.05,
    0,
    262,
    0,
    0,
    0,
    1,
    0,
  ]),
  child: tile,
);

class _MapToolbar extends StatelessWidget {
  const _MapToolbar({
    required this.selectedCategory,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.onToggleSearch,
    required this.onToggleFilter,
    required this.onCategorySelected,
  });

  final String selectedCategory;
  final bool searchOpen;
  final bool nearbyOnly;
  final VoidCallback onToggleSearch;
  final VoidCallback onToggleFilter;
  final ValueChanged<String> onCategorySelected;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _MapIconTool(
        asset: AppAssets.search,
        label: 'Поиск',
        selected: searchOpen,
        onTap: onToggleSearch,
      ),
      const SizedBox(width: 8),
      _MapIconTool(
        asset: AppAssets.filter,
        label: 'Фильтры',
        selected: nearbyOnly,
        onTap: onToggleFilter,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _MapCategoryTool(
          label: 'ЗАДАНИЯ',
          selected: selectedCategory == 'ЗАДАНИЯ',
          onTap: () => onCategorySelected('ЗАДАНИЯ'),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: _MapCategoryTool(
          label: 'ПАРТНЁРЫ',
          selected: selectedCategory == 'ПАРТНЁРЫ',
          onTap: () => onCategorySelected('ПАРТНЁРЫ'),
        ),
      ),
    ],
  );
}

class _MapIconTool extends StatelessWidget {
  const _MapIconTool({
    required this.asset,
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
          width: 44,
          height: 40,
          alignment: Alignment.center,
          decoration: _toolDecoration(context, selected: selected),
          child: SvgPicture.asset(
            asset,
            width: 22,
            height: 22,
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
    required this.label,
    required this.selected,
    required this.onTap,
  });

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
          height: 40,
          alignment: Alignment.center,
          decoration: _toolDecoration(context, selected: selected),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: 12,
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

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: const CircleBorder(),
    elevation: 3,
    shadowColor: Colors.black.withValues(alpha: .25),
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon, size: 24),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
    ),
  );
}

BoxDecoration _toolDecoration(BuildContext context, {required bool selected}) {
  final visuals = AppVisuals.of(context);
  final theme = Theme.of(context);
  return BoxDecoration(
    color: selected
        ? (visuals.dark ? const Color(0xFF462134) : visuals.pill)
        : visuals.card,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(
      color: theme.colorScheme.onSurface.withValues(alpha: .1),
    ),
    boxShadow: visuals.dark
        ? null
        : [BoxShadow(color: visuals.shadow, blurRadius: 4)],
  );
}
