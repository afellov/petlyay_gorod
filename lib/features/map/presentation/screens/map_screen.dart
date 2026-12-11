import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/map/data/map_config.dart';
import 'package:walk_city/features/map/data/map_spots.dart';

const _lightStyleUrl = 'https://tiles.openfreemap.org/styles/liberty';
const _darkStyleUrl = 'https://tiles.openfreemap.org/styles/fiord';

const _userOrigin = Geographic(lon: 87.1216, lat: 53.7596);
const _initialCenter = Geographic(lon: 87.1250, lat: 53.7580);

bool get _isFlutterTest =>
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

class MapScreen extends StatefulWidget {
  const MapScreen({
    super.key,
    this.active = true,
    this.enableNativeMap = true,
    this.onMapReady,
  });

  /// Whether this tab is currently visible to the user.
  final bool active;

  /// Allows widget tests to run without launching native OpenGL rendering.
  final bool enableNativeMap;

  /// Invoked once the native map style and first tile frame are ready.
  final VoidCallback? onMapReady;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

enum _EdgeZoomSide { left, right }

class _MapScreenState extends State<MapScreen> with TickerProviderStateMixin {
  MapController? _mapController;
  StyleController? _styleController;
  late bool _hasActivated;

  // Lightweight state notifiers prevent full MapScreen rebuilds during 60/120fps gestures.
  final ValueNotifier<double> _zoomNotifier = ValueNotifier(
    MapConfig.INITIAL_ZOOM,
  );
  final ValueNotifier<bool> _detailMarkersNotifier = ValueNotifier(
    MapConfig.INITIAL_ZOOM >= MapConfig.DETAIL_PIN_ZOOM,
  );
  Geographic? _userLocation;
  bool _locating = false;
  bool _didRequestInitialLocation = false;
  final ValueNotifier<_EdgeZoomSide?> _activeZoomSideNotifier = ValueNotifier(
    null,
  );
  final ValueNotifier<double> _edgePointerYNotifier = ValueNotifier(0.5);
  final ValueNotifier<bool> _styleReadyNotifier = ValueNotifier(false);

  int? _lastHapticDetent;
  int _lastHapticMs = 0;

  Timer? _styleReadyFallbackTimer;

  late final Ticker _inertiaTicker;
  Duration _lastTickerElapsed = Duration.zero;
  double _zoomVelocity = 0.0;
  double _unclampedZoom = MapConfig.INITIAL_ZOOM;
  Offset? _zoomAnchor;

  double _preferred3dPitch = MapConfig.INITIAL_PITCH;
  Timer? _filterDebounce;

  String _selectedCategory = 'ЗАДАНИЯ';
  bool _searchOpen = false;
  bool _nearbyOnly = false;
  String _query = '';
  MapSpot? _selectedSpot;
  bool _routeActive = false;
  int _completedPoints = 3;

  final GlobalKey _mapViewportKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _hasActivated = widget.active;
    _inertiaTicker = createTicker(_onInertiaTick);
    if (_hasActivated) {
      _armStyleReadyFallback();
      _requestInitialLocationIfNeeded();
    }
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !_hasActivated) {
      _hasActivated = true;
      _armStyleReadyFallback();
      _requestInitialLocationIfNeeded();
    }
    if (!widget.active) {
      _stopInertia();
    }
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

  @override
  void dispose() {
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

  void _stopInertia() {
    _inertiaTicker.stop();
    _zoomVelocity = 0.0;
  }

  List<MapSpot> get _visibleSpots => mapSpots.where((s) {
    if (s.category != _selectedCategory) return false;
    if (_nearbyOnly && s.distanceMeters > 1000) return false;
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      if (!s.title.toLowerCase().contains(q) &&
          !s.subtitle.toLowerCase().contains(q)) {
        return false;
      }
    }
    return true;
  }).toList();

  double _targetPitchForZoom(double zoom) {
    final t = ((zoom - MapConfig.PITCH_FADE_END_ZOOM) /
            (MapConfig.PITCH_FADE_START_ZOOM - MapConfig.PITCH_FADE_END_ZOOM))
        .clamp(0.0, 1.0);
    return _preferred3dPitch * Curves.easeInOutCubic.transform(t);
  }

  void _requestInitialLocationIfNeeded() {
    if (_didRequestInitialLocation || _isFlutterTest) return;
    _didRequestInitialLocation = true;
    unawaited(_locateUser(moveCamera: false, showErrors: false));
  }

  Future<void> _locateUser({
    bool moveCamera = true,
    bool showErrors = true,
  }) async {
    if (_locating) return;
    if (mounted && moveCamera) {
      setState(() => _locating = true);
    }
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (showErrors && mounted) {
          GlassToast.show(
            context,
            message: 'Включите геолокацию на устройстве',
            icon: Icons.location_off_rounded,
          );
        }
        if (moveCamera) _recenterToNovokuznetsk();
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (showErrors && mounted) {
          GlassToast.show(
            context,
            message: 'Нет доступа к местоположению',
            icon: Icons.location_disabled_rounded,
          );
        }
        if (moveCamera) _recenterToNovokuznetsk();
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      if (!mounted) return;
      final point = Geographic(lon: pos.longitude, lat: pos.latitude);
      setState(() => _userLocation = point);

      if (moveCamera) {
        _stopInertia();
        unawaited(HapticFeedback.selectionClick());
        _zoomNotifier.value = MapConfig.INITIAL_ZOOM;
        _detailMarkersNotifier.value = true;
        unawaited(
          _mapController?.animateCamera(
            CameraUpdate.position(
              center: point,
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
      }
    } catch (_) {
      if (showErrors && mounted) {
        GlassToast.show(
          context,
          message: 'Не удалось определить местоположение',
          icon: Icons.location_searching_rounded,
        );
      }
      if (moveCamera) _recenterToNovokuznetsk();
    } finally {
      if (mounted && _locating) {
        setState(() => _locating = false);
      }
    }
  }

  /// Logarithmic / altitude-proportional zoom speed matching Blink's video feel.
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
    final controller = _mapController;
    if (controller != null) {
      unawaited(
        controller.moveCamera(
          CameraUpdate.position(zoom: clamped, pitch: pitch, anchor: anchor),
        ),
      );
    }
    _zoomNotifier.value = clamped;
    final showDetail = clamped >= MapConfig.DETAIL_PIN_ZOOM;
    if (_detailMarkersNotifier.value != showDetail) {
      _detailMarkersNotifier.value = showDetail;
    }
    if (triggerHaptic) {
      final detent = (clamped / 0.14).floor();
      final prev = _lastHapticDetent;
      _lastHapticDetent = detent;
      if (prev != null && prev != detent && clamped > MapConfig.MIN_ZOOM && clamped < MapConfig.MAX_ZOOM) {
        final now = DateTime.now().millisecondsSinceEpoch;
        if (now - _lastHapticMs >= 20) {
          _lastHapticMs = now;
          unawaited(HapticFeedback.selectionClick());
        }
      }
    }
  }

  void _onEdgeSwipeStart(_EdgeZoomSide side, double normalizedY) {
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

  Offset? _viewportCenter() {
    final box =
        _mapViewportKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return null;
    return box.size.center(Offset.zero);
  }

  void _recenterToNovokuznetsk() {
    _stopInertia();
    unawaited(HapticFeedback.selectionClick());
    _zoomNotifier.value = MapConfig.INITIAL_ZOOM;
    _detailMarkersNotifier.value = true;
    unawaited(
      _mapController?.animateCamera(
        const CameraUpdate.position(
          center: _initialCenter,
          zoom: MapConfig.INITIAL_ZOOM,
          pitch: MapConfig.INITIAL_PITCH,
          bearing: MapConfig.INITIAL_BEARING,
        ),
        animation: const CameraAnimation.ease(
          duration: Duration(milliseconds: 380),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  void _focusSpot(MapSpot spot) {
    _stopInertia();
    final targetZoom = math
        .max(_zoomNotifier.value, 15.8)
        .clamp(MapConfig.DETAIL_PIN_ZOOM, MapConfig.MAX_ZOOM);
    final targetPitch = math.max(54.0, _preferred3dPitch);
    setState(() {
      _selectedSpot = spot;
      _routeActive = false;
      _completedPoints = 3;
    });
    _zoomNotifier.value = targetZoom;
    _detailMarkersNotifier.value = true;
    unawaited(
      _mapController?.animateCamera(
        CameraUpdate.position(
          center: spot.point,
          zoom: targetZoom,
          pitch: targetPitch,
        ),
        animation: const CameraAnimation.ease(
          duration: Duration(milliseconds: 360),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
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
        GeoJsonData.json(buildSpotsClusterGeoJson(_visibleSpots)),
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

      // Spatial GPU cluster layer at medium overview zoom (MIN_ZOOM .. DETAIL_PIN_ZOOM).
      await style.sources.add(
        GeoJsonSource.data(
          id: 'nk-spots-src',
          data: GeoJsonData.json(buildSpotsClusterGeoJson(_visibleSpots)),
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
      // Keep default style intact if remote style schema differs.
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

  void _handleCameraMove(MapEventCameraMove event) {
    final cam = event.camera;
    if (!_inertiaTicker.isActive) {
      final nextZoom = cam.zoom.clamp(MapConfig.MIN_ZOOM, MapConfig.MAX_ZOOM);
      _zoomNotifier.value = nextZoom;
      final showDetail = nextZoom >= MapConfig.DETAIL_PIN_ZOOM;
      if (_detailMarkersNotifier.value != showDetail) {
        _detailMarkersNotifier.value = showDetail;
      }
      if (event.reason == CameraChangeReason.gesture) {
        if (cam.pitch >= 22.0) {
          _preferred3dPitch = cam.pitch.clamp(35.0, MapConfig.MAX_PITCH);
        }
      }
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
    if (_selectedSpot != null && !_routeActive && mounted) {
      setState(() => _selectedSpot = null);
    }
  }

  List<Feature<LineString>> _activeRouteFeatures() {
    final spot = _selectedSpot;
    if (!_routeActive || spot == null) return const [];
    final midLon = (_userOrigin.lon + spot.point.lon) / 2 + 0.0018;
    final midLat = (_userOrigin.lat + spot.point.lat) / 2 - 0.0012;
    return [
      Feature(
        geometry: LineString.from([
          _userOrigin,
          Geographic(lon: midLon, lat: midLat),
          spot.point,
        ]),
      ),
    ];
  }

  bool _isSpotInsideViewport(MapController? controller, MapSpot spot) {
    if (controller == null) return true;
    try {
      final b = controller.getVisibleBounds();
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
    final spots = _visibleSpots;
    final r = AppResponsive(context);
    final toolbarSidePad = r.screenWidth <= 500 ? r.x(24) : 24.0;
    final navClearance = BottomNavClearance.of(context) + r.y(14);
    final toolbarTop = r.y(24);
    final rightStripTop = toolbarTop + r.y(_searchOpen ? 104 : 54);
    final routeFeatures = _activeRouteFeatures();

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
                          : (!widget.enableNativeMap || _isFlutterTest)
                          ? _TestMapSurface(
                              visuals: visuals,
                              spots: spots,
                              selectedSpotId: _selectedSpot?.id,
                              onSelectSpot: _focusSpot,
                            )
                          : Stack(
                              fit: StackFit.expand,
                              children: [
                                ValueListenableBuilder<bool>(
                                  valueListenable: _detailMarkersNotifier,
                                  builder: (context, showDetails, _) => MapLibreMap(
                                paused: !widget.active,
                                options: MapOptions(
                                  style: MapStyle.url(
                                    visuals.dark
                                        ? _darkStyleUrl
                                        : _lightStyleUrl,
                                  ),
                                  initCamera: const CameraUpdate.position(
                                    center: _initialCenter,
                                    zoom: MapConfig.INITIAL_ZOOM,
                                    pitch: MapConfig.INITIAL_PITCH,
                                    bearing: MapConfig.INITIAL_BEARING,
                                  ),
                                  minZoom: MapConfig.MIN_ZOOM,
                                  maxZoom: MapConfig.MAX_ZOOM,
                                  minPitch: 0,
                                  maxPitch: MapConfig.MAX_PITCH,
                                  maxBounds: MapConfig.NOVOKUZNETSK_BOUNDS,
                                  gestures: const MapGestures(
                                    rotateThreshold: 12,
                                  ),
                                ),
                                onMapCreated: (controller) {
                                  _mapController = controller;
                                },
                                onStyleLoaded: (style) {
                                  unawaited(
                                    _configure3dStyle(
                                      style,
                                      dark: visuals.dark,
                                    ),
                                  );
                                },
                                onCameraMove: _handleCameraMove,
                                onClick: (e) => unawaited(_handleMapClick(e)),
                                layers: [
                                  if (routeFeatures.isNotEmpty) ...[
                                    PolylineLayer(
                                      id: 'active-route-glow',
                                      polylines: routeFeatures,
                                      color: const Expression.literal(
                                        AppVisuals.accent,
                                      ),
                                      opacity: const Expression.literal(0.28),
                                      width: const Expression.literal(12),
                                      blur: const Expression.literal(4),
                                    ),
                                    PolylineLayer(
                                      id: 'active-route-line',
                                      polylines: routeFeatures,
                                      color: const Expression.literal(
                                        AppVisuals.accent,
                                      ),
                                      width: const Expression.literal(4.5),
                                    ),
                                  ],
                                ],
                                children: [
                                  if (showDetails)
                                    WidgetLayer(
                                      allowInteraction: true,
                                      markers: [
                                        if (_userLocation != null || _routeActive)
                                          Marker(
                                            point: _userLocation ?? _userOrigin,
                                            size: Size.square(r.s(22)),
                                            child: const _OriginPulseDot(),
                                          ),
                                        for (final spot in spots)
                                          if (_isSpotInsideViewport(
                                            _mapController,
                                            spot,
                                          ))
                                            Marker(
                                              point: spot.point,
                                              size: Size.square(r.s(50)),
                                              alignment: Alignment.center,
                                              child: GestureDetector(
                                                onTap: () => _focusSpot(spot),
                                                child: _MapPin(
                                                  selected:
                                                      _selectedSpot?.id ==
                                                      spot.id,
                                                  partner: spot.partner,
                                                ),
                                              ),
                                            ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                                Positioned.fill(
                                  child: ValueListenableBuilder<bool>(
                                    valueListenable: _styleReadyNotifier,
                                    builder: (context, ready, _) => IgnorePointer(
                                      ignoring: ready,
                                      child: AnimatedOpacity(
                                        opacity: ready ? 0.0 : 1.0,
                                        duration: const Duration(
                                          milliseconds: 180,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        child: ColoredBox(color: visuals.page),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                    // Top subtle horizon vignette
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
                    // Top search / filter / category bar
                    Positioned(
                      top: toolbarTop,
                      left: toolbarSidePad,
                      right: toolbarSidePad,
                      child: Column(
                        children: [
                          _MapToolbar(
                            r: r,
                            selectedCategory: _selectedCategory,
                            searchOpen: _searchOpen,
                            nearbyOnly: _nearbyOnly,
                            onToggleSearch: () => setState(() {
                              _searchOpen = !_searchOpen;
                              if (!_searchOpen) {
                                _query = '';
                                _scheduleFilterSync();
                              }
                            }),
                            onToggleFilter: () {
                              setState(() => _nearbyOnly = !_nearbyOnly);
                              _scheduleFilterSync();
                            },
                            onCategorySelected: (category) {
                              setState(() {
                                _selectedCategory = category;
                                _selectedSpot = null;
                                _routeActive = false;
                              });
                              _scheduleFilterSync();
                            },
                          ),
                          if (_searchOpen) ...[
                            SizedBox(height: r.y(8)),
                            Material(
                              color: visuals.card,
                              borderRadius: BorderRadius.circular(r.s(14)),
                              elevation: 3,
                              child: TextField(
                                onChanged: (v) {
                                  setState(() => _query = v);
                                  _scheduleFilterSync();
                                },
                                style: TextStyle(
                                  color: visuals.heading,
                                  fontSize: r.f(14),
                                ),
                                decoration: InputDecoration(
                                  hintText: 'Поиск на карте…',
                                  prefixIcon: Icon(
                                    Icons.search,
                                    size: r.s(22),
                                  ),
                                  border: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.symmetric(
                                    vertical: r.y(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Bilateral invisible vertical zoom strips (left & right) with rotary tick-bar reel feedback.
                    Positioned(
                      left: 0,
                      top: rightStripTop,
                      bottom: navClearance + r.y(54),
                      width: MapConfig.SIDE_SWIPE_STRIP_WIDTH,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _HiddenSideZoomStrip(
                            key: const Key('blink_edge_zoom_left'),
                            onStart: (ny) =>
                                _onEdgeSwipeStart(_EdgeZoomSide.left, ny),
                            onDelta: _onEdgeSwipeDelta,
                            onEnd: _onEdgeSwipeEnd,
                          ),
                          _EdgeZoomReelBars(
                            side: _EdgeZoomSide.left,
                            activeSideNotifier: _activeZoomSideNotifier,
                            zoomNotifier: _zoomNotifier,
                            pointerYNotifier: _edgePointerYNotifier,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: rightStripTop,
                      bottom: navClearance + r.y(54),
                      width: MapConfig.SIDE_SWIPE_STRIP_WIDTH,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          _HiddenSideZoomStrip(
                            key: const Key('blink_edge_zoom'),
                            onStart: (ny) =>
                                _onEdgeSwipeStart(_EdgeZoomSide.right, ny),
                            onDelta: _onEdgeSwipeDelta,
                            onEnd: _onEdgeSwipeEnd,
                          ),
                          _EdgeZoomReelBars(
                            side: _EdgeZoomSide.right,
                            activeSideNotifier: _activeZoomSideNotifier,
                            zoomNotifier: _zoomNotifier,
                            pointerYNotifier: _edgePointerYNotifier,
                          ),
                        ],
                      ),
                    ),
                    // Minimalist bottom HUD: My Location button (always 3D).
                    if (_selectedSpot == null)
                      Positioned(
                        left: r.x(16),
                        right: r.x(16),
                        bottom: navClearance + r.y(4),
                        child: _MinimalBottomHud(
                          r: r,
                          locating: _locating,
                          onLocateMe: () => unawaited(_locateUser()),
                        ),
                      ),
                    Positioned(
                      left: r.x(16),
                      right: r.x(16),
                      bottom: navClearance,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.08),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: _selectedSpot == null
                            ? const SizedBox.shrink()
                            : _SpotPreviewCard(
                                key: ValueKey(_selectedSpot!.id),
                                spot: _selectedSpot!,
                                routeActive: _routeActive,
                                completedPoints: _completedPoints,
                                onClose: () => setState(() {
                                  _selectedSpot = null;
                                  _routeActive = false;
                                }),
                                onStart: () =>
                                    setState(() => _routeActive = true),
                                onStop: () =>
                                    setState(() => _routeActive = false),
                                onCheckPoint: () => setState(() {
                                  if (_completedPoints < 5) {
                                    _completedPoints++;
                                  }
                                }),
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
    );
  }
}

/// Invisible edge vertical zoom strip (~42 dp wide).
/// Captures pointer immediately via [Listener] with zero slop and absorbs drags
/// so the underlying map never pans during an edge zoom swipe.
class _HiddenSideZoomStrip extends StatefulWidget {
  const _HiddenSideZoomStrip({
    super.key,
    required this.onStart,
    required this.onDelta,
    required this.onEnd,
  });

  final ValueChanged<double> onStart;
  final void Function(double dyPixels, double normalizedY) onDelta;
  final ValueChanged<double> onEnd;

  @override
  State<_HiddenSideZoomStrip> createState() => _HiddenSideZoomStripState();
}

class _HiddenSideZoomStripState extends State<_HiddenSideZoomStrip> {
  int? _pointerId;
  double _lastDy = 0;
  VelocityTracker? _velocityTracker;

  double _normalizedY(Offset local) {
    final h = context.size?.height ?? 1.0;
    return (local.dy / math.max(1.0, h)).clamp(0.0, 1.0);
  }

  void _onDown(PointerDownEvent event) {
    _pointerId = event.pointer;
    _lastDy = event.localPosition.dy;
    _velocityTracker = VelocityTracker.withKind(event.kind)
      ..addPosition(event.timeStamp, event.localPosition);
    widget.onStart(_normalizedY(event.localPosition));
  }

  void _onMove(PointerMoveEvent event) {
    if (event.pointer != _pointerId) return;
    final dy = event.localPosition.dy - _lastDy;
    _lastDy = event.localPosition.dy;
    _velocityTracker?.addPosition(event.timeStamp, event.localPosition);
    if (dy.abs() < 0.05) return;
    widget.onDelta(dy, _normalizedY(event.localPosition));
  }

  void _onFinish(int pointer) {
    if (pointer != _pointerId) return;
    final vy = _velocityTracker?.getVelocity().pixelsPerSecond.dy ?? 0;
    _pointerId = null;
    _velocityTracker = null;
    widget.onEnd(vy);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onDown,
      onPointerMove: _onMove,
      onPointerUp: (e) => _onFinish(e.pointer),
      onPointerCancel: (e) => _onFinish(e.pointer),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: (_) {},
        onVerticalDragUpdate: (_) {},
        onVerticalDragEnd: (_) {},
        onHorizontalDragStart: (_) {},
        child: const SizedBox.expand(),
      ),
    );
  }
}

/// Tactile notched bar animation displayed briefly along the active side strip
/// while scrolling zoom — resembles Codex thread tick marks / rotary dial notches.
class _EdgeZoomReelBars extends StatelessWidget {
  const _EdgeZoomReelBars({
    required this.side,
    required this.activeSideNotifier,
    required this.zoomNotifier,
    required this.pointerYNotifier,
  });

  final _EdgeZoomSide side;
  final ValueNotifier<_EdgeZoomSide?> activeSideNotifier;
  final ValueNotifier<double> zoomNotifier;
  final ValueNotifier<double> pointerYNotifier;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return IgnorePointer(
      child: ValueListenableBuilder<_EdgeZoomSide?>(
        valueListenable: activeSideNotifier,
        builder: (context, activeSide, _) {
          final isActive = activeSide == side;
          return AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.0,
            duration: Duration(milliseconds: isActive ? 90 : 220),
            curve: Curves.easeOutCubic,
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _EdgeZoomReelPainter(
                  side: side,
                  dark: visuals.dark,
                  zoomNotifier: zoomNotifier,
                  pointerYNotifier: pointerYNotifier,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EdgeZoomReelPainter extends CustomPainter {
  _EdgeZoomReelPainter({
    required this.side,
    required this.dark,
    required this.zoomNotifier,
    required this.pointerYNotifier,
  }) : super(repaint: Listenable.merge([zoomNotifier, pointerYNotifier]));

  final _EdgeZoomSide side;
  final bool dark;
  final ValueNotifier<double> zoomNotifier;
  final ValueNotifier<double> pointerYNotifier;

  @override
  void paint(Canvas canvas, Size size) {
    // Compact vertical reel (~48% of strip height) centered around active touch Y,
    // matching the crisp minimal Codex timeline ticks with tapered top/bottom fade.
    const step = 6.5;
    final reelHeight = (size.height * 0.48).clamp(160.0, 260.0);
    final halfReel = reelHeight * 0.5;
    final focusY = (pointerYNotifier.value * size.height).clamp(
      halfReel + 6.0,
      math.max(halfReel + 6.0, size.height - halfReel - 6.0),
    );
    final topBound = focusY - halfReel;
    final bottomBound = focusY + halfReel;

    final scrollPx = zoomNotifier.value * 92.0;
    final phase = scrollPx % step;
    final baseIndex = (scrollPx / step).floor();
    final startIdx = ((topBound - phase) / step).floor();
    final endIdx = ((bottomBound - phase) / step).ceil();

    final baseColor = dark ? Colors.white : const Color(0xFF1D1D22);
    final isLeft = side == _EdgeZoomSide.left;
    const edgePad = 7.0;

    for (var i = startIdx; i <= endIdx; i++) {
      final y = (i * step) + phase;
      if (y < topBound || y > bottomBound) continue;

      final dist = (y - focusY).abs();
      final edgeFade = (1.0 - (dist / halfReel)).clamp(0.0, 1.0);
      final envelope = Curves.easeOut.transform(edgeFade);
      if (envelope <= 0.02) continue;

      final focusWeight = (1.0 - (dist / 38.0)).clamp(0.0, 1.0);
      final notchIndex = i - baseIndex;
      final isMajor = notchIndex % 5 == 0;

      final barWidth =
          (isMajor ? 9.5 : 5.0) + focusWeight * (isMajor ? 7.5 : 5.5);
      final barHeight = isMajor ? 1.8 : 1.25;
      final alpha =
          ((isMajor ? 0.55 : 0.30) + focusWeight * 0.45) * envelope;

      final color = Color.lerp(
        baseColor,
        AppVisuals.accent,
        focusWeight * 0.9,
      )!.withValues(alpha: alpha.clamp(0.0, 1.0));

      final left = isLeft ? edgePad : size.width - edgePad - barWidth;
      final rrect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, y - barHeight * 0.5, barWidth, barHeight),
        const Radius.circular(1.5),
      );
      canvas.drawRRect(rrect, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_EdgeZoomReelPainter oldDelegate) =>
      oldDelegate.side != side || oldDelegate.dark != dark;
}

class _MinimalBottomHud extends StatelessWidget {
  const _MinimalBottomHud({
    required this.r,
    required this.locating,
    required this.onLocateMe,
  });

  final AppResponsive r;
  final bool locating;
  final VoidCallback onLocateMe;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final bgColor = visuals.dark
        ? const Color(0xFF141826).withValues(alpha: 0.88)
        : visuals.card.withValues(alpha: 0.94);
    final fgColor = visuals.dark ? Colors.white : visuals.heading;
    final borderColor = fgColor.withValues(alpha: 0.14);

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Semantics(
          button: true,
          label: 'Моё местоположение',
          child: PressScale(
            onTap: onLocateMe,
            child: Container(
              key: const Key('map_location_button'),
              height: r.y(40),
              padding: EdgeInsets.symmetric(horizontal: r.x(14)),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(r.s(20)),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: visuals.shadow,
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (locating)
                    SizedBox(
                      width: r.s(16),
                      height: r.s(16),
                      child: const CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppVisuals.accent,
                      ),
                    )
                  else
                    Icon(
                      Icons.my_location_rounded,
                      size: r.s(18),
                      color: AppVisuals.accent,
                    ),
                  SizedBox(width: r.x(6)),
                  Text(
                    'Моё местоположение',
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(13),
                      fontWeight: FontWeight.w700,
                      color: fgColor,
                    ),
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

class _OriginPulseDot extends StatelessWidget {
  const _OriginPulseDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppVisuals.accent.withValues(alpha: 0.25),
      ),
      padding: const EdgeInsets.all(4),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppVisuals.accent,
          border: Border.all(color: Colors.white, width: 2.5),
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
    required this.onSelectSpot,
  });

  final AppVisuals visuals;
  final List<MapSpot> spots;
  final String? selectedSpotId;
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
          children: [
            for (final spot in spots)
              GestureDetector(
                onTap: () => onSelectSpot(spot),
                child: SizedBox(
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

class _SpotPreviewCard extends StatelessWidget {
  const _SpotPreviewCard({
    super.key,
    required this.spot,
    required this.routeActive,
    required this.completedPoints,
    required this.onClose,
    required this.onStart,
    required this.onStop,
    required this.onCheckPoint,
  });

  final MapSpot spot;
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

class _MapToolbar extends StatelessWidget {
  const _MapToolbar({
    required this.r,
    required this.selectedCategory,
    required this.searchOpen,
    required this.nearbyOnly,
    required this.onToggleSearch,
    required this.onToggleFilter,
    required this.onCategorySelected,
  });

  final AppResponsive r;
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
        r: r,
        asset: AppAssets.search,
        label: 'Поиск',
        selected: searchOpen,
        onTap: onToggleSearch,
      ),
      SizedBox(width: r.x(12)),
      _MapIconTool(
        r: r,
        asset: AppAssets.filter,
        label: 'Фильтры',
        selected: nearbyOnly,
        onTap: onToggleFilter,
      ),
      SizedBox(width: r.x(14)),
      Expanded(
        child: _MapCategoryTool(
          r: r,
          label: 'Задания',
          selected: selectedCategory == 'ЗАДАНИЯ',
          onTap: () => onCategorySelected('ЗАДАНИЯ'),
        ),
      ),
      SizedBox(width: r.x(12)),
      Expanded(
        child: _MapCategoryTool(
          r: r,
          label: 'Партнёры',
          selected: selectedCategory == 'ПАРТНЁРЫ',
          onTap: () => onCategorySelected('ПАРТНЁРЫ'),
        ),
      ),
    ],
  );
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
          decoration: _toolDecoration(context, r: r, selected: selected, radius: 15),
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
          decoration: _toolDecoration(context, r: r, selected: selected, radius: 10),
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