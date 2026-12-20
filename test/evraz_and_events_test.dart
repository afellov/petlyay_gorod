import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/evraz/evraz_data.dart';
import 'package:walk_city/features/evraz/presentation/widgets/evraz_widgets.dart';
import 'package:walk_city/features/map/presentation/screens/map_screen.dart';
import 'package:walk_city/features/tasks/presentation/screens/tasks_screen.dart';

Widget _wrap(Widget child, {Size size = const Size(440, 956), bool dark = false}) {
  return MaterialApp(
    theme: dark ? AppTheme.dark : AppTheme.light,
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: child,
    ),
  );
}

void main() {
  setUpAll(() => PbClient.init(previewMode: true));
  testWidgets('EventsScreen renders, filters, expands, and adapts to landscape', (tester) async {
    tester.view.physicalSize = const Size(407, 904);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      _wrap(
        EventsScreen(onBack: () {}, onOpenMap: () {}),
        size: const Size(407, 904),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('АФИША'), findsOneWidget);
    expect(find.text('История Сибири в деталях').hitTestable(), findsWidgets);
    expect(find.text('Начать маршрут').hitTestable(), findsNothing);

    // Tap first card to expand
    await tester.tap(find.text('История Сибири в деталях').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('Начать маршрут').hitTestable(), findsOneWidget);

    // Landscape 2-column check without exceptions
    tester.view.physicalSize = const Size(915, 412);
    await tester.pumpWidget(
      _wrap(
        EventsScreen(onBack: () {}, onOpenMap: () {}),
        size: const Size(915, 412),
        dark: true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('АФИША'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TasksScreen renders featured EVRAZ card and fires onOpenEvraz', (tester) async {
    var evrazStarted = false;
    await tester.pumpWidget(
      _wrap(
        TasksScreen(
          onOpenMap: () {},
          onOpenEvraz: () => evrazStarted = true,
          onOpenShop: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Металлургический код'), findsOneWidget);
    expect(find.text('+100 XP'), findsWidgets);
    expect(find.text('+150 Б.'), findsWidgets);

    await tester.tap(find.text('Начать маршрут').first);
    await tester.pump();
    expect(evrazStarted, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('EVRAZ route sheet transitions across preview, active, paused, and spot states', (tester) async {
    var active = false;
    var paused = false;
    var points = 3;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => _wrap(
          Scaffold(
            body: Column(
              children: [
                EvrazSpotDetailCard(
                  waypoint: evrazWaypoints.first,
                  routeActive: active,
                  onClose: () {},
                ),
                const Spacer(),
                EvrazRouteSheet(
                  routeActive: active,
                  routePaused: paused,
                  completedPoints: points,
                  favorite: false,
                  onToggleFavorite: () {},
                  onShare: () {},
                  onClose: () {},
                  onMinimize: () {},
                  onStartOrResume: () => setState(() {
                    active = true;
                    paused = false;
                  }),
                  onStop: () => setState(() {
                    active = false;
                    paused = true;
                  }),
                  onCheckPoint: () => setState(() => points++),
                ),
                const EvrazSleepingPhoenixDock(onExpand: _noop),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Сад Металлургов'), findsOneWidget);
    expect(find.text('1 км'), findsOneWidget);

    await tester.tap(find.text('Начать маршрут'));
    await tester.pumpAndSettle();
    expect(find.text('Пройдено 3/5 точек'), findsOneWidget);
    expect(find.text('60%'), findsOneWidget);

    await tester.tap(find.text('Отметить точку'));
    await tester.pumpAndSettle();
    expect(find.text('Пройдено 4/5 точек'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);

    await tester.tap(find.text('Остановить'));
    await tester.pumpAndSettle();
    expect(find.text('Продолжить'), findsOneWidget);
  });

  testWidgets('MapScreen activates EVRAZ mode when launch trigger fires', (tester) async {
    final trigger = ValueNotifier<int>(0);
    addTearDown(trigger.dispose);

    await tester.pumpWidget(
      _wrap(
        MapScreen(
          active: true,
          enableNativeMap: false,
          evrazLaunchTrigger: trigger,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default map state: standing phoenix marker is visible, sleeping dock is not.
    expect(find.byType(EvrazPhoenixMapPin), findsOneWidget);
    expect(find.byType(EvrazSleepingPhoenixDock), findsNothing);

    trigger.value++;
    await tester.pumpAndSettle();
    expect(find.text('Металлургический код'), findsOneWidget);
    expect(find.text('1 км'), findsOneWidget);
    expect(find.byType(EvrazPhoenixMapPin), findsNothing);

    // Start EVRAZ route -> active card appears
    await tester.tap(find.text('Начать маршрут'));
    await tester.pumpAndSettle();
    expect(find.text('Пройдено 3/5 точек'), findsOneWidget);

    // Minimize active route -> sleeping phoenix appears, standing phoenix stays gone
    await tester.tap(find.byIcon(Icons.keyboard_arrow_down));
    await tester.pumpAndSettle();
    expect(find.byType(EvrazSleepingPhoenixDock), findsOneWidget);
    expect(find.byType(EvrazPhoenixMapPin), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

void _noop() {}
