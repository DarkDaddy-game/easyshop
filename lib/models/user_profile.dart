enum UserRole { customer, admin }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:
        return 'Quản trị viên';
      case UserRole.customer:
        return 'Khách hàng';
    }
  }
}

class UserProfile {
  final String username;
  final String fullName;
  final String role;
  final String email;
  final String posts;
  final int followersCount;
  final String following;
  final UserRole accountRole;

  const UserProfile({
    required this.username,
    required this.fullName,
    required this.role,
    required this.email,
    required this.posts,
    required this.followersCount,
    required this.following,
    this.accountRole = UserRole.customer,
  });

  bool get isAdmin => accountRole == UserRole.admin;

  String get formattedFollowers {
    if (followersCount >= 1000) {
      final k = followersCount / 1000;
      return k == k.roundToDouble()
          ? '${k.toInt()}K'
          : '${k.toStringAsFixed(1)}K';
    }
    return '$followersCount';
  }

  UserProfile copyWith({
    String? username,
    String? fullName,
    String? role,
    String? email,
    String? posts,
    int? followersCount,
    String? following,
    UserRole? accountRole,
  }) {
    return UserProfile(
      username: username ?? this.username,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      email: email ?? this.email,
      posts: posts ?? this.posts,
      followersCount: followersCount ?? this.followersCount,
      following: following ?? this.following,
      accountRole: accountRole ?? this.accountRole,
    );
  }
}
