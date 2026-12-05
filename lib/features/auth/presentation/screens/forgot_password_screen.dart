import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
import 'package:walk_city/features/auth/presentation/widgets/auth_title.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailController.text.trim();
    if (!email.contains('@')) {
      await showPinkAlert(
        context,
        message: 'Введите email, связанный с аккаунтом.',
      );
      return;
    }
    setState(() => _sending = true);
    try {
      await AuthRepository().requestPasswordReset(email);
      if (mounted) {
        await showPinkAlert(
          context,
          message:
              'Если аккаунт найден, письмо для сброса пароля будет отправлено.',
        );
      }
    } catch (_) {
      if (mounted) {
        await showPinkAlert(
          context,
          message:
              'Не удалось отправить письмо. Проверьте подключение и настройки почты сервера.',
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
                      color:
                          isDark ? const Color(0xFF2D262E) : Colors.white,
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
                  const AuthTitle(
                    pinkText: 'ВОССТАНОВЛЕНИЕ',
                    blackText: 'ПАРОЛЯ',
                    fontSize: 26,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Укажите email аккаунта. Мы отправим письмо со ссылкой для сброса пароля.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 15,
                      height: 1.3,
                      color: visuals.body,
                    ),
                  ),
                  const SizedBox(height: 28),
                  CustomTextField(
                    hint: 'Email',
                    icon: Icons.email_outlined,
                    controller: _emailController,
                  ),
                  const SizedBox(height: 28),
                  AppButton(
                    height: 58,
                    fontSize: 17,
                    text: _sending ? 'ОТПРАВЛЯЕМ…' : 'ОТПРАВИТЬ ПИСЬМО',
                    onTap: () {
                      if (!_sending) _send();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
