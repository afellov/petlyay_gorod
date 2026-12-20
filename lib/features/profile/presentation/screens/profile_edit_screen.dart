import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_assets.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/widgets/smooth_motion.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';
import 'package:walk_city/features/auth/presentation/screens/change_password_screen.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    required this.onBack,
    required this.onLogout,
    this.onChangePassword,
  });

  final VoidCallback onBack;
  final VoidCallback onLogout;
  final VoidCallback? onChangePassword;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _repository = AuthRepository();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  late String _savedName;
  late String _savedEmail;
  late String _savedPhone;
  bool _saving = false;
  bool _emailPending = false;

  bool get _dirty =>
      _name.text.trim() != _savedName ||
      _email.text.trim() != _savedEmail ||
      AuthRepository.normalizeIdentity(_phone.text) != _savedPhone;

  @override
  void initState() {
    super.initState();
    final user = PbClient.instance.authStore.record;
    _savedName = user?.getStringValue('name') ?? '';
    _savedEmail = user?.getStringValue('email') ?? '';
    _savedPhone = user?.getStringValue('phone') ?? '';
    _name = TextEditingController(text: _savedName);
    _email = TextEditingController(text: _savedEmail);
    _phone = TextEditingController(text: _savedPhone);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _message(String value) => ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(value)));

  String _error(Object error) {
    if (error is ClientException) {
      final data = error.response['data'];
      if (data is Map && data.isNotEmpty) {
        final detail = data.values.first;
        if (detail is Map && detail['message'] is String) {
          return detail['message'] as String;
        }
      }
      if (error.statusCode == 0) return 'Нет соединения с PocketBase.';
      return 'PocketBase отклонил запрос (${error.statusCode}).';
    }
    return error is StateError ? error.message : 'Повторите попытку позже.';
  }

  Future<bool> _save() async {
    if (_saving) return false;
    final name = _name.text.trim();
    final email = _email.text.trim();
    final phone = AuthRepository.normalizeIdentity(_phone.text);
    if (name.isEmpty) {
      _message('Укажите имя.');
      return false;
    }
    if (email.isNotEmpty &&
        !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      _message('Проверьте адрес электронной почты.');
      return false;
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (phone.isNotEmpty && (digits.length < 10 || digits.length > 15)) {
      _message('Укажите номер телефона из 10–15 цифр.');
      return false;
    }
    if (email.isEmpty && phone.isEmpty) {
      _message('Оставьте почту или номер телефона для входа.');
      return false;
    }
    if (!_dirty) return true;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      if (name != _savedName || phone != _savedPhone) {
        await _repository.updateProfile(name: name, phone: phone);
        _savedName = name;
        _savedPhone = phone;
      }
      if (email != _savedEmail) {
        if (email.isEmpty) {
          _message('Укажите новый адрес почты.');
          return false;
        }
        await _repository.requestEmailChange(email);
        _emailPending = true;
        _email.text = _savedEmail;
        _message('Проверьте письмо на новом адресе и подтвердите смену почты.');
      } else {
        _message('Данные сохранены.');
      }
      return true;
    } catch (error) {
      _message('Не удалось сохранить: ${_error(error)}');
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _back() async {
    if (_dirty && !await _save()) return;
    if (mounted) widget.onBack();
  }

  Future<void> _logout() async {
    await PbClient.clearAuthSession();
    if (mounted) widget.onLogout();
  }

  Future<void> _deleteAccount() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Удалить аккаунт?'),
        content: const Text(
          'Профиль и связанные данные будут удалены без возможности восстановления.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await _repository.deleteAccount();
      if (mounted) widget.onLogout();
    } catch (error) {
      if (mounted) _message('Не удалось удалить аккаунт: ${_error(error)}');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openChangePassword() {
    if (widget.onChangePassword != null) {
      widget.onChangePassword!();
    } else {
      Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const ChangePasswordScreen()),
      );
    }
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
              const CustomAppBar(title: 'ДАННЫЕ'),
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
                      final rawSy = viewportH / 730.0;
                      final sy = isLandscape
                          ? 0.92
                          : math.max(rawSy, sx * 0.90);
                      final u = isLandscape ? sy : math.min(sx, sy);

                      final frameLeft = (availW - frameW) * 0.5;

                      return Stack(
                        children: [
                          SingleChildScrollView(
                            padding: EdgeInsets.only(
                              bottom: navClearance + 24.0 * sy,
                            ),
                            child: Center(
                              child: SizedBox(
                                width: frameW,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    SizedBox(height: 68.0 * sy),
                                    Padding(
                                      padding: EdgeInsets.only(
                                        left: 39.0 * sx,
                                        right: 41.0 * sx,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          _DataFieldBlock(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Имя',
                                            hint: 'NAME',
                                            iconAsset: AppAssets.fieldUser,
                                            controller: _name,
                                            keyboardType: TextInputType.name,
                                            onChanged: () => setState(() {}),
                                            onSubmitted: _save,
                                          ),
                                          SizedBox(height: 12.0 * sy),
                                          _DataFieldBlock(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Email',
                                            hint: 'email@gmail.com',
                                            iconAsset: AppAssets.fieldEnvelope,
                                            controller: _email,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            onChanged: () => setState(() {}),
                                            onSubmitted: _save,
                                          ),
                                          if (_emailPending)
                                            Padding(
                                              padding: EdgeInsets.only(
                                                top: 6.0 * sy,
                                                left: 15.0 * sx,
                                              ),
                                              child: Text(
                                                'Подтвердите новый адрес по ссылке из письма.',
                                                style: TextStyle(
                                                  fontFamily: 'Arial',
                                                  color: visuals.accentText,
                                                  fontSize: 12.0 * u,
                                                ),
                                              ),
                                            ),
                                          SizedBox(height: 12.0 * sy),
                                          _DataFieldBlock(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Телефон',
                                            hint: '+7 950 950 50 50',
                                            iconAsset: AppAssets.fieldPhone,
                                            controller: _phone,
                                            keyboardType: TextInputType.phone,
                                            onChanged: () => setState(() {}),
                                            onSubmitted: _save,
                                          ),
                                          if (_dirty) ...[
                                            SizedBox(height: 18.0 * sy),
                                            PressScale(
                                              onTap: _saving ? null : _save,
                                              pressedScale: 0.97,
                                              child: Container(
                                                height: 56.0 * sy,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: AppVisuals.accent,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                        50.0 * u,
                                                      ),
                                                ),
                                                child: _saving
                                                    ? SizedBox.square(
                                                        dimension: 20.0 * u,
                                                        child:
                                                            const CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                      )
                                                    : Text(
                                                        'СОХРАНИТЬ',
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Russo One',
                                                          fontSize: 16.0 * u,
                                                          letterSpacing: 1.0,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                              ),
                                            ),
                                          ],
                                          SizedBox(height: 32.0 * sy),
                                          _DataActionTile(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Изменить пароль',
                                            iconAsset: AppAssets.fieldLock,
                                            onTap: _saving
                                                ? null
                                                : _openChangePassword,
                                            background: visuals.card,
                                            borderColor: Colors.black
                                                .withValues(alpha: 0.50),
                                            borderWidth: 1.0,
                                            textColor: visuals.heading,
                                            iconColor: const Color(0xFF808080),
                                            chevronColor: visuals.heading,
                                            shadow: isDark
                                                ? visuals.cardShadow
                                                : null,
                                          ),
                                          SizedBox(height: 32.0 * sy),
                                          _DataActionTile(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Выйти из аккаунта',
                                            iconAsset: AppAssets.fieldSignOut,
                                            onTap: _saving ? null : _logout,
                                            background: isDark
                                                ? const Color(0xFF371718)
                                                : const Color(0xFFF7D6D7),
                                            borderColor: const Color(
                                              0xFFBA0003,
                                            ),
                                            borderWidth: 2.0,
                                            textColor: const Color(0xFFBA0003),
                                            iconColor: const Color(0xFFBA0003),
                                            chevronColor: const Color(
                                              0xFFBA0003,
                                            ),
                                          ),
                                          SizedBox(height: 12.0 * sy),
                                          _DataActionTile(
                                            sx: sx,
                                            sy: sy,
                                            u: u,
                                            label: 'Удалить аккаунт',
                                            iconAsset: AppAssets.fieldTrash,
                                            onTap: _saving
                                                ? null
                                                : _deleteAccount,
                                            background: isDark
                                                ? const Color(0xFF371718)
                                                : const Color(0xFFF7D6D7),
                                            borderColor: const Color(
                                              0xFFBA0003,
                                            ),
                                            borderWidth: 2.0,
                                            textColor: const Color(0xFFBA0003),
                                            iconColor: const Color(0xFFBA0003),
                                            chevronColor: const Color(
                                              0xFFBA0003,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: frameLeft + 20.0 * sx,
                            top: 12.0 * sy,
                            child: PressScale(
                              onTap: _back,
                              pressedScale: 0.92,
                              child: Container(
                                width: 32.0 * u,
                                height: 32.0 * u,
                                decoration: BoxDecoration(
                                  color: visuals.card,
                                  borderRadius: BorderRadius.circular(5.0 * u),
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
                                  painter: _ChevronPainter(
                                    color: visuals.heading,
                                    strokeWidth: 2.0 * u,
                                    left: true,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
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

class _DataFieldBlock extends StatelessWidget {
  const _DataFieldBlock({
    required this.sx,
    required this.sy,
    required this.u,
    required this.label,
    required this.hint,
    required this.iconAsset,
    required this.controller,
    required this.keyboardType,
    required this.onChanged,
    required this.onSubmitted,
  });

  final double sx;
  final double sy;
  final double u;
  final String label;
  final String hint;
  final String iconAsset;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final VoidCallback onChanged;
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final isDark = visuals.dark;
    final labelColor = isDark
        ? visuals.heading
        : Colors.black.withValues(alpha: 0.70);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 15.0 * sx, bottom: 4.0 * sy),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Arial',
              fontSize: 18.0 * u,
              height: 20 / 18,
              letterSpacing: 18.0 * 0.03 * u,
              fontWeight: FontWeight.w400,
              color: labelColor,
            ),
          ),
        ),
        Container(
          height: 70.0 * sy,
          decoration: BoxDecoration(
            color: visuals.card,
            borderRadius: BorderRadius.circular(20.0 * u),
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.50),
              width: 1.0,
            ),
            boxShadow: isDark ? visuals.cardShadow : null,
          ),
          padding: EdgeInsets.symmetric(horizontal: 18.0 * sx),
          child: Row(
            children: [
              SvgPicture.asset(
                iconAsset,
                width: 32.0 * u,
                height: 32.0 * u,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF808080),
                  BlendMode.srcIn,
                ),
              ),
              SizedBox(width: 24.0 * sx),
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: keyboardType,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => onChanged(),
                  onSubmitted: (_) => onSubmitted(),
                  style: TextStyle(
                    fontFamily: 'Arial',
                    fontSize: 18.0 * u,
                    height: 20 / 18,
                    letterSpacing: 18.0 * 0.03 * u,
                    fontWeight: FontWeight.w400,
                    color: visuals.heading,
                  ),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(
                      fontFamily: 'Arial',
                      fontSize: 18.0 * u,
                      height: 20 / 18,
                      letterSpacing: 18.0 * 0.03 * u,
                      fontWeight: FontWeight.w400,
                      color: visuals.heading.withValues(alpha: 0.45),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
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

class _DataActionTile extends StatelessWidget {
  const _DataActionTile({
    required this.sx,
    required this.sy,
    required this.u,
    required this.label,
    required this.iconAsset,
    required this.onTap,
    required this.background,
    required this.borderColor,
    required this.borderWidth,
    required this.textColor,
    required this.iconColor,
    required this.chevronColor,
    this.shadow,
  });

  final double sx;
  final double sy;
  final double u;
  final String label;
  final String iconAsset;
  final VoidCallback? onTap;
  final Color background;
  final Color borderColor;
  final double borderWidth;
  final Color textColor;
  final Color iconColor;
  final Color chevronColor;
  final List<BoxShadow>? shadow;

  @override
  Widget build(BuildContext context) {
    return PressScale(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        height: 70.0 * sy,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(20.0 * u),
          border: Border.all(color: borderColor, width: borderWidth),
          boxShadow: shadow,
        ),
        padding: EdgeInsets.only(left: 18.0 * sx, right: 24.4 * sx),
        child: Row(
          children: [
            SvgPicture.asset(
              iconAsset,
              width: 32.0 * u,
              height: 32.0 * u,
              colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
            ),
            SizedBox(width: 24.0 * sx),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Arial',
                  fontSize: 18.0 * u,
                  height: 20 / 18,
                  letterSpacing: 18.0 * 0.03 * u,
                  fontWeight: FontWeight.w400,
                  color: textColor,
                ),
              ),
            ),
            CustomPaint(
              size: Size(10.3 * u, 15.45 * u),
              painter: _ChevronPainter(
                color: chevronColor,
                strokeWidth: 1.5 * u,
                left: false,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter({
    required this.color,
    required this.strokeWidth,
    required this.left,
  });

  final Color color;
  final double strokeWidth;
  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final path = Path();
    if (left) {
      path.moveTo(size.width * 0.85, size.height * 0.1);
      path.lineTo(size.width * 0.15, size.height * 0.5);
      path.lineTo(size.width * 0.85, size.height * 0.9);
    } else {
      path.moveTo(size.width * 0.15, size.height * 0.1);
      path.lineTo(size.width * 0.85, size.height * 0.5);
      path.lineTo(size.width * 0.15, size.height * 0.9);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ChevronPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.left != left;
}
