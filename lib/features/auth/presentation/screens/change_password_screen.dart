import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';

const _pink = Color(0xFFDC3978);

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key, this.onBack});

  final VoidCallback? onBack;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _loginCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _repeatPassCtrl = TextEditingController();
  bool _obscureNew = true;
  bool _obscureRepeat = true;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _newPassCtrl.dispose();
    _repeatPassCtrl.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (widget.onBack != null) {
      widget.onBack!();
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _save() {
    if (_newPassCtrl.text.length < 8) {
      GlassToast.show(
        context,
        message: 'Пароль должен содержать минимум 8 символов',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (_newPassCtrl.text != _repeatPassCtrl.text) {
      GlassToast.show(
        context,
        message: 'Пароли не совпадают',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    GlassToast.show(
      context,
      message: 'Пароль успешно обновлён',
      icon: Icons.check_circle_rounded,
    );
    _handleBack();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(24) : 24.0;

    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ИЗМЕНИТЬ ПАРОЛЬ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePad,
                      r.y(12),
                      sidePad,
                      BottomNavClearance.of(context) + r.y(20),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Align(
                              alignment: Alignment.centerLeft,
                              child: PressScale(
                                onTap: _handleBack,
                                pressedScale: 0.92,
                                child: Container(
                                  width: r.s(32),
                                  height: r.s(32),
                                  decoration: BoxDecoration(
                                    color: visuals.card,
                                    borderRadius: BorderRadius.circular(r.s(6)),
                                    boxShadow: visuals.cardShadow,
                                  ),
                                  child: Icon(
                                    Icons.chevron_left,
                                    size: r.s(22),
                                    color: visuals.heading,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: r.y(24)),
                            _FieldBlock(
                              r: r,
                              label: 'Логин',
                              hint: 'Введите Email или телефон',
                              icon: Icons.person_outline_rounded,
                              controller: _loginCtrl,
                            ),
                            SizedBox(height: r.y(18)),
                            _FieldBlock(
                              r: r,
                              label: 'Новый пароль',
                              hint: 'Введите новый пароль',
                              icon: Icons.lock_outline_rounded,
                              controller: _newPassCtrl,
                              obscure: _obscureNew,
                              onToggleObscure: () =>
                                  setState(() => _obscureNew = !_obscureNew),
                            ),
                            SizedBox(height: r.y(18)),
                            _FieldBlock(
                              r: r,
                              label: 'Повторите новый пароль',
                              hint: 'Повторите новый пароль',
                              icon: Icons.lock_outline_rounded,
                              controller: _repeatPassCtrl,
                              obscure: _obscureRepeat,
                              onToggleObscure: () => setState(
                                () => _obscureRepeat = !_obscureRepeat,
                              ),
                            ),
                            SizedBox(height: r.y(26)),
                            Container(
                              padding: EdgeInsets.all(r.s(18)),
                              decoration: BoxDecoration(
                                color: visuals.pill,
                                borderRadius: BorderRadius.circular(r.s(16)),
                                boxShadow: visuals.cardShadow,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Пароль должен содержать:',
                                    style: TextStyle(
                                      fontFamily: 'Arial',
                                      fontSize: r.f(14),
                                      fontWeight: FontWeight.w700,
                                      color: visuals.heading,
                                    ),
                                  ),
                                  SizedBox(height: r.y(10)),
                                  for (final rule in const [
                                    'Минимум 8 символов',
                                    'Заглавные и строчные буквы',
                                    'Цифры и специальные символы',
                                  ])
                                    Padding(
                                      padding: EdgeInsets.only(bottom: r.y(6)),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: r.s(5),
                                            height: r.s(5),
                                            decoration: BoxDecoration(
                                              color: visuals.muted,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          SizedBox(width: r.x(10)),
                                          Expanded(
                                            child: Text(
                                              rule,
                                              style: TextStyle(
                                                fontFamily: 'Arial',
                                                fontSize: r.f(12.5),
                                                color: visuals.muted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: r.y(32)),
                            PressScale(
                              onTap: _save,
                              pressedScale: 0.97,
                              child: Container(
                                height: r.y(52),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _pink,
                                  borderRadius: BorderRadius.circular(r.s(26)),
                                  boxShadow: visuals.cardShadow,
                                ),
                                child: Text(
                                  'СОХРАНИТЬ',
                                  style: TextStyle(
                                    fontFamily: 'UNCAGE',
                                    fontSize: r.f(15),
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _FieldBlock extends StatelessWidget {
  const _FieldBlock({
    required this.r,
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.obscure = false,
    this.onToggleObscure,
  });

  final AppResponsive r;
  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: r.x(8), bottom: r.y(6)),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: r.f(14),
              color: visuals.heading,
            ),
          ),
        ),
        Container(
          height: r.y(56),
          padding: EdgeInsets.symmetric(horizontal: r.x(14)),
          decoration: BoxDecoration(
            color: visuals.card,
            borderRadius: BorderRadius.circular(r.s(18)),
            border: Border.all(
              color: visuals.heading.withValues(alpha: visuals.dark ? 0.14 : 0.35),
            ),
            boxShadow: visuals.cardShadow,
          ),
          child: Row(
            children: [
              Icon(icon, size: r.s(22), color: visuals.muted),
              SizedBox(width: r.x(12)),
              Expanded(
                child: TextField(
                  controller: controller,
                  obscureText: obscure,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: r.f(14),
                    color: visuals.heading,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: r.f(14),
                      color: visuals.muted.withValues(alpha: 0.7),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (onToggleObscure != null)
                GestureDetector(
                  onTap: onToggleObscure,
                  child: Icon(
                    obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: r.s(20),
                    color: visuals.muted,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}