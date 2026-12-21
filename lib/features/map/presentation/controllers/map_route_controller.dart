import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/location/user_location_service.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';
import 'package:walk_city/features/map/data/map_spots.dart';
import 'package:walk_city/features/map/data/walking_route_service.dart';
import 'package:walk_city/features/map/domain/walking_route.dart';

/// Encapsulates Map tab state, live GPS updates, real pedestrian routing,
/// turn-by-turn progress tracking, EVRAZ quest state, and walk simulation
/// so UI widgets stay small and avoid rebuilding [MapLibreMap].
class MapRouteController extends ChangeNotifier {
  MapRouteController({
    UserLocationService? locationService,
    WalkingRouteService? routeService,
    AppProgressController? progressController,
  }) : locationService = locationService ?? UserLocationService(),
       _routeService = routeService ?? WalkingRouteService(),
       progressController = progressController ?? AppProgressController.instance {
    this.locationService.addListener(_onLocationChanged);
  }

  final UserLocationService locationService;
  final WalkingRouteService _routeService;
  final AppProgressController progressController;

  String _selectedCategory = 'ЗАДАНИЯ';
  bool _searchOpen = false;
  bool _nearbyOnly = false;
  String _query = '';
  bool _followUser = false;

  MapSpot? _selectedSpot;
  bool _routeActive = false;
  bool _routeLoading = false;
  WalkingRoute? _activeRoute;
  RouteSplitProgress? _routeProgress;
  int _completedPoints = 0;

  bool _evrazPaused = false;
  bool _evrazMinimized = false;
  EvrazWaypoint? _selectedEvrazWaypoint;
  int _evrazCompletedPoints = 3;

  Timer? _walkSimTimer;
  int _simCoordIndex = 0;
  int _routeBuildNonce = 0;
  DateTime _lastRouteRebuild = DateTime.fromMillisecondsSinceEpoch(0);
  bool _disposed = false;

  /// Fired whenever a route checkpoint or finish completes (consumed once).
  String? pendingToastMessage;

  String get selectedCategory => _selectedCategory;
  bool get searchOpen => _searchOpen;
  bool get nearbyOnly => _nearbyOnly;
  String get query => _query;
  bool get followUser => _followUser;
  LocationSnapshot get location => locationService.snapshot;
  Geographic get userPoint => locationService.snapshot.effectivePoint;

  MapSpot? get selectedSpot => _selectedSpot;
  bool get routeActive => _routeActive;
  bool get routeLoading => _routeLoading;
  WalkingRoute? get activeRoute => _activeRoute;
  RouteSplitProgress? get routeProgress => _routeProgress;
  int get completedPoints =>
      isEvrazSelected ? _evrazCompletedPoints : _completedPoints;

  bool get evrazPaused => _evrazPaused;
  bool get evrazMinimized => _evrazMinimized;
  bool get evrazFavorite => progressController.isSpotFavorite('evraz');
  EvrazWaypoint? get selectedEvrazWaypoint => _selectedEvrazWaypoint;

  bool get isEvrazSelected => _selectedSpot?.id == 'evraz';
  bool get isEvrazMode =>
      isEvrazSelected || _evrazPaused || _selectedEvrazWaypoint != null;
  bool get showStandingPhoenixMarker =>
      !isEvrazSelected &&
      !_routeActive &&
      !_evrazPaused &&
      !_evrazMinimized &&
      _selectedEvrazWaypoint == null;
  bool get isSimulatingWalk => _walkSimTimer?.isActive ?? false;

  List<MapSpot> get visibleSpots => mapSpots.where((s) {
    if (_selectedCategory == 'ПАРТНЁРЫ') {
      if (!s.partner && s.id != 'evraz') return false;
    } else if (s.category != _selectedCategory) {
      return false;
    }
    if (_nearbyOnly && distanceToSpotMeters(s) > 1200) return false;
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      if (!s.title.toLowerCase().contains(q) &&
          !s.subtitle.toLowerCase().contains(q)) {
        return false;
      }
    }
    return true;
  }).toList();

  double distanceToSpotMeters(MapSpot spot) =>
      UserLocationService.distanceMeters(userPoint, spot.point);

  String distanceLabelForSpot(MapSpot spot) {
    final active = _activeRoute;
    if (active != null && active.routeId == spot.id) {
      final meters = _routeProgress?.remainingMeters ?? active.distanceMeters;
      return UserLocationService.formatDistance(meters);
    }
    return UserLocationService.formatDistance(distanceToSpotMeters(spot));
  }

  String etaLabelForSpot(MapSpot spot) {
    final active = _activeRoute;
    if (active != null && active.routeId == spot.id) {
      final secs = _routeProgress?.remainingSeconds ?? active.durationSeconds;
      final mins = (secs / 60).ceil().clamp(1, 999);
      return '~$mins мин';
    }
    final roughWalkMeters = distanceToSpotMeters(spot) * 1.22;
    final mins = (roughWalkMeters / 82.0).ceil().clamp(1, 999);
    return '~$mins мин';
  }

  void _onLocationChanged() {
    if (_disposed) return;
    if (_activeRoute != null && _routeActive) {
      _recomputeSplitProgress();
      // Auto-refresh street route if user moved far from route start & not simulating.
      if (!isSimulatingWalk && _routeProgress != null) {
        final now = DateTime.now();
        final offRoute = _routeProgress!.remainingCoordinates.isNotEmpty &&
            UserLocationService.distanceMeters(
                  userPoint,
                  _routeProgress!.remainingCoordinates.length > 1
                      ? _routeProgress!.remainingCoordinates[1]
                      : userPoint,
                ) >
                65.0;
        if (offRoute && now.difference(_lastRouteRebuild).inSeconds >= 8) {
          _lastRouteRebuild = now;
          unawaited(_rebuildActiveRoute(fromLiveUpdate: true));
        }
      }
    }
    notifyListeners();
  }

  Future<String?> locateUser({bool requestPermission = true}) async {
    _followUser = true;
    notifyListeners();
    final msg = await locationService.refreshAndTrack(
      requestPermission: requestPermission,
    );
    if (_activeRoute != null && _routeActive) {
      unawaited(_rebuildActiveRoute(fromLiveUpdate: true));
    }
    return msg;
  }

  void onUserPannedMap() {
    if (_followUser) {
      _followUser = false;
      notifyListeners();
    }
  }

  void setCategory(String category) {
    if (_selectedCategory == category) return;
    stopWalkSimulation(restoreGps: false);
    _selectedCategory = category;
    _selectedSpot = null;
    _selectedEvrazWaypoint = null;
    _routeActive = false;
    _activeRoute = null;
    _routeProgress = null;
    _evrazPaused = false;
    _evrazMinimized = false;
    notifyListeners();
  }

  void toggleSearch() {
    _searchOpen = !_searchOpen;
    if (!_searchOpen) _query = '';
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  void toggleNearbyFilter() {
    _nearbyOnly = !_nearbyOnly;
    notifyListeners();
  }

  void selectSpot(MapSpot spot, {bool autoStartRoute = false}) {
    stopWalkSimulation(restoreGps: false);
    _selectedSpot = spot;
    _selectedEvrazWaypoint = null;
    _routeActive = autoStartRoute;
    _evrazPaused = false;
    _evrazMinimized = false;
    _followUser = false;
    if (spot.id != 'evraz') {
      _completedPoints = progressController.isSpotCompleted(spot.id)
          ? spot.totalStops
          : 0;
    }
    notifyListeners();
    unawaited(_rebuildActiveRoute());
  }

  void selectEvrazFromTrigger({bool autoStart = false}) {
    final evrazSpot = findMapSpotById('evraz');
    _selectedCategory = 'ПАРТНЁРЫ';
    _selectedSpot = evrazSpot;
    _selectedEvrazWaypoint = null;
    _routeActive = autoStart;
    _evrazPaused = false;
    _evrazMinimized = false;
    _followUser = false;
    notifyListeners();
    unawaited(_rebuildActiveRoute());
  }

  void selectEvrazWaypoint(EvrazWaypoint wp) {
    _selectedEvrazWaypoint = wp;
    _selectedSpot ??= findMapSpotById('evraz');
    notifyListeners();
  }

  void closeEvrazWaypoint() {
    _selectedEvrazWaypoint = null;
    notifyListeners();
  }

  void startOrResumeRoute() {
    if (_selectedSpot == null) return;
    _routeActive = true;
    _evrazPaused = false;
    _evrazMinimized = false;
    notifyListeners();
    if (_activeRoute == null || _activeRoute!.routeId != _selectedSpot!.id) {
      unawaited(_rebuildActiveRoute());
    } else {
      _recomputeSplitProgress();
      notifyListeners();
    }
  }

  void stopOrPauseRoute() {
    stopWalkSimulation(restoreGps: false);
    _routeActive = false;
    if (isEvrazSelected) {
      _evrazPaused = true;
    } else {
      _activeRoute = null;
      _routeProgress = null;
    }
    notifyListeners();
  }

  void clearSelection() {
    stopWalkSimulation(restoreGps: false);
    _selectedSpot = null;
    _selectedEvrazWaypoint = null;
    _routeActive = false;
    _routeLoading = false;
    _activeRoute = null;
    _routeProgress = null;
    _evrazPaused = false;
    _evrazMinimized = false;
    notifyListeners();
  }

  void minimizeEvraz() {
    _evrazMinimized = true;
    notifyListeners();
  }

  void expandEvraz() {
    _evrazMinimized = false;
    notifyListeners();
  }

  void toggleEvrazFavorite() {
    progressController.toggleFavoriteSpot('evraz');
    notifyListeners();
  }

  void advanceSpotCheckpoint() {
    final spot = _selectedSpot;
    if (spot == null) return;

    if (spot.id == 'evraz') {
      if (_evrazCompletedPoints < evrazWaypoints.length) {
        _evrazCompletedPoints++;
      }
      _selectedEvrazWaypoint = null;
      final done = _evrazCompletedPoints >= evrazWaypoints.length;
      if (done) {
        progressController.recordRouteProgress(
          spotId: 'evraz',
          gainedXp: 100,
          gainedPoints: 150,
          walkedMetersDelta: (_activeRoute?.distanceMeters ?? 1000).round(),
          completed: true,
        );
        pendingToastMessage = 'Маршрут ЕВРАЗ завершён! +100 XP и +150 Б.';
      } else {
        pendingToastMessage =
            'Точка отмечена ($_evrazCompletedPoints/${evrazWaypoints.length})';
      }
      notifyListeners();
      unawaited(_rebuildActiveRoute(fromLiveUpdate: true));
      return;
    }

    final total = spot.totalStops;
    if (_completedPoints < total) {
      _completedPoints++;
    }
    final completed = _completedPoints >= total;
    if (completed) {
      progressController.recordRouteProgress(
        spotId: spot.id,
        gainedXp: spot.xpValue,
        gainedPoints: spot.pointsValue,
        walkedMetersDelta: (_activeRoute?.distanceMeters ?? spot.distanceMeters)
            .round(),
        completed: true,
      );
      stopWalkSimulation(restoreGps: false);
      pendingToastMessage =
          'Маршрут «${spot.title}» завершён! ${spot.xp} ${spot.points}';
    } else {
      pendingToastMessage = 'Точка $_completedPoints/$total отмечена';
    }
    notifyListeners();
  }

  /// Lets the user move their simulated position (e.g. long-press on map)
  /// and automatically recalculates the active walking route from there.
  void placeSimulatedUserAt(Geographic point) {
    stopWalkSimulation(restoreGps: false);
    locationService.setSimulatedPoint(point);
    if (_selectedSpot != null) {
      unawaited(_rebuildActiveRoute(fromLiveUpdate: true));
    }
  }

  void toggleWalkSimulation() {
    if (isSimulatingWalk) {
      stopWalkSimulation(restoreGps: true);
      return;
    }
    final route = _activeRoute;
    if (route == null || route.coordinates.length < 2) {
      unawaited(_rebuildActiveRoute().then((_) {
        if (!_disposed && _activeRoute != null) {
          _startSimTimer(_activeRoute!);
        }
      }));
      return;
    }
    _startSimTimer(route);
  }

  void _startSimTimer(WalkingRoute route) {
    _walkSimTimer?.cancel();
    _simCoordIndex = 0;
    _routeActive = true;
    _followUser = true;
    final coords = route.coordinates;
    locationService.setSimulatedPoint(
      coords.first,
      headingDegrees: coords.length > 1
          ? UserLocationService.bearingDegrees(coords[0], coords[1])
          : 0,
    );
    _recomputeSplitProgress();
    notifyListeners();

    final stride = math.max(1, (coords.length / 26).ceil());
    _walkSimTimer = Timer.periodic(const Duration(milliseconds: 420), (timer) {
      if (_disposed || !_routeActive) {
        timer.cancel();
        return;
      }
      _simCoordIndex += stride;
      if (_simCoordIndex >= coords.length - 1) {
        _simCoordIndex = coords.length - 1;
        final last = coords.last;
        final prev = coords[math.max(0, _simCoordIndex - 1)];
        locationService.setSimulatedPoint(
          last,
          headingDegrees: UserLocationService.bearingDegrees(prev, last),
        );
        timer.cancel();
        _recomputeSplitProgress();
        advanceSpotCheckpoint();
        notifyListeners();
        return;
      }
      final prev = coords[math.max(0, _simCoordIndex - stride)];
      final next = coords[_simCoordIndex];
      locationService.setSimulatedPoint(
        next,
        headingDegrees: UserLocationService.bearingDegrees(prev, next),
      );
      _recomputeSplitProgress();
      notifyListeners();
    });
  }

  void stopWalkSimulation({required bool restoreGps}) {
    if (_walkSimTimer != null) {
      _walkSimTimer!.cancel();
      _walkSimTimer = null;
      if (restoreGps) {
        unawaited(locationService.clearSimulation());
      }
      notifyListeners();
    }
  }

  Future<void> _rebuildActiveRoute({bool fromLiveUpdate = false}) async {
    final spot = _selectedSpot;
    if (spot == null) return;
    final waypoints = _waypointsForSpot(spot);
    if (waypoints.length < 2) return;

    final nonce = ++_routeBuildNonce;
    if (!fromLiveUpdate) {
      _routeLoading = true;
      notifyListeners();
    }

    try {
      final route = await _routeService.buildRoute(
        routeId: spot.id,
        destinationTitle: spot.title,
        waypoints: waypoints,
      );
      if (_disposed || nonce != _routeBuildNonce) return;
      _activeRoute = route;
      _recomputeSplitProgress();
    } finally {
      if (!_disposed && nonce == _routeBuildNonce) {
        _routeLoading = false;
        notifyListeners();
      }
    }
  }

  List<Geographic> _waypointsForSpot(MapSpot spot) {
    if (spot.id == 'evraz') {
      final startIdx = _evrazCompletedPoints.clamp(0, evrazWaypoints.length - 1);
      final remainingStops = [
        for (var i = startIdx; i < evrazWaypoints.length; i++)
          evrazWaypoints[i].point,
      ];
      return [userPoint, ...remainingStops];
    }
    if (spot.checkpoints.isNotEmpty) {
      final idx = _completedPoints.clamp(0, spot.checkpoints.length - 1);
      return [userPoint, ...spot.checkpoints.sublist(idx)];
    }
    return [userPoint, spot.point];
  }

  void _recomputeSplitProgress() {
    final route = _activeRoute;
    if (route == null) {
      _routeProgress = null;
      return;
    }
    _routeProgress = WalkingRouteService.evaluateProgress(
      route: route,
      userPoint: userPoint,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _walkSimTimer?.cancel();
    locationService.removeListener(_onLocationChanged);
    locationService.dispose();
    _routeService.dispose();
    super.dispose();
  }
}
