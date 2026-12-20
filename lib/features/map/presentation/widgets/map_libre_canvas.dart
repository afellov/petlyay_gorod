import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_widgets.dart';
import 'package:walk_city/features/map/data/map_config.dart';
import 'package:walk_city/features/map/data/map_spots.dart';
import 'package:walk_city/features/map/domain/walking_route.dart';
import 'package:walk_city/features/map/presentation/controllers/map_route_controller.dart';

const _lightStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
const _darkStyleUrl = 'https://tiles.openfreemap.org/styles/fiord';

class MapLibreCanvas extends StatelessWidget {
  const MapLibreCanvas({
    super.key,
    required this.active,
    required this.enableNativeMap,
    required this.isTestEnv,
    required this.initialCenter,
    required this.controller,
    required this.detailMarkersNotifier,
    required this.styleReadyNotifier,
    required this.mapControllerGetter,
    required this.onMapCreated,
    required this.onStyleLoaded,
    required this.onCameraMove,
    required this.onUserPan,
    required this.onClick,
    required this.onLongClick,
  });

  final bool active;
  final bool enableNativeMap;
  final bool isTestEnv;
  final Geographic initialCenter;
  final MapRouteController controller;
  final ValueNotifier<bool> detailMarkersNotifier;
  final ValueNotifier<bool> styleReadyNotifier;
  final MapController? Function() mapControllerGetter;
  final ValueChanged<MapController> onMapCreated;
  final ValueChanged<StyleController> onStyleLoaded;
  final ValueChanged<MapEventCameraMove> onCameraMove;
  final VoidCallback onUserPan;
  final ValueChanged<MapEventClick> onClick;
  final ValueChanged<Geographic> onLongClick;

  List<Feature<LineString>> _remainingPolylines() {
    final activeRoute = controller.activeRoute;
    final split = controller.routeProgress;
    if (activeRoute != null && controller.routeActive) {
      final pts = (split != null && split.remainingCoordinates.length >= 2)
          ? split.remainingCoordinates
          : activeRoute.coordinates;
      if (pts.length >= 2) {
        return [Feature(geometry: LineString.from(pts))];
      }
    }
    if (controller.isEvrazMode &&
        (controller.routeActive ||
            controller.isEvrazSelected ||
            controller.evrazPaused)) {
      if (activeRoute != null && activeRoute.coordinates.length >= 2) {
        return [Feature(geometry: LineString.from(activeRoute.coordinates))];
      }
      return [
        Feature(
          geometry: LineString.from([
            for (final wp in evrazWaypoints) wp.point,
          ]),
        ),
      ];
    }
    return const [];
  }

  List<Feature<LineString>> _completedPolylines() {
    final split = controller.routeProgress;
    if (!controller.routeActive ||
        split == null ||
        split.completedCoordinates.length < 2) {
      return const [];
    }
    return [Feature(geometry: LineString.from(split.completedCoordinates))];
  }

  bool _isSpotInsideViewport(MapController? mapCtrl, MapSpot spot) {
    if (mapCtrl == null) return true;
    try {
      final b = mapCtrl.getVisibleBounds();
      return spot.point.lat >= b.south - 0.015 &&
          spot.point.lat <= b.north + 0.015 &&
          spot.point.lon >= b.west - 0.025 &&
          spot.point.lon <= b.east + 0.025;
    } catch (_) {
      return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);

    if (!enableNativeMap || isTestEnv) {
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _TestMapSurface(
          visuals: visuals,
          spots: controller.visibleSpots,
          selectedSpotId: controller.selectedSpot?.id,
          showStandingPhoenix: controller.showStandingPhoenixMarker,
          activeRoute: controller.activeRoute,
          onSelectSpot: controller.selectSpot,
        ),
      );
    }

    return RepaintBoundary(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([controller, detailMarkersNotifier]),
            builder: (context, _) {
              final spots = controller.visibleSpots;
              final showDetails = detailMarkersNotifier.value;
              final remaining = _remainingPolylines();
              final completed = _completedPolylines();
              final routeColor =
                  controller.isEvrazMode ? EvrazColors.orange : AppVisuals.accent;
              final loc = controller.location;
              final selected = controller.selectedSpot;
              final checkpoints = selected?.checkpoints ?? const [];

              return MapLibreMap(
                paused: !active,
                options: MapOptions(
                  style: MapStyle.url(
                    visuals.dark ? _darkStyleUrl : _lightStyleUrl,
                  ),
                  initCamera: CameraUpdate.position(
                    center: initialCenter,
                    zoom: MapConfig.INITIAL_ZOOM,
                    pitch: MapConfig.INITIAL_PITCH,
                    bearing: MapConfig.INITIAL_BEARING,
                  ),
                  minZoom: MapConfig.MIN_ZOOM,
                  maxZoom: MapConfig.MAX_ZOOM,
                  minPitch: 0,
                  maxPitch: MapConfig.MAX_PITCH,
                  maxBounds: MapConfig.NOVOKUZNETSK_BOUNDS,
                  gestures: const MapGestures(rotateThreshold: 12),
                ),
                onMapCreated: onMapCreated,
                onStyleLoaded: onStyleLoaded,
                onCameraMove: (event) {
                  if (event.reason == CameraChangeReason.gesture) {
                    onUserPan();
                  }
                  onCameraMove(event);
                },
                onClick: onClick,
                onLongClick: (event) => onLongClick(event.point),
                layers: [
                  if (completed.isNotEmpty)
                    PolylineLayer(
                      id: 'completed-route-line',
                      polylines: completed,
                      color: Expression.literal(
                        routeColor.withValues(alpha: 0.35),
                      ),
                      width: const Expression.literal(4.0),
                    ),
                  if (remaining.isNotEmpty) ...[
                    PolylineLayer(
                      id: 'active-route-glow',
                      polylines: remaining,
                      color: Expression.literal(routeColor),
                      opacity: const Expression.literal(0.28),
                      width: const Expression.literal(12),
                      blur: const Expression.literal(4),
                    ),
                    PolylineLayer(
                      id: 'active-route-line',
                      polylines: remaining,
                      color: Expression.literal(routeColor),
                      width: const Expression.literal(5.0),
                    ),
                  ],
                ],
                children: [
                  if (showDetails)
                    WidgetLayer(
                      allowInteraction: true,
                      markers: [
                        Marker(
                          point: loc.effectivePoint,
                          size: Size.square(r.s(46)),
                          alignment: Alignment.center,
                          child: _UserLocationPuck(
                            headingDegrees: loc.headingDegrees,
                            isSimulated: loc.isSimulated,
                          ),
                        ),
                        if (controller.routeActive && checkpoints.isNotEmpty)
                          for (var i = 0; i < checkpoints.length; i++)
                            Marker(
                              point: checkpoints[i],
                              size: Size.square(r.s(26)),
                              alignment: Alignment.center,
                              child: _WaypointNumberDot(
                                index: i + 1,
                                completed: i < controller.completedPoints,
                              ),
                            ),
                        for (final spot in spots)
                          if (_isSpotInsideViewport(mapControllerGetter(), spot))
                            if (spot.id == 'evraz' &&
                                controller.showStandingPhoenixMarker)
                              Marker(
                                point: spot.point,
                                size: Size(r.x(118), r.y(148)),
                                alignment: Alignment.bottomCenter,
                                child: GestureDetector(
                                  onTap: () => controller.selectSpot(spot),
                                  child: const EvrazPhoenixMapPin(),
                                ),
                              )
                            else if (spot.id != 'evraz')
                              Marker(
                                point: spot.point,
                                size: Size.square(r.s(50)),
                                alignment: Alignment.center,
                                child: GestureDetector(
                                  onTap: () => controller.selectSpot(spot),
                                  child: _MapPin(
                                    selected: selected?.id == spot.id,
                                    partner: spot.partner,
                                  ),
                                ),
                              ),
                        if (controller.isEvrazMode)
                          for (final wp in evrazWaypoints)
                            Marker(
                              point: wp.point,
                              size: Size.square(r.s(36)),
                              alignment: Alignment.center,
                              child: GestureDetector(
                                onTap: () => controller.selectEvrazWaypoint(wp),
                                child: EvrazOrangeMarker(
                                  selected:
                                      controller.selectedEvrazWaypoint?.id ==
                                          wp.id,
                                ),
                              ),
                            ),
                      ],
                    ),
                ],
              );
            },
          ),
          Positioned.fill(
            child: ValueListenableBuilder<bool>(
              valueListenable: styleReadyNotifier,
              builder: (context, ready, _) => IgnorePointer(
                ignoring: ready,
                child: AnimatedOpacity(
                  opacity: ready ? 0.0 : 1.0,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutCubic,
                  child: ColoredBox(color: visuals.page),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserLocationPuck extends StatefulWidget {
  const _UserLocationPuck({
    required this.headingDegrees,
    required this.isSimulated,
  });

  final double? headingDegrees;
  final bool isSimulated;

  @override
  State<_UserLocationPuck> createState() => _UserLocationPuckState();
}

class _UserLocationPuckState extends State<_UserLocationPuck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final puckColor =
        widget.isSimulated ? const Color(0xFF0099FF) : AppVisuals.accent;
    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (widget.headingDegrees != null)
            Transform.rotate(
              angle: widget.headingDegrees! * math.pi / 180.0,
              child: CustomPaint(
                size: const Size.square(44),
                painter: _HeadingConePainter(color: puckColor),
              ),
            ),
          AnimatedBuilder(
            animation: _pulseCtrl,
            builder: (context, _) {
              final t = _pulseCtrl.value;
              return Container(
                width: 18 + 20 * t,
                height: 18 + 20 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: puckColor.withValues(alpha: (1 - t) * 0.28),
                ),
              );
            },
          ),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: puckColor,
              border: Border.all(color: Colors.white, width: 2.5),
              boxShadow: [
                BoxShadow(
                  color: puckColor.withValues(alpha: 0.45),
                  blurRadius: 6,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeadingConePainter extends CustomPainter {
  const _HeadingConePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: size.width * 0.48);
    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..arcTo(rect, -math.pi / 2 - 0.42, 0.84, false)
      ..close();
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.42),
          color.withValues(alpha: 0.0),
        ],
      ).createShader(rect);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_HeadingConePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _WaypointNumberDot extends StatelessWidget {
  const _WaypointNumberDot({required this.index, required this.completed});

  final int index;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: completed ? const Color(0xFF15B300) : Colors.white,
        border: Border.all(
          color: completed ? Colors.white : AppVisuals.accent,
          width: 2.2,
        ),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        '$index',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: completed ? Colors.white : AppVisuals.accent,
        ),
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
      curve: Curves.easeOutCubic,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pinColor,
          border: Border.all(color: Colors.white, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: (selected ? pinColor : Colors.black).withValues(
                alpha: selected ? 0.45 : 0.30,
              ),
              blurRadius: selected ? 12 : 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(
          partner ? Icons.storefront_rounded : Icons.flag_rounded,
          color: Colors.white,
          size: 19,
        ),
      ),
    );
  }
}

class _TestMapSurface extends StatelessWidget {
  const _TestMapSurface({
    required this.visuals,
    required this.spots,
    required this.selectedSpotId,
    required this.showStandingPhoenix,
    required this.activeRoute,
    required this.onSelectSpot,
  });

  final AppVisuals visuals;
  final List<MapSpot> spots;
  final String? selectedSpotId;
  final bool showStandingPhoenix;
  final WalkingRoute? activeRoute;
  final ValueChanged<MapSpot> onSelectSpot;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: visuals.dark ? const Color(0xFF38435C) : const Color(0xFFECEAF0),
      ),
      child: Center(
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            for (final spot in spots)
              GestureDetector(
                onTap: () => onSelectSpot(spot),
                child: spot.id == 'evraz' && showStandingPhoenix
                    ? const EvrazPhoenixMapPin(size: Size(76, 95))
                    : SizedBox(
                        width: 44,
                        height: 44,
                        child: _MapPin(
                          selected: selectedSpotId == spot.id,
                          partner: spot.partner,
                        ),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}
