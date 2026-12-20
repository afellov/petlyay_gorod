import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_motion.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_widgets.dart';
import 'package:walk_city/features/map/data/map_config.dart';
import 'package:walk_city/features/map/data/map_spots.dart';
import 'package:walk_city/features/map/presentation/controllers/map_route_controller.dart';
import 'package:walk_city/features/map/presentation/widgets/map_edge_zoom.dart';
import 'package:walk_city/features/map/presentation/widgets/map_hud.dart';
import 'package:walk_city/features/map/presentation/widgets/map_libre_canvas.dart';
import 'package:walk_city/features/map/presentation/widgets/map_toolbar.dart';
import 'package:walk_city/features/map/presentation/widgets/route_navigation_banner.dart';
import 'package:walk_city/features/map/presentation/widgets/spot_preview_card.dart';

const _initialCenter = Geographic(lon: 87.1250, lat: 53.7580);

bool get _isFlutterTest =>
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.active = true,
    this.enableNativeMap = true,
    this.onMapReady,
    this.evrazLaunchTrigger,
    this.routeController,
  });

  final bool active;
  final bool enableNativeMap;
  final VoidCallback? onMapReady;
  final ValueListenable<int>? evrazLaunchTrigger;
  final MapRouteController? routeController;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  late final MapRouteController _controller;
  late final bool _ownsController;

  MapController? _mapController;
  StyleController? _styleController;
  late bool _hasActivated;
  bool _didRequestInitialLocation = false;
  Geographic? _lastFollowedPoint;

  final ValueNotifier<double> _zoomNotifier = ValueNotifier(
    MapConfig.INITIAL_ZOOM,
  );
  final ValueNotifier<bool> _detailMarkersNotifier = ValueNotifier(
    MapConfig.INITIAL_ZOOM >= MapConfig.DETAIL_PIN_ZOOM,
  );
  final ValueNotifier<EdgeZoomSide?> _activeZoomSideNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<double> _edgePointerYNotifier = ValueNotifier(0.5);
  final ValueNotifier<bool> _styleReadyNotifier = ValueNotifier(false);

  int? _lastHapticDetent;
  int _lastHapticMs = 0;
  Timer? _styleReadyFallbackTimer;
  Timer? _filterDebounce;

  late final Ticker _inertiaTicker;
  Duration _lastTickerElapsed = Duration.zero;
  double _zoomVelocity = 0.0;
  double _unclampedZoom = MapConfig.INITIAL_ZOOM;
  Offset? _zoomAnchor;
  double _preferred3dPitch = MapConfig.INITIAL_PITCH;

  final GlobalKey _mapViewportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _ownsController = widget.routeController == null;
    _controller = widget.routeController ?? MapRouteController();
    _controller.addListener(_onControllerChanged);

    _hasActivated = widget.active;
    _inertiaTicker = createTicker(_onInertiaTick);
    widget.evrazLaunchTrigger?.addListener(_onEvrazLaunchTriggered);
    AppProgressController.instance.pendingMapTarget.addListener(
      _consumePendingMapTarget,
    );

    if (_hasActivated) {
      _armStyleReadyFallback();
      _requestInitialLocationIfNeeded();
      _consumePendingMapTarget();
    }
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.evrazLaunchTrigger != widget.evrazLaunchTrigger) {
      oldWidget.evrazLaunchTrigger?.removeListener(_onEvrazLaunchTriggered);
      widget.evrazLaunchTrigger?.addListener(_onEvrazLaunchTriggered);
    }
    if (widget.active && !_hasActivated) {
      _hasActivated = true;
      _armStyleReadyFallback();
      _requestInitialLocationIfNeeded();
    }
    if (widget.active) {
      _consumePendingMapTarget();
    } else {
      _stopInertia();
    }
  }

  void _onControllerChanged() {
    if (!mounted) return;
    final toast = _controller.pendingToastMessage;
    if (toast != null) {
      _controller.pendingToastMessage = null;
      GlassToast.show(context, message: toast, icon: Icons.flag_rounded);
    }
    final userPoint = _controller.userPoint;
    if (_controller.followUser && _lastFollowedPoint != userPoint) {
      _lastFollowedPoint = userPoint;
      unawaited(
        _mapController?.animateCamera(
          CameraUpdate.position(
            center: userPoint,
            zoom: math.max(_zoomNotifier.value, 15.6),
            pitch: _preferred3dPitch,
          ),
          animation: const CameraAnimation.ease(
            duration: Duration(milliseconds: 340),
            curve: Curves.easeOutCubic,
          ),
        ),
      );
    }
  }

  void _consumePendingMapTarget() {
    final target = AppProgressController.instance.pendingMapTarget.value;
    if (target == null || !mounted) return;
    AppProgressController.instance.pendingMapTarget.value = null;

    if (target.spotId == 'evraz') {
      _controller.selectEvrazFromTrigger(autoStart: target.autoStartRoute);
      _animateToSpot(findMapSpotById('evraz'));
      return;
    }

    final spot = findMapSpotById(target.spotId);
    if (_controller.selectedCategory != spot.category) {
      _controller.setCategory(spot.category);
    }
    _controller.selectSpot(spot, autoStartRoute: target.autoStartRoute);
    _scheduleFilterSync();
    _animateToSpot(spot);
  }

  void _onEvrazLaunchTriggered() {
    if (!mounted) return;
    _stopInertia();
    _controller.selectEvrazFromTrigger();
    _scheduleFilterSync();
    _animateToSpot(findMapSpotById('evraz'));
  }

  void _animateToSpot(MapSpot spot) {
    _stopInertia();
    final targetZoom = math
        .max(_zoomNotifier.value, 15.8)
        .clamp(MapConfig.DETAIL_PIN_ZOOM, MapConfig.MAX_ZOOM);
    _zoomNotifier.value = targetZoom;
    _detailMarkersNotifier.value = true;
    unawaited(
      _mapController?.animateCamera(
        CameraUpdate.position(
          center: spot.point,
          zoom: targetZoom,
          pitch: math.max(54.0, _preferred3dPitch),
        ),
        animation: const CameraAnimation.ease(
          duration: Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  void _armStyleReadyFallback() {
    _styleReadyFallbackTimer?.cancel();
    _styleReadyFallbackTimer = Timer(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      if (!_styleReadyNotifier.value) {
        _styleReadyNotifier.value = true;
      }
      widget.onMapReady?.call();
    });
  }

  void _requestInitialLocationIfNeeded() {
    if (_didRequestInitialLocation || _isFlutterTest) return;
    _didRequestInitialLocation = true;
    unawaited(_controller.locateUser(requestPermission: false));
  }

  Future<void> _locateMePressed() async {
    _stopInertia();
    unawaited(HapticFeedback.selectionClick());
    final message = await _controller.locateUser(requestPermission: true);
    if (!mounted) return;
    _zoomNotifier.value = MapConfig.INITIAL_ZOOM;
    _detailMarkersNotifier.value = true;
    unawaited(
      _mapController?.animateCamera(
        CameraUpdate.position(
          center: _controller.userPoint,
          zoom: MapConfig.INITIAL_ZOOM,
          pitch: _preferred3dPitch,
          bearing: MapConfig.INITIAL_BEARING,
        ),
        animation: const CameraAnimation.ease(
          duration: Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
    if (message != null) {
      GlassToast.show(
        context,
        message: message,
        icon: Icons.my_location_rounded,
      );
    }
  }

  void _scheduleFilterSync() {
    _filterDebounce?.cancel();
    _filterDebounce = Timer(const Duration(milliseconds: 60), () {
      if (mounted) {
        unawaited(_syncSpotsClusterSource());
      }
    });
  }

  Future<void> _syncSpotsClusterSource() async {
    final style = _styleController;
    if (style == null) return;
    try {
      await style.sources.updateGeoJsonData(
        'nk-spots-src',
        GeoJsonData.json(buildSpotsClusterGeoJson(_controller.visibleSpots)),
      );
    } catch (_) {}
  }

  Future<void> _configure3dStyle(
    StyleController style, {
    required bool dark,
  }) async {
    _styleController = style;
    try {
      style.light
        ..anchor = const Expression.literal(LightAnchor.map)
        ..position = const Expression.literal(<num>[1.25, 205, 34])
        ..color = Expression.literal(
          dark ? const Color(0xFFE4EAFF) : const Color(0xFFFFF8FB),
        )
        ..intensity = Expression.literal(dark ? 0.58 : 0.44);

      final existing3d = style.layers['building-3d'];
      if (existing3d is FillExtrusionStyleLayer) {
        existing3d
          ..minZoom = 13.5
          ..verticalGradient = const Expression.literal(true)
          ..opacity = const Expression.literal(0.90)
          ..color = Expression.literal(
            dark ? const Color(0xFF5D6B8E) : const Color(0xFFEDE7ED),
          );
      } else if (existing3d == null && style.sources['openmaptiles'] != null) {
        String? firstSymbolId;
        for (final layer in style.layers) {
          if (layer.type == 'symbol') {
            firstSymbolId = layer.id;
            break;
          }
        }
        await style.layers.add(
          FillExtrusionStyleLayer(
            id: 'building-3d',
            sourceId: 'openmaptiles',
            sourceLayerId: 'building',
            minZoom: 13.5,
            filter: Expression.has('hide_3d').not(),
            color: Expression.literal(
              dark ? const Color(0xFF5D6B8E) : const Color(0xFFEDE7ED),
            ),
            opacity: const Expression.literal(0.90),
            verticalGradient: const Expression.literal(true),
            height: Expression.get('render_height').asNumber(),
            base: Expression.get('render_min_height').asNumber(),
          ),
          belowLayerId: firstSymbolId,
        );
      }

      await style.sources.add(
        GeoJsonSource.data(
          id: 'nk-spots-src',
          data: GeoJsonData.json(
            buildSpotsClusterGeoJson(_controller.visibleSpots),
          ),
          cluster: GeoJsonCluster(
            radius: MapConfig.CLUSTER_RADIUS.round(),
            maxZoom: MapConfig.DETAIL_PIN_ZOOM,
            minPoints: 2,
          ),
        ),
      );
      await style.layers.add(
        CircleStyleLayer(
          id: 'nk-cluster-circle',
          sourceId: 'nk-spots-src',
          minZoom: MapConfig.MIN_ZOOM,
          maxZoom: MapConfig.DETAIL_PIN_ZOOM,
          filter: Expression.has('point_count'),
          radius: const Expression.literal(19),
          color: const Expression.literal(AppVisuals.accent),
          strokeColor: const Expression.literal(Colors.white),
          strokeWidth: const Expression.literal(2.4),
          opacity: const Expression.literal(0.95),
        ),
      );
      await style.layers.add(
        SymbolStyleLayer(
          id: 'nk-cluster-count',
          sourceId: 'nk-spots-src',
          minZoom: MapConfig.MIN_ZOOM,
          maxZoom: MapConfig.DETAIL_PIN_ZOOM,
          filter: Expression.has('point_count'),
          textField: Expression.get('point_count_abbreviated').convertToString(),
          textFont: const Expression.literal(['Noto Sans Regular']),
          textSize: const Expression.literal(13),
          textColor: const Expression.literal(Colors.white),
          textAllowOverlap: const Expression.literal(true),
          textIgnorePlacement: const Expression.literal(true),
        ),
      );
      await style.layers.add(
        CircleStyleLayer(
          id: 'nk-mid-unclustered',
          sourceId: 'nk-spots-src',
          minZoom: MapConfig.MIN_ZOOM,
          maxZoom: MapConfig.DETAIL_PIN_ZOOM,
          filter: Expression.has('point_count').not(),
          radius: const Expression.literal(9),
          color: const Expression.literal(AppVisuals.accent),
          strokeColor: const Expression.literal(Colors.white),
          strokeWidth: const Expression.literal(2.2),
        ),
      );
    } catch (_) {
    } finally {
      _styleReadyFallbackTimer?.cancel();
      await Future<void>.delayed(const Duration(milliseconds: 160));
      if (mounted) {
        if (!_styleReadyNotifier.value) {
          _styleReadyNotifier.value = true;
        }
        widget.onMapReady?.call();
      }
    }
  }

  void _stopInertia() {
    _inertiaTicker.stop();
    _zoomVelocity = 0.0;
  }

  double _targetPitchForZoom(double zoom) {
    final t = ((zoom - MapConfig.PITCH_FADE_END_ZOOM) /
            (MapConfig.PITCH_FADE_START_ZOOM - MapConfig.PITCH_FADE_END_ZOOM))
        .clamp(0.0, 1.0);
    return _preferred3dPitch * Curves.easeInOutCubic.transform(t);
  }

  double _altitudeScale(double zoom) {
    final h = ((MapConfig.MAX_ZOOM - zoom) /
            (MapConfig.MAX_ZOOM - MapConfig.MIN_ZOOM))
        .clamp(0.0, 1.0);
    return 0.65 + 0.90 * h;
  }

  double _softClampZoom(double raw) {
    const margin = 0.35;
    if (raw < MapConfig.MIN_ZOOM) {
      final over = MapConfig.MIN_ZOOM - raw;
      return MapConfig.MIN_ZOOM - (over * margin) / (over + margin);
    }
    if (raw > MapConfig.MAX_ZOOM) {
      final over = raw - MapConfig.MAX_ZOOM;
      return MapConfig.MAX_ZOOM + (over * margin) / (over + margin);
    }
    return raw;
  }

  void _applyZoomUpdate(
    double targetZoom, {
    Offset? anchor,
    bool triggerHaptic = false,
  }) {
    final clamped = targetZoom.clamp(MapConfig.MIN_ZOOM, MapConfig.MAX_ZOOM);
    final pitch = _targetPitchForZoom(clamped);
    unawaited(
      _mapController?.moveCamera(
        CameraUpdate.position(zoom: clamped, pitch: pitch, anchor: anchor),
      ),
    );
    _zoomNotifier.value = clamped;
    final showDetail = clamped >= MapConfig.DETAIL_PIN_ZOOM;
    if (_detailMarkersNotifier.value != showDetail) {
      _detailMarkersNotifier.value = showDetail;
    }
    if (triggerHaptic) {
      final detent = (clamped / 0.14).floor();
      final prev = _lastHapticDetent;
      _lastHapticDetent = detent;
      if (prev != null &&
          prev != detent &&
          clamped > MapConfig.MIN_ZOOM &&
          clamped < MapConfig.MAX_ZOOM) {
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - _lastHapticMs >= 20) {
          _lastHapticMs = now;
          unawaited(HapticFeedback.selectionClick());
        }
      }
    }
  }

  Offset? _viewportCenter() {
    final box =
        _mapViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.size.center(Offset.zero);
  }

  void _onEdgeSwipeStart(EdgeZoomSide side, double normalizedY) {
    _stopInertia();
    _activeZoomSideNotifier.value = side;
    _edgePointerYNotifier.value = normalizedY.clamp(0.0, 1.0);
    final liveZoom = _mapController?.getCamera().zoom ?? _zoomNotifier.value;
    _unclampedZoom = liveZoom.clamp(MapConfig.MIN_ZOOM, MapConfig.MAX_ZOOM);
    _lastHapticDetent = (_unclampedZoom / 0.14).floor();
    _zoomAnchor = _viewportCenter();
  }

  void _onEdgeSwipeDelta(double dyPixels, double normalizedY) {
    _edgePointerYNotifier.value = normalizedY.clamp(0.0, 1.0);
    final scale = _altitudeScale(_zoomNotifier.value);
    final deltaZoom = -dyPixels * MapConfig.SIDE_ZOOM_SENSITIVITY * scale;
    _unclampedZoom = (_unclampedZoom + deltaZoom).clamp(
      MapConfig.MIN_ZOOM - 0.5,
      MapConfig.MAX_ZOOM + 0.5,
    );
    _applyZoomUpdate(
      _softClampZoom(_unclampedZoom),
      anchor: _zoomAnchor,
      triggerHaptic: true,
    );
  }

  void _onEdgeSwipeEnd(double velocityPxPerSec) {
    _activeZoomSideNotifier.value = null;
    final scale = _altitudeScale(_zoomNotifier.value);
    _zoomVelocity = (-velocityPxPerSec * MapConfig.SIDE_ZOOM_SENSITIVITY * scale)
        .clamp(-9.5, 9.5);
    _unclampedZoom = _zoomNotifier.value;
    if (_zoomVelocity.abs() > 0.22 ||
        _zoomNotifier.value < MapConfig.MIN_ZOOM ||
        _zoomNotifier.value > MapConfig.MAX_ZOOM) {
      _lastTickerElapsed = Duration.zero;
      if (!_inertiaTicker.isActive) {
        _inertiaTicker.start();
      }
    }
  }

  void _onWheelSignal(PointerSignalEvent event) {
    if (event is! PointerScrollEvent) return;
    _stopInertia();
    final scale = _altitudeScale(_zoomNotifier.value);
    final delta = -event.scrollDelta.dy * 0.0028 * scale;
    final next = (_zoomNotifier.value + delta).clamp(
      MapConfig.MIN_ZOOM,
      MapConfig.MAX_ZOOM,
    );
    _unclampedZoom = next;
    _applyZoomUpdate(next, anchor: event.localPosition);
  }

  void _onInertiaTick(Duration elapsed) {
    if (!mounted) {
      _inertiaTicker.stop();
      return;
    }
    final dt = _lastTickerElapsed == Duration.zero
        ? 0.016
        : ((elapsed - _lastTickerElapsed).inMicroseconds / 1e6).clamp(
            0.001,
            0.05,
          );
    _lastTickerElapsed = elapsed;

    _zoomVelocity *= math.exp(-MapConfig.ZOOM_DAMPING * dt);
    var nextZoom = _zoomNotifier.value + _zoomVelocity * dt;

    if (nextZoom <= MapConfig.MIN_ZOOM) {
      nextZoom = MapConfig.MIN_ZOOM;
      _zoomVelocity = 0;
    } else if (nextZoom >= MapConfig.MAX_ZOOM) {
      nextZoom = MapConfig.MAX_ZOOM;
      _zoomVelocity = 0;
    }

    _unclampedZoom = nextZoom;
    _applyZoomUpdate(
      nextZoom,
      anchor: _zoomAnchor,
      triggerHaptic: _zoomVelocity.abs() > 0.15,
    );

    if (_zoomVelocity.abs() < 0.04) {
      _zoomVelocity = 0;
      _inertiaTicker.stop();
    }
  }

  void _handleCameraMove(MapEventCameraMove event) {
    final cam = event.camera;
    if (_inertiaTicker.isActive) return;
    final nextZoom = cam.zoom.clamp(MapConfig.MIN_ZOOM, MapConfig.MAX_ZOOM);
    _zoomNotifier.value = nextZoom;
    final showDetail = nextZoom >= MapConfig.DETAIL_PIN_ZOOM;
    if (_detailMarkersNotifier.value != showDetail) {
      _detailMarkersNotifier.value = showDetail;
    }
    if (event.reason == CameraChangeReason.gesture && cam.pitch >= 22.0) {
      _preferred3dPitch = cam.pitch.clamp(35.0, MapConfig.MAX_PITCH);
    }
  }

  Future<void> _handleMapClick(MapEventClick event) async {
    final controller = _mapController;
    if (controller != null && _zoomNotifier.value < MapConfig.DETAIL_PIN_ZOOM) {
      final hits = await controller.queryRenderedFeatures(
        QueryGeometry.point(event.screenPoint),
        layerIds: const ['nk-cluster-circle', 'nk-mid-unclustered'],
      );
      if (hits.isNotEmpty) {
        final targetZoom = MapConfig.DETAIL_PIN_ZOOM + 1.2;
        unawaited(
          controller.animateCamera(
            CameraUpdate.position(
              center: event.point,
              zoom: targetZoom,
              pitch: _targetPitchForZoom(targetZoom),
            ),
            animation: const CameraAnimation.ease(
              duration: Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
            ),
          ),
        );
        return;
      }
    }
    if ((_controller.selectedSpot != null ||
            _controller.selectedEvrazWaypoint != null) &&
        !_controller.routeActive) {
      _controller.clearSelection();
    }
  }

  @override
  void dispose() {
    widget.evrazLaunchTrigger?.removeListener(_onEvrazLaunchTriggered);
    AppProgressController.instance.pendingMapTarget.removeListener(
      _consumePendingMapTarget,
    );
    _controller.removeListener(_onControllerChanged);
    if (_ownsController) {
      _controller.dispose();
    }
    _filterDebounce?.cancel();
    _styleReadyFallbackTimer?.cancel();
    _inertiaTicker.dispose();
    _zoomNotifier.dispose();
    _detailMarkersNotifier.dispose();
    _activeZoomSideNotifier.dispose();
    _edgePointerYNotifier.dispose();
    _styleReadyNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final isLandscape = CustomBottomNavBar.isLandscapeDock(context);
    final leftRail = BottomNavClearance.leftOf(context);
    final rightRail = BottomNavClearance.rightOf(context);
    final toolbarSidePad = r.screenWidth <= 500 ? r.x(24) : 24.0;
    final navClearance = BottomNavClearance.of(context) + r.y(14);
    final toolbarTop = isLandscape ? 14.0 : r.y(24);

    return Scaffold(
      backgroundColor: visuals.page,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CustomAppBar(title: 'КАРТА'),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: Listener(
                key: _mapViewportKey,
                onPointerSignal: _onWheelSignal,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: !_hasActivated
                          ? ColoredBox(color: visuals.page)
                          : MapLibreCanvas(
                              active: widget.active,
                              enableNativeMap: widget.enableNativeMap,
                              isTestEnv: _isFlutterTest,
                              initialCenter: _initialCenter,
                              controller: _controller,
                              detailMarkersNotifier: _detailMarkersNotifier,
                              styleReadyNotifier: _styleReadyNotifier,
                              mapControllerGetter: () => _mapController,
                              onMapCreated: (c) => _mapController = c,
                              onStyleLoaded: (s) => unawaited(
                                _configure3dStyle(s, dark: visuals.dark),
                              ),
                              onCameraMove: _handleCameraMove,
                              onUserPan: _controller.onUserPannedMap,
                              onClick: (e) => unawaited(_handleMapClick(e)),
                              onLongClick: (point) {
                                _controller.placeSimulatedUserAt(point);
                                GlassToast.show(
                                  context,
                                  message:
                                      'Позиция установлена; маршрут перестроен',
                                  icon: Icons.my_location_rounded,
                                );
                              },
                            ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: r.y(96),
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                visuals.page.withValues(
                                  alpha: visuals.dark ? 0.54 : 0.62,
                                ),
                                visuals.page.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    ListenableBuilder(
                      listenable: _controller,
                      builder: (context, _) {
                        final stripTop = toolbarTop +
                            r.y(_controller.searchOpen || _controller.nearbyOnly
                                ? 104
                                : 54);
                        return Stack(
                          fit: StackFit.expand,
                          children: [
                            Positioned(
                              top: toolbarTop,
                              left: toolbarSidePad,
                              right: toolbarSidePad,
                              child: SideRailInset(
                                child: MapSearchToolbar(
                                  r: r,
                                  isLandscape: isLandscape,
                                  selectedCategory:
                                      _controller.selectedCategory,
                                  searchOpen: _controller.searchOpen,
                                  nearbyOnly: _controller.nearbyOnly,
                                  query: _controller.query,
                                  visibleCount: _controller.visibleSpots.length,
                                  onToggleSearch: () {
                                    _controller.toggleSearch();
                                    _scheduleFilterSync();
                                  },
                                  onToggleFilter: () {
                                    _controller.toggleNearbyFilter();
                                    _scheduleFilterSync();
                                  },
                                  onCategorySelected: (cat) {
                                    _controller.setCategory(cat);
                                    _scheduleFilterSync();
                                  },
                                  onQueryChanged: (v) {
                                    _controller.setQuery(v);
                                    _scheduleFilterSync();
                                  },
                                  onClearQuery: () {
                                    _controller.setQuery('');
                                    _scheduleFilterSync();
                                  },
                                ),
                              ),
                            ),
                            if (_controller.routeActive)
                              Positioned(
                                top: stripTop,
                                left: toolbarSidePad,
                                right: toolbarSidePad,
                                child: SideRailInset(
                                  child: RouteNavigationBanner(
                                    r: r,
                                    route: _controller.activeRoute,
                                    progress: _controller.routeProgress,
                                    isEvraz: _controller.isEvrazSelected,
                                    isSimulatingWalk:
                                        _controller.isSimulatingWalk,
                                    onToggleWalkSimulation:
                                        _controller.toggleWalkSimulation,
                                    onLocateUser: () =>
                                        unawaited(_locateMePressed()),
                                  ),
                                ),
                              ),
                            Positioned(
                              left: leftRail,
                              top: stripTop,
                              bottom: navClearance + r.y(54),
                              width: MapConfig.SIDE_SWIPE_STRIP_WIDTH,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  HiddenSideZoomStrip(
                                    key: const Key('blink_edge_zoom_left'),
                                    onStart: (ny) => _onEdgeSwipeStart(
                                      EdgeZoomSide.left,
                                      ny,
                                    ),
                                    onDelta: _onEdgeSwipeDelta,
                                    onEnd: _onEdgeSwipeEnd,
                                  ),
                                  EdgeZoomReelBars(
                                    side: EdgeZoomSide.left,
                                    activeSideNotifier: _activeZoomSideNotifier,
                                    zoomNotifier: _zoomNotifier,
                                    pointerYNotifier: _edgePointerYNotifier,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              right: rightRail,
                              top: stripTop,
                              bottom: navClearance + r.y(54),
                              width: MapConfig.SIDE_SWIPE_STRIP_WIDTH,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  HiddenSideZoomStrip(
                                    key: const Key('blink_edge_zoom'),
                                    onStart: (ny) => _onEdgeSwipeStart(
                                      EdgeZoomSide.right,
                                      ny,
                                    ),
                                    onDelta: _onEdgeSwipeDelta,
                                    onEnd: _onEdgeSwipeEnd,
                                  ),
                                  EdgeZoomReelBars(
                                    side: EdgeZoomSide.right,
                                    activeSideNotifier: _activeZoomSideNotifier,
                                    zoomNotifier: _zoomNotifier,
                                    pointerYNotifier: _edgePointerYNotifier,
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: r.x(16),
                              right: r.x(16),
                              bottom: navClearance + r.y(4),
                              child: SideRailInset(
                                child: FluidPresence(
                                  visible: _controller.selectedSpot == null,
                                  slideOffset: const Offset(0, 18),
                                  scaleBegin: 0.96,
                                  child: MapBottomHud(
                                    r: r,
                                    locating: _controller.location.locating,
                                    following: _controller.followUser,
                                    sourceState:
                                        _controller.location.sourceState,
                                    onLocateMe: () =>
                                        unawaited(_locateMePressed()),
                                    onResetSimulation: () => unawaited(
                                      _controller.locationService
                                          .clearSimulation(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: stripTop + r.y(6),
                              right: r.x(13),
                              child: SideRailInset(
                                child: FluidPresence(
                                  visible: _controller.selectedEvrazWaypoint != null,
                                  slideOffset: const Offset(16, -8),
                                  scaleBegin: 0.94,
                                  child: _controller.selectedEvrazWaypoint == null
                                      ? const SizedBox.shrink()
                                      : EvrazSpotDetailCard(
                                          waypoint:
                                              _controller.selectedEvrazWaypoint!,
                                          routeActive: _controller.routeActive,
                                          onClose: _controller.closeEvrazWaypoint,
                                          onCheckPoint:
                                              _controller.advanceSpotCheckpoint,
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: r.x(31),
                              right: r.x(24),
                              bottom: isLandscape
                                  ? navClearance
                                  : math.max(
                                      0.0,
                                      BottomNavClearance.of(context) -
                                          r.y(6),
                                    ),
                              child: SideRailInset(
                                child: FluidPresence(
                                  visible: _controller.isEvrazSelected &&
                                      _controller.routeActive &&
                                      _controller.evrazMinimized,
                                  slideOffset: const Offset(0, 20),
                                  scaleBegin: 0.92,
                                  child: EvrazSleepingPhoenixDock(
                                    key: const ValueKey('evraz_dock'),
                                    onExpand: _controller.expandEvraz,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              left: r.x(16),
                              right: r.x(16),
                              bottom: navClearance,
                              child: SideRailInset(
                                child: Center(
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxWidth: isLandscape
                                          ? 460.0
                                          : double.infinity,
                                    ),
                                    child: AnimatedSwitcher(
                                      duration: AppMotion.sheetIn,
                                      reverseDuration: AppMotion.sheetOut,
                                      switchInCurve: AppMotion.enter,
                                      switchOutCurve: AppMotion.exit,
                                      transitionBuilder: (node, animation) {
                                        final slide = Tween<Offset>(
                                          begin: const Offset(0, 0.22),
                                          end: Offset.zero,
                                        ).animate(animation);
                                        final scale = Tween<double>(
                                          begin: 0.96,
                                          end: 1.0,
                                        ).animate(animation);
                                        return SlideTransition(
                                          position: slide,
                                          child: ScaleTransition(
                                            scale: scale,
                                            alignment: Alignment.bottomCenter,
                                            child: FadeTransition(
                                              opacity: animation,
                                              child: node,
                                            ),
                                          ),
                                        );
                                      },
                                      child: (_controller.selectedSpot ==
                                                  null ||
                                              (_controller.isEvrazSelected &&
                                                  _controller.routeActive &&
                                                  _controller.evrazMinimized))
                                          ? const SizedBox.shrink()
                                          : _controller.isEvrazSelected
                                          ? EvrazRouteSheet(
                                              key: const ValueKey('evraz_sheet'),
                                              routeActive:
                                                  _controller.routeActive,
                                              routePaused:
                                                  _controller.evrazPaused,
                                              completedPoints:
                                                  _controller.completedPoints,
                                              favorite:
                                                  _controller.evrazFavorite,
                                              onToggleFavorite:
                                                  _controller.toggleEvrazFavorite,
                                              onShare: () => GlassToast.show(
                                                context,
                                                message:
                                                    'Ссылка на маршрут ЕВРАЗ скопирована',
                                                icon: Icons.share_rounded,
                                              ),
                                              onClose:
                                                  _controller.clearSelection,
                                              onMinimize:
                                                  _controller.minimizeEvraz,
                                              onStartOrResume: _controller
                                                  .startOrResumeRoute,
                                              onStop:
                                                  _controller.stopOrPauseRoute,
                                              onCheckPoint: _controller
                                                  .advanceSpotCheckpoint,
                                            )
                                          : SpotPreviewCard(
                                              key: ValueKey(
                                                _controller.selectedSpot!.id,
                                              ),
                                              spot: _controller.selectedSpot!,
                                              distanceLabel: _controller
                                                  .distanceLabelForSpot(
                                                    _controller.selectedSpot!,
                                                  ),
                                              etaLabel: _controller
                                                  .etaLabelForSpot(
                                                    _controller.selectedSpot!,
                                                  ),
                                              routeActive:
                                                  _controller.routeActive,
                                              routeLoading:
                                                  _controller.routeLoading,
                                              completedPoints:
                                                  _controller.completedPoints,
                                              activeRoute:
                                                  _controller.activeRoute,
                                              onClose:
                                                  _controller.clearSelection,
                                              onStart: _controller
                                                  .startOrResumeRoute,
                                              onStop:
                                                  _controller.stopOrPauseRoute,
                                              onCheckPoint: _controller
                                                  .advanceSpotCheckpoint,
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
