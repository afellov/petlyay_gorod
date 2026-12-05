import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/core/widgets/password_text_field.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
import 'package:walk_city/features/auth/presentation/widgets/password_rules_card.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    final login = _loginController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (login.isEmpty) {
      await showPinkAlert(context, message: 'Введите Email или телефон');
      return;
    }
    if (password.length < 8) {
      await showPinkAlert(
        context,
        message: 'Пароль должен содержать минимум 8 символов',
      );
      return;
    }
    if (!RegExp(r'[A-ZА-ЯЁ]').hasMatch(password) ||
        !RegExp(r'[a-zа-яё]').hasMatch(password)) {
      await showPinkAlert(
        context,
        message: 'Добавьте заглавные и строчные буквы',
      );
      return;
    }
    if (!RegExp(r'\d').hasMatch(password)) {
      await showPinkAlert(
        context,
        message: 'Пароль должен содержать хотя бы одну цифру',
      );
      return;
    }
    if (password != confirm) {
      await showPinkAlert(context, message: 'Пароли не совпадают');
      return;
    }

    setState(() => _saving = true);
    try {
      if (login.contains('@')) {
        await AuthRepository().requestPasswordReset(login);
      }
      if (!mounted) return;
      await showPinkAlert(
        context,
        message: 'Запрос на смену пароля отправлен',
      );
      if (mounted) {
        if (widget.onBack != null) {
          widget.onBack!();
        } else {
          Navigator.of(context).maybePop();
        }
      }
    } catch (error) {
      if (!mounted) return;
      await showPinkAlert(context, message: 'Ошибка смены пароля: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ИЗМЕНИТЬ ПАРОЛЬ'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Material(
                          color: isDark
                              ? const Color(0xFF2D262E)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(5),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(5),
                            onTap: widget.onBack ??
                                () => Navigator.of(context).maybePop(),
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
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 6),
                        child: Text(
                          'Логин',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: 16,
                            color: visuals.heading.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      CustomTextField(
                        hint: 'Введите Email или телефон',
                        icon: Icons.person_outline,
                        controller: _loginController,
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 6),
                        child: Text(
                          'Новый пароль',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: 16,
                            color: visuals.heading.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      PasswordTextField(
                        hint: 'Введите новый пароль',
                        prefixIcon: Icons.lock_outline,
                        controller: _passwordController,
                      ),
                      const SizedBox(height: 18),
                      Padding(
                        padding: const EdgeInsets.only(left: 12, bottom: 6),
                        child: Text(
                          'Повторите новый пароль',
                          style: TextStyle(
                            fontFamily: 'Arial',
                            fontSize: 16,
                            color: visuals.heading.withValues(alpha: 0.72),
                          ),
                        ),
                      ),
                      PasswordTextField(
                        hint: 'Повторите новый пароль',
                        prefixIcon: Icons.lock_outline,
                        controller: _confirmController,
                      ),
                      const SizedBox(height: 22),
                      const PasswordRulesCard(),
                      const SizedBox(height: 26),
                      AppButton(
                        height: 58,
                        fontSize: 18,
                        text: _saving ? 'СОХРАНЯЕМ…' : 'СОХРАНИТЬ',
                        onTap: () {
                          if (!_saving) _onSave();
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
