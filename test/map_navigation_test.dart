import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre/maplibre.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk_city/core/location/user_location_service.dart';
import 'package:walk_city/core/state/app_progress_controller.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/features/map/data/map_spots.dart';
import 'package:walk_city/features/map/data/walking_route_service.dart';
import 'package:walk_city/features/map/presentation/controllers/map_route_controller.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await AppProgressController.instance.init();
  });

  group('UserLocationService & WalkingRouteService', () {
    test('calculates city bounds, distances, and simulation overrides', () async {
      final service = UserLocationService();
      expect(
        UserLocationService.isInsideCityBounds(
          const Geographic(lon: 87.1216, lat: 53.7596),
        ),
        isTrue,
      );
      expect(
        UserLocationService.isInsideCityBounds(
          const Geographic(lon: 37.6173, lat: 55.7558),
        ),
        isFalse,
      );
      expect(UserLocationService.formatDistance(453), '450 м');
      expect(UserLocationService.formatDistance(1840), '1.8 км');

      await service.refreshAndTrack();
      expect(service.snapshot.isFallback, isTrue);

      const custom = Geographic(lon: 87.1300, lat: 53.7580);
      service.setSimulatedPoint(custom, headingDegrees: 45);
      expect(service.snapshot.isSimulated, isTrue);
      expect(service.snapshot.effectivePoint, custom);
      expect(service.snapshot.headingDegrees, 45);

      await service.clearSimulation();
      expect(service.snapshot.isSimulated, isFalse);
      service.dispose();
    });

    test('builds walking route and splits completed vs remaining path', () async {
      final routeService = WalkingRouteService();
      const start = Geographic(lon: 87.1216, lat: 53.7596);
      const mid = Geographic(lon: 87.1292, lat: 53.7571);
      const end = Geographic(lon: 87.1361, lat: 53.7575);

      final route = await routeService.buildRoute(
        routeId: 'steel_city',
        destinationTitle: 'Стальной характер города',
        waypoints: const [start, mid, end],
      );

      expect(route.coordinates.length, greaterThan(6));
      expect(route.steps, isNotEmpty);
      expect(route.distanceMeters, greaterThan(500));
      expect(route.estimatedMinutes, greaterThanOrEqualTo(5));

      final splitMid = WalkingRouteService.evaluateProgress(
        route: route,
        userPoint: route.coordinates[route.coordinates.length ~/ 2],
      );
      expect(splitMid.completedCoordinates.length, greaterThan(2));
      expect(splitMid.remainingCoordinates.length, greaterThan(2));
      expect(splitMid.progressFraction, inInclusiveRange(0.1, 0.95));
      expect(splitMid.arrivedAtTarget, isFalse);

      final splitEnd = WalkingRouteService.evaluateProgress(
        route: route,
        userPoint: end,
      );
      expect(splitEnd.arrivedAtTarget, isTrue);
      routeService.dispose();
    });
  });

  testWidgets('MapScreen connects cross-tab target, live route HUD, and checkpoint completion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final startXp = AppProgressController.instance.xp;
    final startPoints = AppProgressController.instance.points;
    final controller = MapRouteController();
    addTearDown(controller.dispose);

    AppProgressController.instance.requestOpenSpotOnMap(
      'surf',
      autoStartRoute: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MapScreen(
          enableNativeMap: false,
          routeController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('route_navigation_banner')), findsOneWidget);
    expect(find.byKey(const Key('walk_simulation_toggle')), findsOneWidget);
    expect(find.text('Surf Coffee'), findsOneWidget);
    expect(controller.activeRoute, isNotNull);

    await tester.tap(find.text('Завершить'));
    await tester.pumpAndSettle();

    final surf = findMapSpotById('surf');
    expect(AppProgressController.instance.xp, startXp + surf.xpValue);
    expect(AppProgressController.instance.points, startPoints + surf.pointsValue);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map_location_button')), findsOneWidget);
  });
}
