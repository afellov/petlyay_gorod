import 'package:flutter/material.dart';
import 'package:maplibre/maplibre.dart';
import 'package:walk_city/core/location/user_location_service.dart';

enum ManeuverType {
  depart,
  straight,
  slightRight,
  right,
  sharpRight,
  slightLeft,
  left,
  sharpLeft,
  uturn,
  arrive,
}

class RouteStep {
  const RouteStep({
    required this.instruction,
    required this.streetName,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.maneuver,
    required this.location,
  });

  final String instruction;
  final String streetName;
  final double distanceMeters;
  final int durationSeconds;
  final ManeuverType maneuver;
  final Geographic location;

  IconData get icon {
    switch (maneuver) {
      case ManeuverType.depart:
        return Icons.directions_walk_rounded;
      case ManeuverType.straight:
        return Icons.arrow_upward_rounded;
      case ManeuverType.slightRight:
        return Icons.turn_slight_right_rounded;
      case ManeuverType.right:
        return Icons.turn_right_rounded;
      case ManeuverType.sharpRight:
        return Icons.turn_sharp_right_rounded;
      case ManeuverType.slightLeft:
        return Icons.turn_slight_left_rounded;
      case ManeuverType.left:
        return Icons.turn_left_rounded;
      case ManeuverType.sharpLeft:
        return Icons.turn_sharp_left_rounded;
      case ManeuverType.uturn:
        return Icons.u_turn_left_rounded;
      case ManeuverType.arrive:
        return Icons.flag_rounded;
    }
  }
}

class WalkingRoute {
  const WalkingRoute({
    required this.routeId,
    required this.destinationTitle,
    required this.coordinates,
    required this.waypoints,
    required this.distanceMeters,
    required this.durationSeconds,
    required this.steps,
    required this.fromStreetNetwork,
  });

  final String routeId;
  final String destinationTitle;
  final List<Geographic> coordinates;
  final List<Geographic> waypoints;
  final double distanceMeters;
  final int durationSeconds;
  final List<RouteStep> steps;
  final bool fromStreetNetwork;

  int get estimatedMinutes => (durationSeconds / 60).ceil().clamp(1, 999);

  String get formattedDistance =>
      UserLocationService.formatDistance(distanceMeters);

  String get formattedDuration {
    final mins = estimatedMinutes;
    if (mins < 60) return '$mins мин';
    final h = mins ~/ 60;
    final rem = mins % 60;
    return rem == 0 ? '$h ч' : '$h ч $rem мин';
  }
}

class RouteSplitProgress {
  const RouteSplitProgress({
    required this.completedCoordinates,
    required this.remainingCoordinates,
    required this.remainingMeters,
    required this.remainingSeconds,
    required this.progressFraction,
    required this.activeStep,
    required this.distanceToNextStepMeters,
    required this.arrivedAtTarget,
  });

  final List<Geographic> completedCoordinates;
  final List<Geographic> remainingCoordinates;
  final double remainingMeters;
  final int remainingSeconds;
  final double progressFraction;
  final RouteStep? activeStep;
  final double distanceToNextStepMeters;
  final bool arrivedAtTarget;
}
