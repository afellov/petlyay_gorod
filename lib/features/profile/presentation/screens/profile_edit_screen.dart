import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/features/auth/data/repositories/auth_repository.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({
    super.key,
    required this.onBack,
    required this.onLogout,
  });
  final VoidCallback onBack;
  final VoidCallback onLogout;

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

  Future<void> _changePassword() async {
    final oldPassword = TextEditingController();
    final newPassword = TextEditingController();
    final confirmPassword = TextEditingController();
    final changed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Изменить пароль'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: oldPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Текущий пароль'),
            ),
            TextField(
              controller: newPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Новый пароль'),
            ),
            TextField(
              controller: confirmPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Повторите пароль'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
    if (changed == true && mounted) {
      if (oldPassword.text.isEmpty ||
          newPassword.text.length < 8 ||
          newPassword.text != confirmPassword.text) {
        _message(
          'Проверьте текущий пароль и повтор нового пароля (от 8 символов).',
        );
      } else {
        try {
          await _repository.changePassword(
            oldPassword: oldPassword.text,
            newPassword: newPassword.text,
          );
          if (mounted) _message('Пароль изменён.');
        } catch (error) {
          if (mounted) _message('Не удалось изменить пароль: ${_error(error)}');
        }
      }
    }
    oldPassword.dispose();
    newPassword.dispose();
    confirmPassword.dispose();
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

  @override
  Widget build(BuildContext context) {
    final visuals = AppVisuals.of(context);
    final outline = visuals.dark
        ? const Color(0xFF776F76)
        : const Color(0xFF979797);
    return Scaffold(
      backgroundColor: visuals.page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ДАННЫЕ'),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 8, 32, 145),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _backButton(visuals),
                      const SizedBox(height: 18),
                      _field(
                        'Имя',
                        Icons.person_outline,
                        _name,
                        TextInputType.name,
                        outline,
                        visuals,
                      ),
                      const SizedBox(height: 10),
                      _field(
                        'Email',
                        Icons.mail_outline,
                        _email,
                        TextInputType.emailAddress,
                        outline,
                        visuals,
                      ),
                      if (_emailPending)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            'Подтвердите новый адрес по ссылке из письма.',
                            style: TextStyle(
                              color: visuals.accentText,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      const SizedBox(height: 10),
                      _field(
                        'Телефон',
                        Icons.phone_in_talk_outlined,
                        _phone,
                        TextInputType.phone,
                        outline,
                        visuals,
                      ),
                      if (_dirty) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: FilledButton(
                            onPressed: _saving ? null : _save,
                            child: _saving
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text('Сохранить изменения'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      _actionRow(
                        'Изменить пароль',
                        Icons.lock_outline,
                        _changePassword,
                        visuals,
                      ),
                      const SizedBox(height: 16),
                      _actionRow(
                        'Выйти из аккаунта',
                        Icons.logout,
                        _logout,
                        visuals,
                        danger: true,
                      ),
                      const SizedBox(height: 8),
                      _actionRow(
                        'Удалить аккаунт',
                        Icons.delete_outline,
                        _deleteAccount,
                        visuals,
                        danger: true,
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

  Widget _backButton(AppVisuals visuals) => Material(
    color: visuals.dark ? const Color(0xFF2D2530) : Colors.white,
    borderRadius: BorderRadius.circular(6),
    elevation: visuals.dark ? 0 : 2,
    child: InkWell(
      onTap: _back,
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        width: 32,
        height: 32,
        child: Icon(
          Icons.arrow_back_ios_new_rounded,
          size: 20,
          color: visuals.heading,
        ),
      ),
    ),
  );

  Widget _field(
    String label,
    IconData icon,
    TextEditingController controller,
    TextInputType keyboardType,
    Color outline,
    AppVisuals visuals,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 3),
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: visuals.heading),
          ),
        ),
        SizedBox(
          height: 52,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _save(),
            style: TextStyle(fontSize: 14, color: visuals.heading),
            decoration: InputDecoration(
              filled: true,
              fillColor: visuals.card,
              prefixIcon: Icon(icon, size: 22, color: outline),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide(color: outline, width: .8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: AppVisuals.accent),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _actionRow(
    String label,
    IconData icon,
    VoidCallback onTap,
    AppVisuals visuals, {
    bool danger = false,
  }) {
    final color = danger
        ? (visuals.dark ? const Color(0xFFFF6565) : const Color(0xFFE00000))
        : visuals.heading;
    return Material(
      color: danger
          ? (visuals.dark ? const Color(0xFF4A222B) : const Color(0xFFF9DCDD))
          : visuals.card,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: danger
              ? color
              : (visuals.dark
                    ? const Color(0xFF776F76)
                    : const Color(0xFF979797)),
          width: danger ? 1.2 : .8,
        ),
        borderRadius: BorderRadius.circular(13),
      ),
      child: InkWell(
        onTap: _saving ? null : onTap,
        borderRadius: BorderRadius.circular(13),
        child: SizedBox(
          height: 52,
          child: Row(
            children: [
              const SizedBox(width: 14),
              Icon(
                icon,
                size: 22,
                color: danger ? color : const Color(0xFF888888),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(color: color, fontSize: 14),
                ),
              ),
              Icon(Icons.chevron_right, color: color, size: 22),
              const SizedBox(width: 14),
            ],
          ),
        ),
      ),
    );
  }
}
