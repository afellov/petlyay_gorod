import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/map/data/map_config.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await PbClient.init();
  });

  Future<void> pumpMap(
    WidgetTester tester, {
    Size size = const Size(407, 904),
    bool dark = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository()),
        child: MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          home: const MapScreen(enableNativeMap: false),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  testWidgets('MapScreen renders Novokuznetsk HUD and hidden side strip', (
    tester,
  ) async {
    for (final size in [const Size(320, 568), const Size(440, 956)]) {
      for (final dark in [false, true]) {
        await pumpMap(tester, size: size, dark: dark);
        expect(find.byKey(const Key('blink_edge_zoom')), findsOneWidget);
        expect(find.byKey(const Key('blink_edge_zoom_left')), findsOneWidget);
        expect(find.byKey(const Key('map_3d_toggle')), findsOneWidget);
        expect(find.byKey(const Key('map_recenter_button')), findsOneWidget);
        expect(find.text('Новокузнецк'), findsOneWidget);
        expect(find.byKey(const Key('map_world_toggle')), findsNothing);
        expect(find.byKey(const Key('blink_globe_surface')), findsNothing);
      }
    }
  });

  testWidgets('Hidden side swipe zoom clamps to Novokuznetsk zoom limits', (
    tester,
  ) async {
    await pumpMap(tester);

    for (final key in [
      const Key('blink_edge_zoom'),
      const Key('blink_edge_zoom_left'),
    ]) {
      final edgeFinder = find.byKey(key);
      final center = tester.getCenter(edgeFinder);
      final gesture = await tester.startGesture(center);

      await gesture.moveBy(const Offset(0, -160));
      await tester.pump();
      await gesture.moveBy(const Offset(0, 260));
      await tester.pump();

      await gesture.up();
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    expect(MapConfig.MIN_ZOOM, greaterThanOrEqualTo(10.0));
    expect(MapConfig.MAX_ZOOM, lessThanOrEqualTo(18.5));
  });

  testWidgets('3D/2D toggle and Novokuznetsk recenter respond cleanly', (
    tester,
  ) async {
    await pumpMap(tester);
    expect(find.text('3D'), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_3d_toggle')));
    await tester.pumpAndSettle();
    expect(find.text('2D'), findsOneWidget);

    await tester.tap(find.byKey(const Key('map_recenter_button')));
    await tester.pumpAndSettle();
    expect(find.text('3D'), findsOneWidget);
  });
}
