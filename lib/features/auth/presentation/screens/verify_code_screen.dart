import 'dart:async';

import 'package:flutter/material.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/app_button.dart';
import 'package:walk_city/core/widgets/custom_text_field.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:walk_city/features/auth/presentation/widgets/alert_dialog.dart';
import 'package:walk_city/features/auth/presentation/widgets/auth_title.dart';

/// Shared 6-digit verification step for registration and password reset.
/// Pops with the server `grant_token` string when verified.
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    super.key,
    required this.contact,
    required this.type,
    required this.initialResendSec,
    this.initialDevCode,
  });

  final String contact;
  final String type; // 'register' | 'reset_password'
  final int initialResendSec;
  final String? initialDevCode;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  final _codeController = TextEditingController();
  final _repo = AuthRepository();
  Timer? _timer;
  late int _secondsLeft;
  String? _devCode;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _secondsLeft = widget.initialResendSec;
    _devCode = widget.initialDevCode;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    final code = _codeController.text.trim();
    if (code.length < 6) {
      await showPinkAlert(context, message: 'Введите 6-значный код.');
      return;
    }
    setState(() => _submitting = true);
    try {
      final token = await _repo.confirmAuthCode(
        contact: widget.contact,
        type: widget.type,
        code: code,
      );
      if (mounted) Navigator.of(context).pop(token);
    } catch (error) {
      if (mounted) {
        await showPinkAlert(
          context,
          message: AuthBloc.formatAuthError(error, isLogin: false),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _resend() async {
    if (_secondsLeft > 0 || _submitting) return;
    setState(() => _submitting = true);
    try {
      final res = await _repo.requestAuthCode(
        contact: widget.contact,
        type: widget.type,
      );
      if (!mounted) return;
      setState(() {
        _secondsLeft = res.resendAfterSec;
        _devCode = res.devCode;
      });
      _startTimer();
    } catch (error) {
      if (mounted) {
        await showPinkAlert(
          context,
          message: AuthBloc.formatAuthError(error, isLogin: false),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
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
                  const AuthTitle(
                    pinkText: 'ПОДТВЕРЖДЕНИЕ',
                    blackText: 'КОНТАКТА',
                    fontSize: 25,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Мы отправили 6-значный код на ${widget.contact}.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 15,
                      color: visuals.body,
                    ),
                  ),
                  if (_devCode != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC3978).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Dev-код для теста: $_devCode',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Arial',
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFFDC3978),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  CustomTextField(
                    hint: 'Код из 6 цифр',
                    icon: Icons.verified_user_outlined,
                    controller: _codeController,
                  ),
                  const SizedBox(height: 20),
                  AppButton(
                    height: 58,
                    fontSize: 17,
                    text: _submitting ? 'ПРОВЕРЯЕМ…' : 'ПОДТВЕРДИТЬ',
                    onTap: () {
                      if (!_submitting) _confirm();
                    },
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: _secondsLeft == 0 ? _resend : null,
                    child: Text(
                      _secondsLeft > 0
                          ? 'Повторить отправку через $_secondsLeft сек'
                          : 'Отправить код повторно',
                      style: TextStyle(
                        fontFamily: 'Arial',
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _secondsLeft == 0
                            ? const Color(0xFFDC3978)
                            : visuals.muted,
                      ),
                    ),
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
