class UserModel {
  final String id;
  final String login;
  final String email;
  final String phone;
  final String name;
  final String avatar;
  final String role;
  final String theme;
  final bool contactVerified;
  final bool isBlocked;
  final int pointsBalance;
  final int experience;
  final int tasksCompleted;
  final double kilometersWalked;

  UserModel({
    required this.id,
    this.login = '',
    required this.email,
    required this.phone,
    required this.name,
    required this.avatar,
    this.role = 'player',
    this.theme = 'light',
    this.contactVerified = false,
    this.isBlocked = false,
    required this.pointsBalance,
    required this.experience,
    required this.tasksCompleted,
    required this.kilometersWalked,
  });

  /// Supports both PocketBase 0.43.3 (`nickname`, `balance`, `avatar_id`, `login`)
  /// and legacy/preview fields (`name`, `points_balance`, `avatar`).
  factory UserModel.fromJson(Map<String, dynamic> json) {
    final nickname = json['nickname']?.toString() ?? '';
    final legacyName = json['name']?.toString() ?? '';
    final balance = json['balance'] ?? json['points_balance'];
    final avatar = json['avatar_id']?.toString() ?? json['avatar']?.toString() ?? '';
    return UserModel(
      id: json['id']?.toString() ?? '',
      login: json['login']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      name: nickname.isNotEmpty ? nickname : legacyName,
      avatar: avatar,
      role: json['role']?.toString() ?? 'player',
      theme: json['theme']?.toString() ?? 'light',
      contactVerified: json['contact_verified'] == true,
      isBlocked: json['is_blocked'] == true,
      pointsBalance: (balance as num?)?.toInt() ?? 0,
      experience: (json['experience'] as num?)?.toInt() ?? 0,
      tasksCompleted: (json['tasks_completed'] as num?)?.toInt() ?? 0,
      kilometersWalked: (json['kilometers_walked'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'login': login,
      'email': email,
      'phone': phone,
      'nickname': name,
      'avatar_id': avatar,
      'role': role,
      'theme': theme,
      'contact_verified': contactVerified,
      'is_blocked': isBlocked,
      'balance': pointsBalance,
      'experience': experience,
      'tasks_completed': tasksCompleted,
      'kilometers_walked': kilometersWalked,
    };
  }
}
