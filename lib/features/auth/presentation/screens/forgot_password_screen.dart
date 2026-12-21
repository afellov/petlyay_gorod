import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/core/widgets/password_text_field.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/screens/verify_code_screen.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
import 'package:walk_city/features/auth/presentation/widgets/auth_title.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _contactController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _repo = AuthRepository();
  String? _grantToken;
  String? _normalizedContact;
  bool _sending = false;

  @override
  void dispose() {
    _contactController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final contact = _contactController.text.trim();
    if (contact.isEmpty) {
      await showPinkAlert(
        context,
        message: 'Введите email или телефон аккаунта.',
      );
      return;
    }
    setState(() => _sending = true);
    try {
      final res = await _repo.requestAuthCode(
        contact: contact,
        type: 'reset_password',
      );
      if (!mounted) return;
      final token = await Navigator.of(context).push<String>(
        MaterialPageRoute(
          builder: (_) => VerifyCodeScreen(
            contact: res.contact,
            type: 'reset_password',
            initialResendSec: res.resendAfterSec,
            initialDevCode: res.devCode,
          ),
        ),
      );
      if (token != null && token.isNotEmpty && mounted) {
        setState(() {
          _grantToken = token;
          _normalizedContact = res.contact;
        });
      }
    } catch (error) {
      if (mounted) {
        await showPinkAlert(
          context,
          message: AuthBloc.formatAuthError(error, isLogin: false),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _saveNewPassword() async {
    final pw = _passwordController.text;
    final confirm = _confirmController.text;
    if (pw.length < 8 ||
        !RegExp(r'[A-Za-zА-Яа-я]').hasMatch(pw) ||
        !RegExp(r'\d').hasMatch(pw)) {
      await showPinkAlert(
        context,
        message: 'Пароль: минимум 8 символов, включая буквы и цифры.',
      );
      return;
    }
    if (pw != confirm) {
      await showPinkAlert(context, message: 'Пароли не совпадают.');
      return;
    }
    setState(() => _sending = true);
    try {
      await _repo.resetPasswordWithCode(
        contact: _normalizedContact ?? _contactController.text,
        newPassword: pw,
        grantToken: _grantToken!,
      );
      if (!mounted) return;
      await showPinkAlert(context, message: 'Пароль обновлён. Можно войти.');
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        await showPinkAlert(
          context,
          message: AuthBloc.formatAuthError(error, isLogin: false),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final hasGrant = _grantToken != null;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Material(
                      color: isDark ? const Color(0xFF2D262E) : Colors.white,
                      borderRadius: BorderRadius.circular(5),
                      elevation: 2,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(5),
                        onTap: () => Navigator.of(context).maybePop(),
                        child: SizedBox(
                          width: 32,
                          height: 32,
                          child: Icon(
                            Icons.chevron_left_rounded,
                            color: visuals.heading,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  AuthTitle(
                    pinkText: hasGrant ? 'НОВЫЙ' : 'ВОССТАНОВЛЕНИЕ',
                    blackText: 'ПАРОЛЯ',
                    fontSize: 26,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    hasGrant
                        ? 'Придумайте новый пароль (от 8 символов, буквы и цифры).'
                        : 'Укажите email или телефон аккаунта — отправим 6-значный код.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 15,
                      height: 1.3,
                      color: visuals.body,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (!hasGrant) ...[
                    CustomTextField(
                      hint: 'Email или телефон',
                      icon: Icons.email_outlined,
                      controller: _contactController,
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      height: 58,
                      fontSize: 17,
                      text: _sending ? 'ОТПРАВЛЯЕМ…' : 'ПОЛУЧИТЬ КОД',
                      onTap: () {
                        if (!_sending) _sendCode();
                      },
                    ),
                  ] else ...[
                    PasswordTextField(
                      hint: 'Новый пароль',
                      prefixIcon: Icons.lock_outline_rounded,
                      controller: _passwordController,
                    ),
                    const SizedBox(height: 14),
                    PasswordTextField(
                      hint: 'Повторите пароль',
                      prefixIcon: Icons.lock_outline_rounded,
                      controller: _confirmController,
                    ),
                    const SizedBox(height: 28),
                    AppButton(
                      height: 58,
                      fontSize: 17,
                      text: _sending ? 'СОХРАНЯЕМ…' : 'СОХРАНИТЬ ПАРОЛЬ',
                      onTap: () {
                        if (!_sending) _saveNewPassword();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
