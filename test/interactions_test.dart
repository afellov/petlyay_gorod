import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_theme.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/screens/change_password_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/register_screen.dart';
import 'package:walk_city/features/auth/presentation/widgets/custom_checkbox.dart';

void main() {
  setUpAll(() => PbClient.init(previewMode: true));

  Widget wrapAuth(Widget child, {bool dark = false, Size size = const Size(440, 956)}) {
    return BlocProvider<AuthBloc>(
      create: (_) => AuthBloc(AuthRepository()),
      child: MaterialApp(
        theme: dark ? AppTheme.dark : AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(size: size),
          child: child,
        ),
      ),
    );
  }

  testWidgets('LoginScreen shows error dialog and highlights empty fields', (tester) async {
    await tester.pumpWidget(wrapAuth(const LoginScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ВОЙТИ'));
    await tester.pumpAndSettle();

    expect(find.text('Неправильно указан Логин или Пароль'), findsOneWidget);
    expect(find.text('Понятно'), findsOneWidget);

    await tester.tap(find.text('Понятно'));
    await tester.pumpAndSettle();
    expect(find.text('Неправильно указан Логин или Пароль'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('RegisterScreen validates password length with top banner and checkbox toggle', (tester) async {
    await tester.pumpWidget(wrapAuth(const RegisterScreen(), dark: true));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'Alex');
    await tester.enterText(find.byType(TextFormField).at(1), 'alex@mail.ru');
    await tester.enterText(find.byType(TextFormField).at(2), '12345');
    await tester.enterText(find.byType(TextFormField).at(3), '12345');
    await tester.tap(find.byType(CustomCheckbox));
    await tester.pumpAndSettle();

    await tester.tap(find.text('ЗАРЕГИСТРИРОВАТЬСЯ'));
    await tester.pumpAndSettle();

    expect(
      find.text('Пароль: минимум 8 символов, включая буквы и цифры'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ChangePasswordScreen shows verification pill, code field, tooltip, and validation', (tester) async {
    for (final dark in [false, true]) {
      await tester.pumpWidget(
        MaterialApp(
          theme: dark ? AppTheme.dark : AppTheme.light,
          home: ChangePasswordScreen(onBack: () {}),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Требуется подтверждение почты или номера'), findsOneWidget);
      expect(find.text('Подтверждение'), findsOneWidget);
      expect(find.text('Введите код'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('Код из письма или последние 4 цифры звонящего номера'),
        findsOneWidget,
      );

      await tester.tap(find.byIcon(Icons.info_outline_rounded));
      await tester.pumpAndSettle();
      expect(
        find.text('Код из письма или последние 4 цифры звонящего номера'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
