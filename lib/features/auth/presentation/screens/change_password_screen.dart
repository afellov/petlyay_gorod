import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/auth_input_style.dart';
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
  final _codeCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _repeatPassCtrl = TextEditingController();

  bool _obscureNew = true;
  bool _obscureRepeat = true;
  bool _showCodeHint = false;

  bool _loginError = false;
  bool _codeError = false;
  bool _newPassError = false;
  bool _repeatPassError = false;

  bool get _canSave =>
      _loginCtrl.text.trim().isNotEmpty &&
      _codeCtrl.text.trim().isNotEmpty &&
      _newPassCtrl.text.length >= 8 &&
      _newPassCtrl.text == _repeatPassCtrl.text;

  @override
  void initState() {
    super.initState();
    for (final ctrl in [_loginCtrl, _codeCtrl, _newPassCtrl, _repeatPassCtrl]) {
      ctrl.addListener(_onChanged);
    }
  }

  void _onChanged() {
    if (!mounted) return;
    setState(() {
      if (_loginError && _loginCtrl.text.trim().isNotEmpty) {
        _loginError = false;
      }
      if (_codeError && _codeCtrl.text.trim().isNotEmpty) {
        _codeError = false;
      }
      if (_newPassError && _newPassCtrl.text.length >= 8) {
        _newPassError = false;
      }
      if (_repeatPassError && _repeatPassCtrl.text == _newPassCtrl.text) {
        _repeatPassError = false;
      }
    });
  }

  @override
  void dispose() {
    for (final ctrl in [_loginCtrl, _codeCtrl, _newPassCtrl, _repeatPassCtrl]) {
      ctrl.removeListener(_onChanged);
      ctrl.dispose();
    }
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
    if (_loginCtrl.text.trim().isEmpty) {
      setState(() => _loginError = true);
      GlassToast.show(
        context,
        message: 'Введите email или телефон',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (_codeCtrl.text.trim().length < 4) {
      setState(() => _codeError = true);
      GlassToast.show(
        context,
        message: 'Введите код подтверждения',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (_newPassCtrl.text.length < 8) {
      setState(() => _newPassError = true);
      GlassToast.show(
        context,
        message: 'Пароль должен содержать минимум 8 символов',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    if (_newPassCtrl.text != _repeatPassCtrl.text) {
      setState(() => _repeatPassError = true);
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
    final isDark = visuals.dark;
    final navClearance = BottomNavClearance.of(context);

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
                  child: SideRailInset(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final availW = constraints.maxWidth;
                        final availH = constraints.maxHeight;
                        final isLandscape =
                            CustomBottomNavBar.isLandscapeDock(context);
                        final frameW = math.min(
                          availW,
                          isLandscape ? 780.0 : 520.0,
                        );
                        final viewportH = math.max(0.0, availH - navClearance);
                        final sx = isLandscape ? 1.0 : frameW / 440.0;
                        final rawSy = viewportH / 820.0;
                        final sy = isLandscape
                            ? 0.84
                            : math.min(sx * 0.96, rawSy).clamp(0.70, 1.0);
                        final u = isLandscape ? sy : math.min(sx, sy);

                        final ruleTitleColor = isDark
                            ? visuals.heading
                            : Colors.black.withValues(alpha: 0.80);
                        final ruleTextColor = isDark
                            ? visuals.heading
                            : Colors.black.withValues(alpha: 0.70);
                        final ruleDotColor = isDark
                            ? visuals.heading
                            : Colors.black.withValues(alpha: 0.40);

                        final frameLeft = (availW - frameW) * 0.5;
                        final canSave = _canSave;

                        return GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onTap: () {
                            if (_showCodeHint) {
                              setState(() => _showCodeHint = false);
                            }
                          },
                          child: Stack(
                            children: [
                              SingleChildScrollView(
                                padding: EdgeInsets.only(
                                  bottom: navClearance + 24.0 * sy,
                                ),
                                child: Center(
                                  child: SizedBox(
                                    width: frameW,
                                    child: Stack(
                                      clipBehavior: Clip.none,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            SizedBox(height: 58.0 * sy),
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 40.0 * sx,
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.stretch,
                                                children: [
                                                  _PasswordFieldBlock(
                                                    sx: sx,
                                                    sy: sy,
                                                    u: u,
                                                    label: 'Логин',
                                                    hint:
                                                        'Введите Email или телефон',
                                                    iconAsset:
                                                        AppAssets.fieldUser,
                                                    controller: _loginCtrl,
                                                    hasError: _loginError,
                                                  ),
                                                  SizedBox(height: 18.0 * sy),
                                                  _PasswordFieldBlock(
                                                    sx: sx,
                                                    sy: sy,
                                                    u: u,
                                                    label: 'Подтверждение',
                                                    hint: 'Введите код',
                                                    iconData:
                                                        Icons.vpn_key_outlined,
                                                    controller: _codeCtrl,
                                                    hasError: _codeError,
                                                    trailingIcon:
                                                        Icons.info_outline_rounded,
                                                    onTrailingTap: () => setState(
                                                      () => _showCodeHint =
                                                          !_showCodeHint,
                                                    ),
                                                  ),
                                                  SizedBox(height: 18.0 * sy),
                                                  _PasswordFieldBlock(
                                                    sx: sx,
                                                    sy: sy,
                                                    u: u,
                                                    label: 'Новый пароль',
                                                    hint: 'Введите новый пароль',
                                                    iconAsset:
                                                        AppAssets.fieldLock,
                                                    controller: _newPassCtrl,
                                                    obscure: _obscureNew,
                                                    hasError: _newPassError,
                                                    onToggleObscure: () =>
                                                        setState(
                                                          () => _obscureNew =
                                                              !_obscureNew,
                                                        ),
                                                  ),
                                                  SizedBox(height: 18.0 * sy),
                                                  _PasswordFieldBlock(
                                                    sx: sx,
                                                    sy: sy,
                                                    u: u,
                                                    label:
                                                        'Повторите новый пароль',
                                                    hint:
                                                        'Повторите новый пароль',
                                                    iconAsset:
                                                        AppAssets.fieldLock,
                                                    controller: _repeatPassCtrl,
                                                    obscure: _obscureRepeat,
                                                    hasError: _repeatPassError,
                                                    onToggleObscure: () =>
                                                        setState(
                                                          () => _obscureRepeat =
                                                              !_obscureRepeat,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(height: 22.0 * sy),
                                            Padding(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 48.0 * sx,
                                              ),
                                              child: Container(
                                                padding: EdgeInsets.fromLTRB(
                                                  20.0 * sx,
                                                  20.0 * sy,
                                                  20.0 * sx,
                                                  20.0 * sy,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? const Color(0xFF4D2739)
                                                      : const Color(0xFFF7D5E2),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        15.0 * u,
                                                      ),
                                                  border: isDark
                                                      ? null
                                                      : Border.all(
                                                          color: Colors.white,
                                                          width: 1.0,
                                                        ),
                                                  boxShadow: isDark
                                                      ? visuals.cardShadow
                                                      : null,
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      'Пароль должен содержать:',
                                                      style: TextStyle(
                                                        fontFamily: 'Arial',
                                                        fontSize: 16.0 * u,
                                                        height: 24 / 16,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: ruleTitleColor,
                                                      ),
                                                    ),
                                                    SizedBox(height: 12.0 * sy),
                                                    for (var i = 0; i < 3; i++) ...[
                                                      Row(
                                                        children: [
                                                          Container(
                                                            width: 6.0 * u,
                                                            height: 6.0 * u,
                                                            decoration:
                                                                BoxDecoration(
                                                                  color:
                                                                      ruleDotColor,
                                                                  shape: BoxShape
                                                                      .circle,
                                                                ),
                                                          ),
                                                          SizedBox(
                                                            width: 12.0 * sx,
                                                          ),
                                                          Expanded(
                                                            child: Text(
                                                              const [
                                                                'Минимум 8 символов',
                                                                'Заглавные и строчные буквы',
                                                                'Цифры и специальные символы',
                                                              ][i],
                                                              style: TextStyle(
                                                                fontFamily:
                                                                    'Arial',
                                                                fontSize:
                                                                    14.0 * u,
                                                                height: 21 / 14,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w400,
                                                                color:
                                                                    ruleTextColor,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      if (i < 2)
                                                        SizedBox(
                                                          height: 7.5 * sy,
                                                        ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                            SizedBox(height: 22.0 * sy),
                                            Padding(
                                              padding: EdgeInsets.only(
                                                left: 36.0 * sx,
                                                right: 38.0 * sx,
                                              ),
                                              child: PressScale(
                                                onTap: _save,
                                                pressedScale: 0.97,
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                    milliseconds: 200,
                                                  ),
                                                  height: 60.0 * sy,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: canSave
                                                        ? _pink
                                                        : (isDark
                                                              ? const Color(
                                                                  0xFF371727,
                                                                )
                                                              : const Color(
                                                                  0xFFF7D6E3,
                                                                )),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          50.0 * u,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    'СОХРАНИТЬ',
                                                    style: TextStyle(
                                                      fontFamily: 'Russo One',
                                                      fontSize: 17.0 * u,
                                                      height: 22 / 17,
                                                      letterSpacing: 1.0,
                                                      color: canSave
                                                          ? Colors.white
                                                          : _pink,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (_showCodeHint)
                                          Positioned(
                                            left: 196.0 * sx,
                                            right: 45.0 * sx,
                                            top: (58.0 + 94.0 + 18.0 - 52.0) *
                                                sy,
                                            child: IgnorePointer(
                                              child: _CodeInfoTooltip(
                                                sx: sx,
                                                sy: sy,
                                                u: u,
                                                isDark: isDark,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: frameLeft + 20.0 * sx,
                                right: frameLeft + 20.0 * sx,
                                top: 12.0 * sy,
                                child: Row(
                                  children: [
                                    PressScale(
                                      onTap: _handleBack,
                                      pressedScale: 0.92,
                                      child: Container(
                                        width: 32.0 * u,
                                        height: 32.0 * u,
                                        decoration: BoxDecoration(
                                          color: visuals.card,
                                          borderRadius:
                                              BorderRadius.circular(5.0 * u),
                                          boxShadow: const [
                                            BoxShadow(
                                              color: Color(0x40000000),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                        alignment: const Alignment(-0.12, 0),
                                        child: CustomPaint(
                                          size: Size(11.23 * u, 16.84 * u),
                                          painter: _BackChevronPainter(
                                            color: visuals.heading,
                                            strokeWidth: 2.0 * u,
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(width: 12.0 * sx),
                                    Expanded(
                                      child: Container(
                                        height: 32.0 * u,
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 14.0 * sx,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF371727)
                                              : const Color(0xFFF7D6E3),
                                          borderRadius:
                                              BorderRadius.circular(20.0 * u),
                                          border: Border.all(
                                            color: _pink,
                                            width: 2.0,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Text(
                                            'Требуется подтверждение почты или номера',
                                            maxLines: 1,
                                            style: TextStyle(
                                              fontFamily: 'Arial',
                                              fontSize: 13.0 * u,
                                              color: _pink,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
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

class _CodeInfoTooltip extends StatelessWidget {
  const _CodeInfoTooltip({
    required this.sx,
    required this.sy,
    required this.u,
    required this.isDark,
  });

  final double sx;
  final double sy;
  final double u;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fill = isDark ? const Color(0xFF371727) : const Color(0xFFF7D6E3);
    final textColor = isDark ? const Color(0xFFE8E3E6) : _pink;

    return CustomPaint(
      painter: _TooltipBubblePainter(fillColor: fill, borderColor: _pink),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          12.0 * sx,
          10.0 * sy,
          12.0 * sx,
          18.0 * sy,
        ),
        child: Text(
          'Код из письма или последние 4 цифры звонящего номера',
          style: TextStyle(
            fontFamily: 'Arial',
            fontSize: 12.0 * u,
            height: 1.3,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _TooltipBubblePainter extends CustomPainter {
  const _TooltipBubblePainter({
    required this.fillColor,
    required this.borderColor,
  });

  final Color fillColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height - 6.0;
    const r = 15.0;
    final tailRight = (w - 18.0).clamp(40.0, w - 12.0);
    final tailTip = tailRight - 5.5;
    final tailLeft = tailRight - 11.0;

    final path = Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(w - r, 0)
      ..quadraticBezierTo(w, 0, w, r)
      ..lineTo(w, h - r)
      ..quadraticBezierTo(w, h, w - r, h)
      ..lineTo(tailRight, h)
      ..lineTo(tailTip, h + 6.0)
      ..lineTo(tailLeft, h)
      ..lineTo(r, h)
      ..quadraticBezierTo(0, h, 0, h - r)
      ..close();

    canvas.drawPath(path, Paint()..color = fillColor);
    canvas.drawPath(
      path,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TooltipBubblePainter oldDelegate) =>
      oldDelegate.fillColor != fillColor ||
      oldDelegate.borderColor != borderColor;
}

class _PasswordFieldBlock extends StatefulWidget {
  const _PasswordFieldBlock({
    required this.sx,
    required this.sy,
    required this.u,
    required this.label,
    required this.hint,
    this.iconAsset,
    this.iconData,
    required this.controller,
    this.obscure = false,
    this.hasError = false,
    this.onToggleObscure,
    this.trailingIcon,
    this.onTrailingTap,
  });

  final double sx;
  final double sy;
  final double u;
  final String label;
  final String hint;
  final String? iconAsset;
  final IconData? iconData;
  final TextEditingController controller;
  final bool obscure;
  final bool hasError;
  final VoidCallback? onToggleObscure;
  final IconData? trailingIcon;
  final VoidCallback? onTrailingTap;

  @override
  State<_PasswordFieldBlock> createState() => _PasswordFieldBlockState();
}

class _PasswordFieldBlockState extends State<_PasswordFieldBlock> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final labelColor = isDark
        ? visuals.heading
        : Colors.black.withValues(alpha: 0.70);

    final palette = AuthInputPalette.resolve(
      isDark: isDark,
      focused: _focused,
      hasError: widget.hasError,
      defaultFill: visuals.card,
      defaultBorder: isDark
          ? Colors.white.withValues(alpha: 0.14)
          : const Color(0xFF929291),
      defaultIconColor: isDark ? visuals.heading : const Color(0xFF929291),
      defaultTextColor: visuals.heading,
      defaultHintColor: isDark
          ? visuals.heading.withValues(alpha: 0.70)
          : const Color(0xFF929291),
    );

    final toggleColor = (widget.hasError || _focused)
        ? palette.iconColor
        : (isDark ? visuals.heading : const Color(0xFF999999));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: 15.0 * widget.sx,
            bottom: 4.0 * widget.sy,
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: 18.0 * widget.u,
              height: 20 / 18,
              letterSpacing: 18.0 * 0.03 * widget.u,
              fontWeight: FontWeight.w400,
              color: labelColor,
            ),
          ),
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 70.0 * widget.sy,
          decoration: BoxDecoration(
            color: palette.fillColor,
            borderRadius: BorderRadius.circular(20.0 * widget.u),
            border: Border.all(
              color: palette.borderColor,
              width: palette.borderWidth,
            ),
            boxShadow: isDark ? visuals.cardShadow : null,
          ),
          padding: EdgeInsets.only(
            left: 18.0 * widget.sx,
            right: 20.0 * widget.sx,
          ),
          child: Row(
            children: [
              if (widget.iconAsset != null)
                SvgPicture.asset(
                  widget.iconAsset!,
                  width: 32.0 * widget.u,
                  height: 32.0 * widget.u,
                  colorFilter: ColorFilter.mode(
                    palette.iconColor,
                    BlendMode.srcIn,
                  ),
                )
              else if (widget.iconData != null)
                Icon(
                  widget.iconData,
                  size: 30.0 * widget.u,
                  color: palette.iconColor,
                ),
              SizedBox(width: 15.0 * widget.sx),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  obscureText: widget.obscure,
                  cursorColor: palette.borderColor,
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 18.0 * widget.u,
                    height: 20 / 18,
                    letterSpacing: 18.0 * 0.03 * widget.u,
                    fontWeight: FontWeight.w400,
                    color: palette.textColor,
                  ),
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    hoverColor: Colors.transparent,
                    focusColor: Colors.transparent,
                    hintStyle: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 18.0 * widget.u,
                      height: 20 / 18,
                      letterSpacing: 18.0 * 0.03 * widget.u,
                      fontWeight: FontWeight.w400,
                      color: palette.hintColor,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              if (widget.onToggleObscure != null)
                GestureDetector(
                  onTap: widget.onToggleObscure,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.all(4.0 * widget.u),
                    child: widget.obscure
                        ? SvgPicture.asset(
                            AppAssets.fieldEyeglasses,
                            width: 32.0 * widget.u,
                            height: 32.0 * widget.u,
                            colorFilter: ColorFilter.mode(
                              toggleColor,
                              BlendMode.srcIn,
                            ),
                          )
                        : Icon(
                            Icons.visibility_outlined,
                            size: 28.0 * widget.u,
                            color: toggleColor,
                          ),
                  ),
                )
              else if (widget.trailingIcon != null)
                GestureDetector(
                  onTap: widget.onTrailingTap,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.all(4.0 * widget.u),
                    child: Icon(
                      widget.trailingIcon,
                      size: 24.0 * widget.u,
                      color: toggleColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BackChevronPainter extends CustomPainter {
  const _BackChevronPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..moveTo(size.width * 0.85, size.height * 0.1)
      ..lineTo(size.width * 0.15, size.height * 0.5)
      ..lineTo(size.width * 0.85, size.height * 0.9);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_BackChevronPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
}
