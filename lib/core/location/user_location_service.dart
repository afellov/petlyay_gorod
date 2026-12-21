import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre/maplibre.dart' hide Position;
import 'package:walk_city/features/map/data/map_config.dart';
import 'package:walk_city/features/routes/domain/route_geo_fence.dart';

bool get _isFlutterTestEnv =>
    !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

enum LocationSourceState {
  initializing,
  liveGps,
  simulatedWalk,
  novokuznetskFallback,
}

class LocationSnapshot {
  const LocationSnapshot({
    required this.effectivePoint,
    required this.rawPoint,
    required this.accuracyMeters,
    required this.headingDegrees,
    required this.speedMps,
    required this.sourceState,
    this.fallbackReason,
    this.locating = false,
  });

  final Geographic effectivePoint;
  final Geographic? rawPoint;
  final double accuracyMeters;
  final double? headingDegrees;
  final double speedMps;
  final LocationSourceState sourceState;
  final String? fallbackReason;
  final bool locating;

  bool get isLiveGps => sourceState == LocationSourceState.liveGps;
  bool get isSimulated => sourceState == LocationSourceState.simulatedWalk;
  bool get isFallback =>
      sourceState == LocationSourceState.novokuznetskFallback;

  LocationSnapshot copyWith({
    Geographic? effectivePoint,
    Geographic? rawPoint,
    double? accuracyMeters,
    double? headingDegrees,
    bool clearHeading = false,
    double? speedMps,
    LocationSourceState? sourceState,
    String? fallbackReason,
    bool clearFallbackReason = false,
    bool? locating,
  }) {
    return LocationSnapshot(
      effectivePoint: effectivePoint ?? this.effectivePoint,
      rawPoint: rawPoint ?? this.rawPoint,
      accuracyMeters: accuracyMeters ?? this.accuracyMeters,
      headingDegrees: clearHeading
          ? null
          : (headingDegrees ?? this.headingDegrees),
      speedMps: speedMps ?? this.speedMps,
      sourceState: sourceState ?? this.sourceState,
      fallbackReason: clearFallbackReason
          ? null
          : (fallbackReason ?? this.fallbackReason),
      locating: locating ?? this.locating,
    );
  }
}

/// Manages live user GPS/browser geolocation, accuracy/heading smoothing,
/// Novokuznetsk bounds fallback, and optional test/walk coordinate override.
class UserLocationService extends ChangeNotifier {
  UserLocationService({
    Geographic defaultOrigin = defaultNovokuznetskOrigin,
  }) : _snapshot = LocationSnapshot(
         effectivePoint: defaultOrigin,
         rawPoint: null,
         accuracyMeters: 18.0,
         headingDegrees: null,
         speedMps: 0.0,
         sourceState: LocationSourceState.initializing,
       );

  static const Geographic defaultNovokuznetskOrigin = Geographic(
    lon: 87.1216,
    lat: 53.7596,
  );

  LocationSnapshot _snapshot;
  LocationSnapshot get snapshot => _snapshot;

  StreamSubscription<Position>? _positionSub;
  bool _streamStarted = false;
  bool _disposed = false;

  static bool isInsideCityBounds(Geographic p) {
    const b = MapConfig.NOVOKUZNETSK_BOUNDS;
    return p.lon >= b.west &&
        p.lon <= b.east &&
        p.lat >= b.south &&
        p.lat <= b.north;
  }

  static double distanceMeters(Geographic from, Geographic to) =>
      RouteGeoFence.distanceMeters(
        fromLatitude: from.lat,
        fromLongitude: from.lon,
        toLatitude: to.lat,
        toLongitude: to.lon,
      );

  static String formatDistance(double meters) {
    if (meters < 1000) {
      final rounded = (meters / 10).round() * 10;
      return '${math.max(10, rounded)} м';
    }
    final km = meters / 1000.0;
    return km >= 10
        ? '${km.toStringAsFixed(0)} км'
        : '${km.toStringAsFixed(1)} км';
  }

  static double bearingDegrees(Geographic from, Geographic to) {
    final lat1 = from.lat * math.pi / 180.0;
    final lat2 = to.lat * math.pi / 180.0;
    final dLon = (to.lon - from.lon) * math.pi / 180.0;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);
    return (math.atan2(y, x) * 180.0 / math.pi + 360.0) % 360.0;
  }

  /// Requests permission if needed, resolves current fix, and subscribes
  /// to live GPS updates when available. Returns any user-facing hint/error.
  Future<String?> refreshAndTrack({bool requestPermission = true}) async {
    if (_disposed) return null;
    if (_isFlutterTestEnv) {
      _updateSnapshot(
        _snapshot.copyWith(
          effectivePoint: defaultNovokuznetskOrigin,
          sourceState: LocationSourceState.novokuznetskFallback,
          fallbackReason: 'Демо-геопозиция: центр Новокузнецка',
          locating: false,
        ),
      );
      return null;
    }

    _updateSnapshot(_snapshot.copyWith(locating: true));
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _applyFallback('Геолокация выключена — используется центр Новокузнецка');
        return 'Включите геолокацию на устройстве';
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied && requestPermission) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _applyFallback('Нет разрешения GPS — используется центр Новокузнецка');
        return 'Нет доступа к местоположению';
      }

      if (!kIsWeb) {
        try {
          final last = await Geolocator.getLastKnownPosition();
          if (last != null && !_snapshot.isSimulated) {
            _ingestPosition(last);
          }
        } catch (_) {}
      }

      final current = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 7),
        ),
      );
      _ingestPosition(current);
      _ensureStream();
      return _snapshot.isFallback ? _snapshot.fallbackReason : null;
    } catch (_) {
      _applyFallback('Не удалось получить GPS — центр Новокузнецка');
      return 'Определена демо-позиция в центре города';
    } finally {
      _updateSnapshot(_snapshot.copyWith(locating: false));
    }
  }

  void _ensureStream() {
    if (_streamStarted || _disposed || _isFlutterTestEnv) return;
    _streamStarted = true;
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 4,
      ),
    ).listen(
      (pos) {
        if (!_snapshot.isSimulated) {
          _ingestPosition(pos);
        }
      },
      onError: (_) {},
    );
  }

  void _ingestPosition(Position pos) {
    final raw = Geographic(lon: pos.longitude, lat: pos.latitude);
    final inCity = isInsideCityBounds(raw);
    final effective = inCity ? raw : defaultNovokuznetskOrigin;
    final heading = (pos.heading >= 0 && pos.heading <= 360 && pos.speed >= 0.4)
        ? pos.heading
        : _snapshot.headingDegrees;

    _updateSnapshot(
      _snapshot.copyWith(
        effectivePoint: effective,
        rawPoint: raw,
        accuracyMeters: pos.accuracy > 0 ? pos.accuracy : 12.0,
        headingDegrees: heading,
        speedMps: math.max(0.0, pos.speed),
        sourceState: inCity
            ? LocationSourceState.liveGps
            : LocationSourceState.novokuznetskFallback,
        fallbackReason: inCity
            ? null
            : 'Вы за пределами Новокузнецка — центр города на карте',
        clearFallbackReason: inCity,
      ),
    );
  }

  void _applyFallback(String reason) {
    if (_snapshot.isSimulated) return;
    _updateSnapshot(
      _snapshot.copyWith(
        effectivePoint: defaultNovokuznetskOrigin,
        accuracyMeters: 22.0,
        sourceState: LocationSourceState.novokuznetskFallback,
        fallbackReason: reason,
      ),
    );
  }

  /// Sets an interactive simulated/custom position inside Novokuznetsk.
  void setSimulatedPoint(Geographic point, {double? headingDegrees}) {
    _updateSnapshot(
      _snapshot.copyWith(
        effectivePoint: point,
        accuracyMeters: 6.0,
        headingDegrees: headingDegrees ?? _snapshot.headingDegrees,
        speedMps: 1.4,
        sourceState: LocationSourceState.simulatedWalk,
        fallbackReason: 'Режим симуляции прогулки',
        locating: false,
      ),
    );
  }

  /// Exits walk simulation and restores live GPS if available.
  Future<void> clearSimulation() async {
    if (!_snapshot.isSimulated) return;
    final raw = _snapshot.rawPoint;
    if (raw != null && isInsideCityBounds(raw)) {
      _updateSnapshot(
        _snapshot.copyWith(
          effectivePoint: raw,
          sourceState: LocationSourceState.liveGps,
          clearFallbackReason: true,
        ),
      );
      return;
    }
    _updateSnapshot(
      _snapshot.copyWith(
        effectivePoint: defaultNovokuznetskOrigin,
        sourceState: LocationSourceState.novokuznetskFallback,
        fallbackReason: 'Демо-геопозиция: центр Новокузнецка',
      ),
    );
    await refreshAndTrack(requestPermission: false);
  }

  void _updateSnapshot(LocationSnapshot next) {
    if (_disposed) return;
    _snapshot = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_positionSub?.cancel());
    super.dispose();
  }
}
