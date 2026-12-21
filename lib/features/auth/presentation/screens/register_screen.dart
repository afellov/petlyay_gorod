import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/core/widgets/password_text_field.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_event.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_state.dart';
import 'package:walk_city/features/auth/presentation/screens/avatar_screen.dart';
import 'package:walk_city/features/auth/presentation/screens/verify_code_screen.dart';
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
  String? _validationError;
  bool _nameError = false;
  bool _emailError = false;
  bool _passwordError = false;
  bool _confirmError = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordConfirmController = TextEditingController();

  bool get _canSubmit =>
      _isChecked &&
      _nameController.text.trim().isNotEmpty &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.isNotEmpty &&
      _passwordConfirmController.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    for (final ctrl in [
      _nameController,
      _emailController,
      _passwordController,
      _passwordConfirmController,
    ]) {
      ctrl.addListener(_onFieldEdited);
    }
  }

  void _onFieldEdited() {
    if (!mounted) return;
    setState(() {
      if (_nameError && _nameController.text.trim().isNotEmpty) {
        _nameError = false;
      }
      if (_emailError && _emailController.text.trim().isNotEmpty) {
        _emailError = false;
      }
      if (_passwordError && _passwordController.text.length >= 8) {
        _passwordError = false;
      }
      if (_confirmError &&
          _passwordConfirmController.text == _passwordController.text) {
        _confirmError = false;
      }
      if (!_nameError && !_emailError && !_passwordError && !_confirmError) {
        _validationError = null;
      }
    });
  }

  @override
  void dispose() {
    for (final ctrl in [
      _nameController,
      _emailController,
      _passwordController,
      _passwordConfirmController,
    ]) {
      ctrl.removeListener(_onFieldEdited);
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _submitRegistration(BuildContext context) async {
    final name = _nameController.text.trim();
    final identity = _emailController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _passwordConfirmController.text;

    if (name.isEmpty ||
        identity.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      setState(() {
        _nameError = name.isEmpty;
        _emailError = identity.isEmpty;
        _passwordError = password.isEmpty;
        _confirmError = confirmPassword.isEmpty;
        _validationError = 'Заполните все поля';
      });
      return;
    }

    final isEmail = identity.contains('@');
    final isValidEmail = RegExp(
      r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
    ).hasMatch(identity);
    final phoneDigits = identity.replaceAll(RegExp(r'\D'), '');
    final isValidPhone = phoneDigits.length >= 10 && phoneDigits.length <= 15;
    if ((isEmail && !isValidEmail) || (!isEmail && !isValidPhone)) {
      setState(() {
        _emailError = true;
        _validationError = 'Введите корректный email или номер телефона';
      });
      return;
    }
    final hasLetter = RegExp(r'[A-Za-zА-Яа-я]').hasMatch(password);
    final hasDigit = RegExp(r'\d').hasMatch(password);
    if (password.length < 8 || !hasLetter || !hasDigit) {
      setState(() {
        _passwordError = true;
        _validationError =
            'Пароль: минимум 8 символов, включая буквы и цифры';
      });
      return;
    }
    if (password != confirmPassword) {
      setState(() {
        _confirmError = true;
        _validationError = 'Пароли не совпадают';
      });
      return;
    }
    if (!_isChecked) {
      setState(() {
        _validationError = 'Сначала примите условия соглашения';
      });
      showPinkAlert(context, message: 'Сначала примите условия соглашения.');
      return;
    }

    setState(() {
      _nameError = false;
      _emailError = false;
      _passwordError = false;
      _confirmError = false;
      _validationError = null;
    });

    try {
      final repo = AuthRepository();
      final codeRes = await repo.requestAuthCode(
        contact: identity,
        type: 'register',
      );
      if (!context.mounted) return;
      final grantToken = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(
            contact: codeRes.contact,
            type: 'register',
            initialResendSec: codeRes.resendAfterSec,
            initialDevCode: codeRes.devCode,
          ),
        ),
      );
      if (grantToken == null || grantToken.isEmpty || !context.mounted) return;
      context.read<AuthBloc>().add(
        RegisterEvent(
          name: name,
          email: identity,
          password: password,
          grantToken: grantToken,
        ),
      );
    } catch (error) {
      if (!context.mounted) return;
      showPinkAlert(
        context,
        message: AuthBloc.formatAuthError(error, isLogin: false),
      );
    }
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
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 22),

                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          reverseDuration: const Duration(milliseconds: 180),
                          switchInCurve: Cubic(0.05, 0.70, 0.10, 1.0),
                          switchOutCurve: Cubic(0.30, 0.0, 0.80, 0.15),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: SlideTransition(
                                  position: Tween<Offset>(
                                    begin: const Offset(0, -0.08),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: _validationError != null
                              ? _RegisterErrorBanner(
                                  key: ValueKey(_validationError),
                                  message: _validationError!,
                                )
                              : Column(
                                  key: const ValueKey('register_header'),
                                  children: [
                                    const AuthTitle(
                                      pinkText: "",
                                      blackText: "создай аккаунт",
                                      isAllBlack: true,
                                      fontSize: 28,
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      "и начинай исследовать!",
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: visuals.body,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                        const SizedBox(height: 24),

                        CustomTextField(
                          hint: "Имя",
                          icon: Icons.person_outline,
                          controller: _nameController,
                          hasError: _nameError,
                        ),

                        const SizedBox(height: 18),

                        CustomTextField(
                          hint: "Email или телефон",
                          icon: Icons.email_outlined,
                          controller: _emailController,
                          hasError: _emailError,
                        ),

                        const SizedBox(height: 18),

                        PasswordTextField(
                          hint: "Пароль",
                          prefixIcon: Icons.lock_outline,
                          controller: _passwordController,
                          hasError: _passwordError,
                        ),

                        const SizedBox(height: 18),

                        PasswordTextField(
                          hint: "Повторите пароль",
                          prefixIcon: Icons.lock_outline,
                          controller: _passwordConfirmController,
                          hasError: _confirmError,
                        ),

                    const SizedBox(height: 18),

                    Row(
                      children: [
                        CustomCheckbox(
                          value: _isChecked,
                          onChanged: (newValue) =>
                              setState(() => _isChecked = newValue),
                        ),

                        const SizedBox(width: 14),

                        Expanded(
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _isChecked = !_isChecked),
                            child: Text.rich(
                              TextSpan(
                                style: TextStyle(
                                  color: visuals.muted,
                                  fontFamily: 'Arial',
                                  fontSize: compact ? 15 : 17,
                                  height: 1.15,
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
                              softMuted: !_canSubmit,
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterErrorBanner extends StatelessWidget {
  const _RegisterErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final isDark = AppVisuals.of(context).dark;
    const pink = Color(0xFFDC3978);

    return Container(
      constraints: const BoxConstraints(minHeight: 70),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF4D2739) : const Color(0xFFF7D6E3),
        borderRadius: BorderRadius.circular(50),
        border: Border.all(color: pink, width: 2.0),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 32,
            height: 32,
            child: CustomPaint(
              painter: _BannerWarningPainter(color: pink),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontFamily: 'Arial',
                fontSize: 18,
                height: 1.12,
                color: pink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerWarningPainter extends CustomPainter {
  const _BannerWarningPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(Offset(cx, cy), size.width * 0.44, stroke);

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final barRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(cx, cy - size.height * 0.10),
        width: 2.8,
        height: size.height * 0.36,
      ),
      const Radius.circular(1.4),
    );
    canvas.drawRRect(barRect, fill);
    canvas.drawCircle(Offset(cx, cy + size.height * 0.21), 1.6, fill);
  }

  @override
  bool shouldRepaint(covariant _BannerWarningPainter oldDelegate) =>
      oldDelegate.color != color;
}
