import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/location/user_location_service.dart';
import 'package:walk_city/features/map/domain/walking_route.dart';

bool get _isFlutterTestEnv =>
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

/// Builds pedestrian street routes via OSRM public routing engine with
/// coordinate caching, Russian turn-by-turn formatting, and smart offline fallback.
class WalkingRouteService {
  WalkingRouteService({http.Client? httpClient})
    : _http = httpClient ?? http.Client();

  final http.Client _http;
  final Map<String, WalkingRoute> _cache = {};

  static const double _walkingSpeedMps = 1.38; // ~5.0 km/h pedestrian pace

  Future<WalkingRoute> buildRoute({
    required String routeId,
    required String destinationTitle,
    required List<Geographic> waypoints,
  }) async {
    if (waypoints.length < 2) {
      throw ArgumentError('At least 2 waypoints are required to build a route');
    }

    final key = _cacheKey(routeId, waypoints);
    final cached = _cache[key];
    if (cached != null) return cached;

    WalkingRoute? resolved;
    if (!_isFlutterTestEnv) {
      resolved = await _fetchOsrmWalkingRoute(
        routeId: routeId,
        destinationTitle: destinationTitle,
        waypoints: waypoints,
      );
    }
    resolved ??= _buildFallbackStreetRoute(
      routeId: routeId,
      destinationTitle: destinationTitle,
      waypoints: waypoints,
    );

    _cache[key] = resolved;
    return resolved;
  }

  String _cacheKey(String routeId, List<Geographic> waypoints) {
    final pts = waypoints
        .map(
          (w) => '${w.lon.toStringAsFixed(4)},${w.lat.toStringAsFixed(4)}',
        )
        .join(';');
    return '$routeId|$pts';
  }

  Future<WalkingRoute?> _fetchOsrmWalkingRoute({
    required String routeId,
    required String destinationTitle,
    required List<Geographic> waypoints,
  }) async {
    try {
      final coordsParam = waypoints
          .map(
            (p) => '${p.lon.toStringAsFixed(6)},${p.lat.toStringAsFixed(6)}',
          )
          .join(';');
      final uri = Uri.parse(
        'https://router.project-osrm.org/route/v1/foot/$coordsParam'
        '?overview=full&geometries=geojson&steps=true&annotations=false',
      );
      final resp = await _http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode != 200) return null;

      final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
      if (decoded['code'] != 'Ok') return null;
      final routes = decoded['routes'] as List<dynamic>?;
      if (routes == null || routes.isEmpty) return null;

      final first = routes.first as Map<String, dynamic>;
      final geometry = first['geometry'] as Map<String, dynamic>?;
      final rawCoords = geometry?['coordinates'] as List<dynamic>?;
      if (rawCoords == null || rawCoords.length < 2) return null;

      final coordinates = <Geographic>[
        for (final pair in rawCoords)
          if (pair is List && pair.length >= 2)
            Geographic(
              lon: (pair[0] as num).toDouble(),
              lat: (pair[1] as num).toDouble(),
            ),
      ];
      if (coordinates.length < 2) return null;

      final distanceMeters = (first['distance'] as num?)?.toDouble() ??
          _polylineLengthMeters(coordinates);
      // Use realistic pedestrian speed (~5 km/h) if OSRM returns fast scooter/default timing.
      final osrmDuration = (first['duration'] as num?)?.round() ?? 0;
      final walkingSeconds = math.max(
        osrmDuration,
        (distanceMeters / _walkingSpeedMps).round(),
      );

      final steps = _parseOsrmSteps(
        first['legs'] as List<dynamic>? ?? const [],
        destinationTitle: destinationTitle,
        fallbackEnd: coordinates.last,
      );

      return WalkingRoute(
        routeId: routeId,
        destinationTitle: destinationTitle,
        coordinates: coordinates,
        waypoints: List<Geographic>.unmodifiable(waypoints),
        distanceMeters: distanceMeters,
        durationSeconds: walkingSeconds,
        steps: List<RouteStep>.unmodifiable(steps),
        fromStreetNetwork: true,
      );
    } catch (_) {
      return null;
    }
  }

  List<RouteStep> _parseOsrmSteps(
    List<dynamic> legs, {
    required String destinationTitle,
    required Geographic fallbackEnd,
  }) {
    final steps = <RouteStep>[];
    for (final rawLeg in legs) {
      if (rawLeg is! Map<String, dynamic>) continue;
      final rawSteps = rawLeg['steps'] as List<dynamic>? ?? const [];
      for (final rawStep in rawSteps) {
        if (rawStep is! Map<String, dynamic>) continue;
        final maneuverMap =
            rawStep['maneuver'] as Map<String, dynamic>? ?? const {};
        final type = (maneuverMap['type'] as String? ?? '').toLowerCase();
        final modifier =
            (maneuverMap['modifier'] as String? ?? '').toLowerCase();
        final name = (rawStep['name'] as String? ?? '').trim();
        final dist = (rawStep['distance'] as num?)?.toDouble() ?? 0.0;
        final locList = maneuverMap['location'] as List<dynamic>?;
        final loc = (locList != null && locList.length >= 2)
            ? Geographic(
                lon: (locList[0] as num).toDouble(),
                lat: (locList[1] as num).toDouble(),
              )
            : fallbackEnd;

        final maneuver = _mapOsrmManeuver(type, modifier);
        final instruction = _formatRussianInstruction(
          maneuver,
          streetName: name,
          destinationTitle: destinationTitle,
        );
        if (dist < 4.0 &&
            maneuver != ManeuverType.arrive &&
            maneuver != ManeuverType.depart) {
          continue;
        }
        steps.add(
          RouteStep(
            instruction: instruction,
            streetName: name,
            distanceMeters: dist,
            durationSeconds: math.max(1, (dist / _walkingSpeedMps).round()),
            maneuver: maneuver,
            location: loc,
          ),
        );
      }
    }
    if (steps.isEmpty) {
      steps.add(
        RouteStep(
          instruction: 'Направляйтесь к точке «$destinationTitle»',
          streetName: '',
          distanceMeters: 0,
          durationSeconds: 60,
          maneuver: ManeuverType.depart,
          location: fallbackEnd,
        ),
      );
    }
    return steps;
  }

  ManeuverType _mapOsrmManeuver(String type, String modifier) {
    if (type == 'arrive') return ManeuverType.arrive;
    if (type == 'depart') return ManeuverType.depart;
    switch (modifier) {
      case 'slight right':
        return ManeuverType.slightRight;
      case 'right':
        return ManeuverType.right;
      case 'sharp right':
        return ManeuverType.sharpRight;
      case 'slight left':
        return ManeuverType.slightLeft;
      case 'left':
        return ManeuverType.left;
      case 'sharp left':
        return ManeuverType.sharpLeft;
      case 'uturn':
        return ManeuverType.uturn;
      default:
        return ManeuverType.straight;
    }
  }

  String _formatRussianInstruction(
    ManeuverType maneuver, {
    required String streetName,
    required String destinationTitle,
  }) {
    final onStreet = streetName.isEmpty ? '' : ' по $streetName';
    final toStreet = streetName.isEmpty ? '' : ' на $streetName';
    switch (maneuver) {
      case ManeuverType.depart:
        return streetName.isEmpty
            ? 'Начните движение к цели'
            : 'Идите$onStreet';
      case ManeuverType.straight:
        return streetName.isEmpty
            ? 'Идите прямо'
            : 'Продолжайте прямо$onStreet';
      case ManeuverType.slightRight:
        return 'Держитесь правее$toStreet';
      case ManeuverType.right:
        return 'Поверните направо$toStreet';
      case ManeuverType.sharpRight:
        return 'Резкий поворот направо$toStreet';
      case ManeuverType.slightLeft:
        return 'Держитесь левее$toStreet';
      case ManeuverType.left:
        return 'Поверните налево$toStreet';
      case ManeuverType.sharpLeft:
        return 'Резкий поворот налево$toStreet';
      case ManeuverType.uturn:
        return 'Развернитесь$onStreet';
      case ManeuverType.arrive:
        return 'Финиш: $destinationTitle';
    }
  }

  /// Offline fallback generating smoothed orthogonal street-grid segments
  /// with dense intermediate points so walk simulation & progress always work.
  WalkingRoute _buildFallbackStreetRoute({
    required String routeId,
    required String destinationTitle,
    required List<Geographic> waypoints,
  }) {
    final coordinates = <Geographic>[];
    final steps = <RouteStep>[];

    for (var i = 0; i < waypoints.length - 1; i++) {
      final a = waypoints[i];
      final b = waypoints[i + 1];
      final corner = Geographic(lon: b.lon, lat: a.lat);
      final leg1 = _interpolate(a, corner, 6);
      final leg2 = _interpolate(corner, b, 6);

      if (coordinates.isEmpty) coordinates.addAll(leg1);
      coordinates.addAll(leg2.skip(1));

      final dist = UserLocationService.distanceMeters(a, b) * 1.18;
      steps.add(
        RouteStep(
          instruction: i == 0
              ? 'Идите по направлению к точке маршрута'
              : 'Поверните к следующей точке (${i + 1})',
          streetName: 'Пешеходная дорожка',
          distanceMeters: dist,
          durationSeconds: math.max(15, (dist / _walkingSpeedMps).round()),
          maneuver: i == 0 ? ManeuverType.depart : ManeuverType.slightRight,
          location: a,
        ),
      );
    }

    steps.add(
      RouteStep(
        instruction: 'Финиш: $destinationTitle',
        streetName: '',
        distanceMeters: 0,
        durationSeconds: 0,
        maneuver: ManeuverType.arrive,
        location: waypoints.last,
      ),
    );

    final totalDist = _polylineLengthMeters(coordinates);
    return WalkingRoute(
      routeId: routeId,
      destinationTitle: destinationTitle,
      coordinates: List<Geographic>.unmodifiable(coordinates),
      waypoints: List<Geographic>.unmodifiable(waypoints),
      distanceMeters: totalDist,
      durationSeconds: math.max(30, (totalDist / _walkingSpeedMps).round()),
      steps: List<RouteStep>.unmodifiable(steps),
      fromStreetNetwork: false,
    );
  }

  List<Geographic> _interpolate(Geographic a, Geographic b, int segments) {
    return [
      for (var i = 0; i <= segments; i++)
        Geographic(
          lon: a.lon + (b.lon - a.lon) * (i / segments),
          lat: a.lat + (b.lat - a.lat) * (i / segments),
        ),
    ];
  }

  /// Splits route into completed vs remaining polyline relative to [userPoint].
  static RouteSplitProgress evaluateProgress({
    required WalkingRoute route,
    required Geographic userPoint,
    double arrivalRadiusMeters = 40.0,
  }) {
    final coords = route.coordinates;
    if (coords.length < 2) {
      return RouteSplitProgress(
        completedCoordinates: const [],
        remainingCoordinates: coords,
        remainingMeters: 0,
        remainingSeconds: 0,
        progressFraction: 1,
        activeStep: route.steps.isNotEmpty ? route.steps.last : null,
        distanceToNextStepMeters: 0,
        arrivedAtTarget: true,
      );
    }

    // Find nearest vertex index along route geometry.
    var closestIdx = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < coords.length; i++) {
      final d = UserLocationService.distanceMeters(userPoint, coords[i]);
      if (d < bestDist) {
        bestDist = d;
        closestIdx = i;
      }
    }

    final completed = coords.sublist(0, closestIdx + 1);
    final remaining = <Geographic>[
      userPoint,
      ...coords.sublist(closestIdx),
    ];
    final remainingMeters = _polylineLengthMeters(remaining);
    final remainingSeconds =
        math.max(0, (remainingMeters / _walkingSpeedMps).round());
    final distToDest = UserLocationService.distanceMeters(
      userPoint,
      coords.last,
    );
    final progress = route.distanceMeters <= 1
        ? 1.0
        : (1.0 - (remainingMeters / route.distanceMeters)).clamp(0.0, 1.0);

    RouteStep? nextStep;
    var nextStepDist = distToDest;
    for (final step in route.steps) {
      if (step.maneuver == ManeuverType.depart) continue;
      final d = UserLocationService.distanceMeters(userPoint, step.location);
      if (d > 12.0 || step.maneuver == ManeuverType.arrive) {
        nextStep = step;
        nextStepDist = d;
        break;
      }
    }
    nextStep ??= route.steps.isNotEmpty ? route.steps.last : null;

    return RouteSplitProgress(
      completedCoordinates: completed,
      remainingCoordinates: remaining,
      remainingMeters: remainingMeters,
      remainingSeconds: remainingSeconds,
      progressFraction: progress,
      activeStep: nextStep,
      distanceToNextStepMeters: nextStepDist,
      arrivedAtTarget: distToDest <= arrivalRadiusMeters,
    );
  }

  static double _polylineLengthMeters(List<Geographic> pts) {
    var total = 0.0;
    for (var i = 0; i < pts.length - 1; i++) {
      total += UserLocationService.distanceMeters(pts[i], pts[i + 1]);
    }
    return total;
  }

  void dispose() {
    _http.close();
  }
}
