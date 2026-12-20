import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/features/shop/presentation/screens/shop_screen.dart';

void main() {
  Future<void> pumpShop(
    WidgetTester tester, {
    required Size size,
    required Brightness brightness,
    VoidCallback? onOpenMap,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
        home: ShopScreen(
          key: ValueKey('$size-$brightness'),
          onOpenMap: onOpenMap,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ShopScreen renders without overflow across sizes and themes', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final size in const [
      Size(320, 568),
      Size(440, 956),
      Size(1280, 720),
    ]) {
      for (final brightness in const [Brightness.light, Brightness.dark]) {
        await pumpShop(tester, size: size, brightness: brightness);
        expect(tester.takeException(), isNull);
        expect(find.text('МАГАЗИН'), findsOneWidget);
        expect(find.text('Начать маршрут'), findsNWidgets(2));

        await tester.tap(find.text('Мерч'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('Обменять баллы'), findsNWidgets(2));
      }
    }
  });

  testWidgets('ShopScreen actions: start route, select size, redeem merch', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var openedMap = 0;
    await pumpShop(
      tester,
      size: const Size(440, 956),
      brightness: Brightness.light,
      onOpenMap: () => openedMap++,
    );

    await tester.tap(find.text('Начать маршрут').first);
    await tester.pump();
    expect(openedMap, 1);

    await tester.tap(find.text('Мерч'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('XL').first);
    await tester.pump();

    await tester.tap(find.text('Обменять баллы').first);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Вы обменяли 450 баллов на «Худи'),
      findsOneWidget,
    );
  });
}
