import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/auth/presentation/screens/change_password_screen.dart';
import 'package:walk_city/features/comments/presentation/screens/comments_screen.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/favorites_gallery_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_edit_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/rating_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/support_chat_screen.dart';
import 'package:walk_city/features/qr/presentation/screens/qr_code_screen.dart';

void main() {
  setUpAll(() => PbClient.init(previewMode: true));

  Future<void> pumpProfile(
    WidgetTester tester, {
    required Size size,
    required Brightness brightness,
    VoidCallback? onShowRating,
    VoidCallback? onEditData,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
        home: ProfileScreen(
          key: ValueKey('$size-$brightness'),
          onShowRating: onShowRating,
          onEditData: onEditData,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ProfileScreen renders without overflow across sizes and themes', (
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
        await pumpProfile(tester, size: size, brightness: brightness);
        expect(tester.takeException(), isNull);
        expect(find.text('ПРОФИЛЬ'), findsOneWidget);
        expect(find.text('NAME'), findsOneWidget);
        expect(find.text('Мои понравившиеся'), findsOneWidget);
        expect(find.text('Смотреть весь рейтинг'), findsOneWidget);
      }
    }
  });

  testWidgets('ProfileScreen callbacks work', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var ratingTapped = 0;
    var editTapped = 0;
    await pumpProfile(
      tester,
      size: const Size(440, 956),
      brightness: Brightness.light,
      onShowRating: () => ratingTapped++,
      onEditData: () => editTapped++,
    );

    await tester.tap(find.text('Изменить данные'));
    await tester.pump();
    expect(editTapped, 1);

    await tester.tap(find.text('Смотреть весь рейтинг'));
    await tester.pump();
    expect(ratingTapped, 1);
  });

  testWidgets('RatingScreen, QrCodeScreen, FavoritesGalleryScreen render cleanly', (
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
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        final theme = brightness == Brightness.dark
            ? AppTheme.dark
            : AppTheme.light;

        await tester.pumpWidget(
          MaterialApp(theme: theme, home: RatingScreen(onBack: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('РЕЙТИНГ'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(theme: theme, home: QrCodeScreen(onBack: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('QR-КОД'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(theme: theme, home: FavoritesGalleryScreen(onBack: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('ПОНРАВИВШЕЕСЯ'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(theme: theme, home: CommentsScreen(onBack: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('КОММЕНТАРИИ'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: ProfileEditScreen(onBack: () {}, onLogout: () {}),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('ДАННЫЕ'), findsOneWidget);
        expect(find.text('Изменить пароль'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(theme: theme, home: ChangePasswordScreen(onBack: () {})),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('ИЗМЕНИТЬ ПАРОЛЬ'), findsOneWidget);
        expect(find.text('СОХРАНИТЬ'), findsOneWidget);
      }
    }
  });

  testWidgets('Landscape phone layout & draggable nav dock work cleanly', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    CustomBottomNavBar.dockOnRightNotifier.value = true;

    tester.view.physicalSize = const Size(904, 406);
    tester.view.devicePixelRatio = 1.0;

    for (final brightness in const [Brightness.light, Brightness.dark]) {
      final theme = brightness == Brightness.dark
          ? AppTheme.dark
          : AppTheme.light;

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            extendBody: true,
            body: Stack(
              fit: StackFit.expand,
              children: [
                RatingScreen(key: ValueKey(brightness), onBack: () {}),
                Positioned(
                  top: 50,
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: CustomBottomNavBar(
                    currentIndex: 4,
                    onTap: (_) {},
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('РЕЙТИНГ'), findsOneWidget);

      // В landscape при старте плашка 35 (ВЫ) скрыта, пока пользователь не проскроллит к местам.
      AnimatedOpacity findOpacity() => tester.widget<AnimatedOpacity>(
        find.byKey(const ValueKey('rating_floating_user_row')),
      );
      expect(findOpacity().opacity, 0.0);

      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -180),
      );
      await tester.pumpAndSettle();
      expect(findOpacity().opacity, 1.0);
    }

    // Проверка переключения вертикальной менюшки влево и вправо за верхнюю дугу.
    await tester.tap(find.byKey(const ValueKey('nav_dock_handle')));
    await tester.pumpAndSettle();
    expect(CustomBottomNavBar.dockOnRightNotifier.value, isFalse);

    await tester.tap(find.byKey(const ValueKey('nav_dock_handle')));
    await tester.pumpAndSettle();
    expect(CustomBottomNavBar.dockOnRightNotifier.value, isTrue);

    // Проверка ProfileScreen в landscape (продолжение лапок и без overflow).
    await pumpProfile(
      tester,
      size: const Size(904, 406),
      brightness: Brightness.dark,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ПРОФИЛЬ'), findsOneWidget);
  });

  testWidgets('FluidScrollBehavior elastic scroll stretch works without cat/wave', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MaterialApp(
        scrollBehavior: const FluidScrollBehavior(),
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              height: 1200,
              child: const Center(child: Text('Scroll Content')),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Натяжение вниз у верхней границы -> эластичное растяжение содержимого без кота/волны.
    final gesture = await tester.startGesture(const Offset(220, 250));
    await gesture.moveBy(const Offset(0, 140));
    await tester.pump();
    expect(find.byType(CatWaveOverscrollShell), findsOneWidget);
    expect(find.byType(Image), findsNothing);

    await gesture.up();
    await tester.pumpAndSettle(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('EventsScreen, SupportScreen & CommentsScreen incremental replies work cleanly', (
    tester,
  ) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1.0;

    // 1. Афиша: проверка большого списка и скролл-сворачивания поиска к стрелке.
    for (final brightness in const [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
          home: EventsScreen(
            key: ValueKey('events_$brightness'),
            onBack: () {},
            onOpenMap: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('АФИША'), findsOneWidget);

      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, -240),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    // 2. Поддержка: светлая/тёмная тема и отправка сообщения.
    for (final brightness in const [Brightness.light, Brightness.dark]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: brightness == Brightness.dark ? AppTheme.dark : AppTheme.light,
          home: SupportScreen(key: ValueKey('support_$brightness'), onBack: () {}),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('отвечаем в течении 24 часов'), findsOneWidget);
    }
    await tester.enterText(find.byType(TextField), 'Тестовое обращение');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Тестовое обращение'), findsOneWidget);

    // 3. Комментарии: кнопка "Посмотреть 4 ответа" открывает сначала 2, потом ещё 2.
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: CommentsScreen(onBack: () {}),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    final openFour = find.text('Посмотреть 4 ответа');
    expect(openFour, findsOneWidget);
    await tester.ensureVisible(openFour);
    await tester.tap(openFour);
    await tester.pumpAndSettle();

    expect(
      find.textContaining('смотровой площадки ближе к 8 вечера'),
      findsOneWidget,
    );
    expect(find.textContaining('термос'), findsNothing);
    expect(find.text('Посмотреть ещё 2 ответа'), findsOneWidget);

    await tester.ensureVisible(find.text('Посмотреть ещё 2 ответа'));
    await tester.tap(find.text('Посмотреть ещё 2 ответа'));
    await tester.pumpAndSettle();

    expect(find.textContaining('термос'), findsOneWidget);
    expect(find.text('Посмотреть ещё 2 ответа'), findsNothing);
  });
}
