import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/core/widgets/password_text_field.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_event.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_state.dart';
import 'package:walk_city/features/auth/presentation/screens/avatar_screen.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
import 'package:walk_city/features/auth/presentation/widgets/auth_title.dart';
import 'package:walk_city/features/auth/presentation/widgets/buttons/social_buttons_row.dart';
import 'package:walk_city/features/auth/presentation/widgets/custom_checkbox.dart';
import 'package:walk_city/features/auth/presentation/widgets/or_divider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _isChecked = false;

  // Созданы контроллеры для полей ввода
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  // Убиваем контроллеры, когда уходим с экрана (как делали с PageController)
  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _passwordConfirmController.dispose();
    super.dispose();
  }

  void _submitRegistration(BuildContext context) {
    if (!_isChecked) {
      showPinkAlert(context, message: 'Сначала примите условия соглашения.');
      return;
    }

    final name = _nameController.text.trim();
    final identity = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _passwordConfirmController.text;
    if (name.isEmpty ||
        identity.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      showPinkAlert(context, message: 'Заполните все поля.');
      return;
    }

    final isEmail = identity.contains('@');
    final isValidEmail = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(identity);
    final phoneDigits = identity.replaceAll(RegExp(r'\D'), '');
    final isValidPhone = phoneDigits.length >= 10 && phoneDigits.length <= 15;
    if ((isEmail && !isValidEmail) || (!isEmail && !isValidPhone)) {
      showPinkAlert(
        context,
        message: 'Введите корректный email или номер телефона.',
      );
      return;
    }
    if (password != confirmPassword) {
      showPinkAlert(context, message: 'Пароли не совпадают.');
      return;
    }
    if (password.length < 8) {
      showPinkAlert(
        context,
        message: 'Пароль должен содержать не менее 8 символов.',
      );
      return;
    }

    context.read<AuthBloc>().add(
      RegisterEvent(name: name, email: identity, password: password),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final colors = Theme.of(context).colorScheme;
    final compact = MediaQuery.sizeOf(context).width < 360;
    final hPad = compact ? 22.0 : 37.0;

    return Scaffold(
      backgroundColor: visuals.page,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AvatarScreen()),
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
              Positioned(
                child: Image.asset(
                  'assets/images/auth/bg_top.png',
                  fit: BoxFit.cover,
                  opacity: const AlwaysStoppedAnimation(.3),
                ),
              ),

            SafeArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
                child: Column(
                  children: [
                    const SizedBox(height: 27),

                    const AuthTitle(
                      pinkText: "",
                      blackText: "создай аккаунт",
                      isAllBlack: true,
                      fontSize: 28,
                    ),

                    const SizedBox(height: 6),

                    Text(
                      "и начинай исследовать!",
                      style: TextStyle(fontSize: 16, color: visuals.body),
                    ),
                    const SizedBox(height: 26),

                    CustomTextField(
                      hint: "Имя",
                      icon: Icons.person_outline,
                      controller: _nameController,
                    ),

                    const SizedBox(height: 18),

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

                    const SizedBox(height: 18),

                    PasswordTextField(
                      hint: "Повторите пароль",
                      prefixIcon: Icons.lock_outline,
                      controller: _passwordConfirmController,
                    ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        CustomCheckbox(
                          value: _isChecked,
                          onChanged: (newValue) =>
                              setState(() => _isChecked = newValue),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _isChecked = !_isChecked),
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: visuals.muted,
                                  fontSize: 14,
                                ),
                                children: [
                                  const TextSpan(
                                    text: 'Я принимаю условия\n',
                                  ),
                                  TextSpan(
                                    text: 'пользовательского соглашения',
                                    style: TextStyle(color: visuals.accentText),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 28),

                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) => state is AuthLoading
                          ? SizedBox(
                              height: 60,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: colors.primary,
                                ),
                              ),
                            )
                          : AppButton(
                              height: 60,
                              fontSize: compact ? 15 : 17,
                              text: 'ЗАРЕГИСТРИРОВАТЬСЯ',
                              onTap: () => _submitRegistration(context),
                            ),
                    ),

                    const SizedBox(height: 28),

                    const OrDivider(text: "или зарегистрироваться через"),
                    const SizedBox(height: 12),

                    const SocialButtonsRow(),
                    const SizedBox(height: 18),

                    Text.rich(
                      textAlign: TextAlign.center,
                      TextSpan(
                        style: TextStyle(
                          fontSize: 15,
                          color: visuals.muted,
                        ),
                        children: [
                          const TextSpan(text: "Уже есть аккаунт? "),
                          TextSpan(
                            text: "Войти",
                            style: TextStyle(
                              color: visuals.accentText,
                              fontWeight: FontWeight.bold,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () {
                                Navigator.of(context).pop();
                              },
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
