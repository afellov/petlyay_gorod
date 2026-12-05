import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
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
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: ProfileActionButtons(
                onEditPhoto: () {},
                onEditData: () {},
                onQr: () {},
                onSupport: () {},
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
}
