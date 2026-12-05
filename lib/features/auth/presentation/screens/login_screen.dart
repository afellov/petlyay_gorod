import 'package:flutter/gestures.dart'; // Обязательно импортируй это!
import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:walk_city/core/screens/main_screen.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/core/widgets/password_text_field.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_event.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_state.dart';
import 'package:walk_city/features/auth/presentation/screens/register_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:walk_city/features/auth/presentation/widgets/auth_title.dart';
import 'package:walk_city/features/auth/presentation/widgets/buttons/social_buttons_row.dart';
import 'package:walk_city/features/auth/presentation/widgets/or_divider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Созданы контроллеры для полей ввода
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Убиваем контроллеры, когда уходим с экрана
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          // если все в порядке - перекидываем в само приложение
          if (state is AuthSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const MainScreen(),
              ), // <--- ТЕПЕРЬ СЮДА!
            );
          }

          // Слушаем: Если Блок крикнул "ОШИБКА"
          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: colors.error,
              ),
            );
          }
        },
        child: Stack(
          children: [
            if (AppVisuals.of(context).dark)
              const AppPageBackground()
            else
              Positioned.fill(
                child: Image.asset(
                  'assets/images/backgrounds/light/main.png',
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(.15),
                ),
              ),

            SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 37.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 77),

                          // ЛОГО
                          const AuthTitle(
                            pinkText: 'гуляй',
                            blackText: 'Город',
                            fontSize: 43,
                          ),

                          const SizedBox(height: 38),

                          // ЗАГОЛОВОК
                          const Text(
                            "С ВОЗВРАЩЕНИЕМ!",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          Text(
                            "Войдите в свой аккаунт",
                            style: TextStyle(color: colors.onSurface),
                          ),

                          const SizedBox(height: 37),

                          // ПОЛЯ (Используем компонент)
                          CustomTextField(
                            hint: "Email или телефон",
                            icon: Icons.email_outlined,
                            controller: _emailController,
                          ),

                          const SizedBox(height: 18),

                          PasswordTextField(
                            hint: "Пароль",
                            prefixIcon: Icons.lock_outline,
                            controller: _passwordController,
                          ),

                          const SizedBox(height: 11),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => const ForgotPasswordScreen(),
                                ),
                              ),
                              style: TextButton.styleFrom(
                                // Убираем минимальный размер (те самые 48px)
                                minimumSize: Size.zero,

                                // Убираем внутренние отступы
                                padding: EdgeInsets.zero,

                                // Ужимаем зону нажатия
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                "Забыли пароль?",
                                style: TextStyle(
                                  color: colors.primary,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 25),

                          // SizedBox(height: 10),
                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              // ! позже переделать (возможно)
                              if (state is AuthLoading) {
                                // Показываем крутилку
                                return SizedBox(
                                  height: 60,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: colors.primary,
                                    ),
                                  ),
                                );
                              }

                              return AppButton(
                                height: 60,
                                fontSize: 20,

                                text: "ВОЙТИ",
                                onTap: () {
                                  final email = _emailController.text.trim();
                                  final password = _passwordController.text;

                                  // Проверяем на пустоту поля
                                  if (email.isEmpty ||
                                      password.trim().isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          "Пожалуйста, заполните все поля!",
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  // ПРОШЛИ ВСЕ ПРОВЕРКИ - КИДАЕМ КОНВЕРТ В BLOC!
                                  context.read<AuthBloc>().add(
                                    LoginEvent(
                                      email: email,
                                      password: password,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 19.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 19),

                          const OrDivider(text: "или войти через"),

                          const SizedBox(height: 20),

                          // СОЦСЕТИ (Используем компонент)
                          const SocialButtonsRow(),

                          const SizedBox(height: 8),

                          Text.rich(
                            key: const ValueKey('login-sign-up'),
                            TextSpan(
                              style: const TextStyle(fontSize: 16),
                              children: [
                                TextSpan(
                                  text: "Нет аккаунта? ",
                                  style: TextStyle(color: colors.onSurface),
                                ),
                                TextSpan(
                                  text: "Зарегистрироваться",
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),

                                  // Добавляем распознавание нажатия на текст:
                                  recognizer: TapGestureRecognizer()
                                    ..onTap = () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          Text.rich(
                            textAlign: TextAlign.center,
                            TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                color: colors.onSurfaceVariant,
                              ),
                              children: [
                                const TextSpan(
                                  text: "Продолжая, вы соглашаетесь с ",
                                ),

                                TextSpan(
                                  text:
                                      "Пользовательским соглашением Политикой конфиденциальности",
                                  style: TextStyle(color: colors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
