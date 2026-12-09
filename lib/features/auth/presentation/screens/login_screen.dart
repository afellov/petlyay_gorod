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
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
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
    final visuals = AppVisuals.of(context);
    final colors = Theme.of(context).colorScheme;
    final size = MediaQuery.sizeOf(context);
    final compact = size.width < 360 || size.height < 680;
    final hPad = compact ? 22.0 : 37.0;

    return Scaffold(
      backgroundColor: visuals.page,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const MainScreen(),
              ),
            );
          }

          if (state is AuthFailure) {
            showPinkAlert(context, message: state.message);
          }
        },
        child: Stack(
          children: [
            if (visuals.dark)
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
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: hPad),
                      child: Column(
                        children: [
                          SizedBox(height: compact ? 32 : 70),

                          const AuthTitle(
                            pinkText: 'гуляй',
                            blackText: 'Город',
                            fontSize: 43,
                          ),

                          SizedBox(height: compact ? 20 : 36),

                          Text(
                            "С ВОЗВРАЩЕНИЕМ!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'UNCAGE',
                              fontSize: compact ? 21 : 25,
                              fontWeight: FontWeight.w700,
                              color: visuals.heading,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Войдите в свой аккаунт",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Arial',
                              fontSize: 16,
                              color: visuals.body,
                            ),
                          ),

                          SizedBox(height: compact ? 22 : 34),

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
                                minimumSize: Size.zero,
                                padding: EdgeInsets.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                "Забыли пароль?",
                                style: TextStyle(
                                  color: visuals.accentText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          BlocBuilder<AuthBloc, AuthState>(
                            builder: (context, state) {
                              if (state is AuthLoading) {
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

                                  if (email.isEmpty ||
                                      password.trim().isEmpty) {
                                    showPinkAlert(
                                      context,
                                      message:
                                          "Пожалуйста, заполните все поля!",
                                    );
                                    return;
                                  }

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

                          const SizedBox(height: 18),

                          const SocialButtonsRow(),

                          const SizedBox(height: 16),

                          Text.rich(
                            key: const ValueKey('login-sign-up'),
                            textAlign: TextAlign.center,
                            TextSpan(
                              style: const TextStyle(fontSize: 16),
                              children: [
                                TextSpan(
                                  text: "Нет аккаунта? ",
                                  style: TextStyle(color: visuals.muted),
                                ),
                                TextSpan(
                                  text: "Зарегистрироваться",
                                  style: TextStyle(
                                    color: visuals.accentText,
                                    fontWeight: FontWeight.bold,
                                  ),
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

                          const SizedBox(height: 18),

                          Text.rich(
                            textAlign: TextAlign.center,
                            TextSpan(
                              style: TextStyle(
                                fontSize: 13,
                                color: visuals.muted,
                              ),
                              children: [
                                const TextSpan(
                                  text: "Продолжая, вы соглашаетесь с ",
                                ),
                                TextSpan(
                                  text:
                                      "Пользовательским соглашением и Политикой конфиденциальности",
                                  style: TextStyle(color: visuals.accentText),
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
