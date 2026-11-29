import 'package:flutter/material.dart';
import 'login.dart';
import 'models/user_profile.dart';
import 'settings.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool isRefreshing = false;

  Future<void> refreshProfile() async {
    if (isRefreshing) return;
    setState(() => isRefreshing = true);
    await AppStateScope.of(context).refreshProfile();
    if (!mounted) return;
    setState(() => isRefreshing = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Đã cập nhật thông tin hồ sơ.')),
      );
  }

  void showMessageDialog() {
    String messageText = '';
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Gửi tin nhắn'),
          content: TextFormField(
            maxLines: 3,
            onChanged: (value) => messageText = value,
            decoration: const InputDecoration(
              hintText: 'Nhập nội dung tin nhắn...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                final text = messageText.trim();
                Navigator.pop(dialogContext);
                if (text.isNotEmpty && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Đã gửi tin nhắn thành công.')),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Gửi'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.user;
    final isFollowing = appState.isFollowingProfile;

    final cardColor = AppTheme.cardColor(context);
    final primary = AppTheme.primaryColor(context);
    final softTint = AppTheme.softTintColor(context);
    final headingColor = AppTheme.headingColor(context);
    final secondaryColor = AppTheme.secondaryTextColor(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Hồ sơ cá nhân',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Làm mới hồ sơ',
            onPressed: isRefreshing ? null : refreshProfile,
            icon: isRefreshing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Cài đặt',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Card(
              elevation: 4,
              shadowColor: Colors.black26,
              color: cardColor,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    height: 115,
                    width: double.infinity,
                    child: Image.network(
                      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) {
                        return Container(
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.landscape,
                            color: Colors.white,
                            size: 45,
                          ),
                        );
                      },
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -42),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 43,
                          backgroundColor: cardColor,
                          child: CircleAvatar(
                            radius: 39,
                            backgroundColor: softTint,
                            child: Icon(
                              Icons.person,
                              size: 48,
                              color: primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          user.fullName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: headingColor,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          user.role,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: secondaryColor,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: softTint,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            user.accountRole.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _ProfileStat(value: user.posts, label: 'Bài viết'),
                              _ProfileStat(
                                value: user.formattedFollowers,
                                label: 'Người theo dõi',
                              ),
                              _ProfileStat(
                                value: user.following,
                                label: 'Đang theo dõi',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: SizedBox(
                                  height: 38,
                                  child: ElevatedButton.icon(
                                    onPressed: () {
                                      appState.toggleFollowProfile();
                                      ScaffoldMessenger.of(context)
                                        ..hideCurrentSnackBar()
                                        ..showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              appState.isFollowingProfile
                                                  ? 'Đã theo dõi ${user.fullName}.'
                                                  : 'Đã bỏ theo dõi ${user.fullName}.',
                                            ),
                                          ),
                                        );
                                    },
                                    icon: Icon(
                                      isFollowing
                                          ? Icons.check
                                          : Icons.person_add_alt_1,
                                      size: 16,
                                    ),
                                    label: Text(
                                      isFollowing ? 'Đang theo dõi' : 'Theo dõi',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: isFollowing
                                          ? const Color(0xFF16A36A)
                                          : const Color(0xFF2196F3),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: SizedBox(
                                  height: 38,
                                  child: OutlinedButton.icon(
                                    onPressed: showMessageDialog,
                                    icon: const Icon(
                                      Icons.message_outlined,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Nhắn tin',
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: secondaryColor,
                                      side: BorderSide(color: secondaryColor),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(9),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: SizedBox(
                            width: double.infinity,
                            height: 36,
                            child: OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const SettingsPage(),
                                  ),
                                );
                              },
                              icon: const Icon(
                                Icons.settings_outlined,
                                size: 17,
                              ),
                              label: const Text(
                                'Cài đặt tài khoản',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 38,
                          child: TextButton.icon(
                            onPressed: () {
                              appState.logout();
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                                (route) => false,
                              );
                            },
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.red,
                              size: 17,
                            ),
                            label: const Text(
                              'Đăng xuất',
                              style: TextStyle(color: Colors.red, fontSize: 12),
                            ),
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
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 17,
            color: AppTheme.headingColor(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: AppTheme.secondaryTextColor(context),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
