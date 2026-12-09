import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/screens/avatar_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/change_password_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/register_screen.dart';
import 'package:walk_city/features/comments/presentation/screens/comments_screen.dart';
import 'package:walk_city/features/events/presentation/screens/events_screen.dart';
import 'package:walk_city/features/home/presentation/screens/home_screen.dart';
import 'package:walk_city/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_page_second.dart';
import 'package:walk_city/features/onboarding/presentation/widgets/onboarding_page_third.dart';
import 'package:walk_city/features/profile/presentation/screens/rating_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/support_chat_screen.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_action_buttons.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_avatar_header.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_stats_card.dart';
import 'package:walk_city/features/profile/presentation/widgets/rating_widgets.dart';
import 'package:walk_city/features/qr/presentation/screens/qr_code_screen.dart';
import 'package:walk_city/features/shop/presentation/screens/shop_screen.dart';
import 'package:walk_city/features/tasks/presentation/screens/tasks_screen.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    await PbClient.init();
  });

  for (final size in [
    const Size(320, 568),
    const Size(375, 812),
    const Size(407, 904),
    const Size(440, 956),
    const Size(1280, 720),
  ]) {
    for (final brightness in [Brightness.light, Brightness.dark]) {
      testWidgets('all screens fit $size $brightness', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final theme =
            brightness == Brightness.dark ? AppTheme.dark : AppTheme.light;

        Future<void> pumpScreen(Widget child) async {
          await tester.pumpWidget(
            BlocProvider(
              key: UniqueKey(),
              create: (_) => AuthBloc(AuthRepository()),
              child: MaterialApp(theme: theme, home: child),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        await pumpScreen(const OnboardingScreen());
        await pumpScreen(const Scaffold(body: OnboardingPageSecond()));
        await pumpScreen(const Scaffold(body: OnboardingPageThird()));
        await pumpScreen(const LoginScreen());
        await pumpScreen(const RegisterScreen());
        await pumpScreen(const AvatarScreen());
        await pumpScreen(const ForgotPasswordScreen());
        await pumpScreen(const ChangePasswordScreen());
        await pumpScreen(const HomeScreen());
        await pumpScreen(EventsScreen(onBack: () {}, onOpenMap: () {}));
        await pumpScreen(CommentsScreen(onBack: () {}));
        await pumpScreen(const TasksScreen());
        await tester.tap(find.text('Миссии'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await pumpScreen(const ShopScreen());
        await tester.tap(find.text('Мерч'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        await pumpScreen(const QrCodeScreen());
        await pumpScreen(const SupportChatScreen());
        await pumpScreen(RatingScreen(onBack: () {}));
        await pumpScreen(
          Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const ProfileAvatarHeader(name: 'Name', username: 'user'),
                  const SizedBox(height: 12),
                  ProfileActionButtons(
                    onEditPhoto: () {},
                    onEditData: () {},
                    onQr: () {},
                    onSupport: () {},
                  ),
                  const SizedBox(height: 12),
                  const ProfileStatsCard(tasksCompleted: 140, kmPassed: 350),
                  const SizedBox(height: 12),
                  const RatingPreview(),
                ],
              ),
            ),
          ),
        );
        await pumpScreen(
          Scaffold(
            bottomNavigationBar: CustomBottomNavBar(
              currentIndex: 3,
              onTap: (_) {},
            ),
          ),
        );
      });
    }
  }

  testWidgets('bottom nav enforces 16px side margins, 408px max width, and 18px bottom inset gap', (
    tester,
  ) async {
    Future<void> verifyForSize(Size size, EdgeInsets padding) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.padding = FakeViewPadding(
        bottom: padding.bottom,
        top: padding.top,
      );
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPadding);

      var selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              extendBody: true,
              body: const SizedBox.expand(),
              bottomNavigationBar: CustomBottomNavBar(
                currentIndex: selected,
                onTap: (i) => setState(() => selected = i),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final pillBox = tester.getRect(
        find.descendant(
          of: find.byType(CustomBottomNavBar),
          matching: find.byType(LayoutBuilder).last,
        ),
      );
      expect(pillBox.height, closeTo(64.0, 0.1));
      expect(pillBox.width, lessThanOrEqualTo(408.0 + 0.1));
      if (size.width <= 440) {
        expect(pillBox.left, closeTo(16.0, 0.1));
        expect(size.width - pillBox.right, closeTo(16.0, 0.1));
      } else {
        expect(pillBox.width, closeTo(408.0, 0.1));
      }
      expect(size.height - pillBox.bottom, closeTo(padding.bottom + 18.0, 0.1));

      await tester.tap(find.text('Профиль'));
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await verifyForSize(const Size(440, 956), const EdgeInsets.only(bottom: 34));
    await verifyForSize(const Size(1280, 720), EdgeInsets.zero);
  });

  testWidgets('FluidTabStack preserves tab state across switches and SmoothExpandSwitcher animates cleanly', (
    tester,
  ) async {
    var activeTab = 0;
    var initCount = 0;
    var expanded = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: FluidTabStack(
              index: activeTab,
              children: [
                _CounterProbe(
                  onInit: () => initCount++,
                  child: Column(
                    children: [
                      TextButton(
                        onPressed: () => setState(() => expanded = !expanded),
                        child: const Text('ToggleExpand'),
                      ),
                      SmoothExpandSwitcher(
                        expanded: expanded,
                        collapsedChild: const SizedBox(
                          height: 40,
                          child: Text('Collapsed'),
                        ),
                        expandedChild: const SizedBox(
                          height: 120,
                          child: Text('Expanded'),
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton(
                  onPressed: () => setState(() => activeTab = 0),
                  child: const Text('BackTab0'),
                ),
              ],
            ),
            bottomNavigationBar: TextButton(
              onPressed: () => setState(() => activeTab = 1),
              child: const Text('GoTab1'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(initCount, 1);

    await tester.tap(find.text('ToggleExpand'));
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pumpAndSettle();
    expect(find.text('Expanded'), findsOneWidget);

    await tester.tap(find.text('GoTab1'));
    await tester.pumpAndSettle();
    expect(initCount, 1);

    await tester.tap(find.text('BackTab0'));
    await tester.pumpAndSettle();
    expect(initCount, 1);
  });

  testWidgets('AppResponsive scales Figma 440x956 proportionally with min/max bounds', (
    tester,
  ) async {
    Future<AppResponsive> readFor(Size size) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      late AppResponsive captured;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              captured = AppResponsive(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      return captured;
    }

    final figma = await readFor(const Size(440, 956));
    expect(figma.scale, closeTo(1.0, 0.001));
    expect(figma.textScale, closeTo(1.0, 0.001));

    final phone = await readFor(const Size(407, 904));
    expect(phone.widthScale, closeTo(407 / 440, 0.001));
    expect(phone.scale, closeTo(407 / 440, 0.001));
    expect(phone.f(22, min: 17, max: 26), closeTo(22 * (407 / 440), 0.01));

    final tiny = await readFor(const Size(320, 568));
    expect(tiny.scale, AppResponsive.minLayoutScale);
    expect(tiny.textScale, AppResponsive.minTextScale);
    expect(tiny.f(8, min: 7.5, max: 10.5), 7.5);
    expect(tiny.y(64, min: 56, max: 72), 56.0);

    final bigPhone = await readFor(const Size(540, 1200));
    expect(bigPhone.scale, AppResponsive.maxLayoutScale);
    expect(bigPhone.textScale, AppResponsive.maxTextScale);
    expect(bigPhone.f(22, min: 17, max: 26), closeTo(22 * AppResponsive.maxTextScale, 0.01));
  });
}

class _CounterProbe extends StatefulWidget {
  const _CounterProbe({required this.onInit, required this.child});

  final VoidCallback onInit;
  final Widget child;

  @override
  State<_CounterProbe> createState() => _CounterProbeState();
}

class _CounterProbeState extends State<_CounterProbe> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
