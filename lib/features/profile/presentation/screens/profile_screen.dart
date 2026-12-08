import 'package:flutter/material.dart';
import 'package:walk_city/core/layout/app_responsive.dart';
import 'package:walk_city/core/network/pb_client.dart';
import 'package:walk_city/core/widgets/custom_app_bar.dart';
import 'package:walk_city/core/widgets/custom_bottom_nav_bar.dart';
import 'package:walk_city/core/theme/app_visuals.dart';
import 'package:walk_city/features/auth/presentation/screens/login_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/profile_avatar_edit_screen.dart';
import 'package:walk_city/features/profile/presentation/screens/support_chat_screen.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_action_buttons.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_avatar_header.dart';
import 'package:walk_city/features/profile/presentation/widgets/profile_stats_card.dart';
import 'package:walk_city/features/profile/presentation/widgets/rating_widgets.dart';
import 'package:walk_city/features/qr/presentation/screens/qr_code_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.onShowRating,
    required this.onEditData,
  });

  final VoidCallback onShowRating;
  final VoidCallback onEditData;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _open(Widget screen) async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Future<void> _logout() async {
    await PbClient.clearAuthSession();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pb = PbClient.instance;
    final user = pb.authStore.record;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Войдите в аккаунт, чтобы открыть профиль.')),
      );
    }

    final name = user.getStringValue('name');
    final email = user.getStringValue('email');
    final phone = user.getStringValue('phone');
    final username = email.isNotEmpty
        ? email.split('@').first
        : phone.isNotEmpty
        ? phone
        : 'user';
    final avatarName = user.getStringValue('avatar');
    final avatarUrl = avatarName.isEmpty
        ? null
        : pb.files.getUrl(user, avatarName).toString();
    final points = user.getIntValue('points_balance');
    final tasksCompleted = user.getIntValue('tasks_completed');
    final kilometersWalked = user.getDoubleValue('kilometers_walked');
    final colors = Theme.of(context).colorScheme;
    final r = AppResponsive(context);
    final sidePad = r.screenWidth <= 500 ? r.x(24) : 24.0;

    return Scaffold(
      backgroundColor: AppVisuals.of(context).page,
      body: Stack(
        children: [
          const AppPageBackground(),
          Column(
            children: [
              const CustomAppBar(title: 'ПРОФИЛЬ'),
              Expanded(
                child: SafeArea(
                  top: false,
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      sidePad,
                      r.y(24),
                      sidePad,
                      BottomNavClearance.of(context) + r.y(14),
                    ),
                    child: Column(
                      children: [
                        ProfileAvatarHeader(
                          name: name.isEmpty ? 'Пользователь' : name,
                          username: username,
                          avatarUrl: avatarUrl,
                        ),
                        SizedBox(height: r.y(12)),
                        ProfileActionButtons(
                          onEditPhoto: () =>
                              _open(const ProfileAvatarEditScreen()),
                          onEditData: widget.onEditData,
                          onQr: () => _open(const QrCodeScreen()),
                          onSupport: () => _open(const SupportChatScreen()),
                        ),
                        SizedBox(height: r.y(16)),
                        Card(
                          child: ListTile(
                            leading: Icon(
                              Icons.stars_rounded,
                              color: colors.primary,
                            ),
                            title: Text(
                              'Баллы',
                              style: TextStyle(fontSize: r.f(15)),
                            ),
                            trailing: Text(
                              '$points',
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(fontSize: r.f(20)),
                            ),
                          ),
                        ),
                        SizedBox(height: r.y(12)),
                        ProfileStatsCard(
                          tasksCompleted: tasksCompleted,
                          kmPassed: kilometersWalked,
                        ),
                        SizedBox(height: r.y(24)),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: r.x(10)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Рейтинг',
                                  style: TextStyle(
                                    fontFamily: 'Arial',
                                    color: AppVisuals.of(context).heading,
                                    fontSize: r.f(17),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: widget.onShowRating,
                                behavior: HitTestBehavior.opaque,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Смотреть весь рейтинг',
                                      style: TextStyle(
                                        fontFamily: 'Arial',
                                        fontSize: r.f(12),
                                        fontWeight: FontWeight.w700,
                                        color: ratingAccent,
                                      ),
                                    ),
                                    SizedBox(width: r.x(4)),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      size: r.s(9),
                                      color: ratingAccent,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.y(12)),
                        const RatingPreview(),
                        SizedBox(height: r.y(20)),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _logout,
                            icon: const Icon(Icons.logout),
                            label: const Text('Выйти из аккаунта'),
                          ),
                        ),
                      ],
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
