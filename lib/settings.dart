import 'package:flutter/material.dart';
import 'login.dart';
import 'profile.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

class SettingsPage extends StatefulWidget {
  final bool showAppBar;

  const SettingsPage({super.key, this.showAppBar = true});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  void showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void chooseOption(
    String title,
    List<String> options,
    String current,
    ValueChanged<String> onSelected,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        final primary = AppTheme.primaryColor(sheetContext);
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ...options.map(
                (option) => ListTile(
                  title: Text(option),
                  trailing: option == current
                      ? Icon(Icons.check, color: primary)
                      : null,
                  onTap: () {
                    onSelected(option);
                    Navigator.pop(sheetContext);
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  void showEditProfileDialog(AppState appState) {
    String fullName = appState.user.fullName;
    String role = appState.user.role;
    String email = appState.user.email;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Thông tin cá nhân'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  initialValue: fullName,
                  onChanged: (value) => fullName = value,
                  decoration: const InputDecoration(labelText: 'Họ và tên'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: role,
                  onChanged: (value) => role = value,
                  decoration: const InputDecoration(
                    labelText: 'Nghề nghiệp / Vai trò',
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  initialValue: email,
                  onChanged: (value) => email = value,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () {
                if (fullName.trim().isEmpty || email.trim().isEmpty) {
                  showMessage('Vui lòng nhập đầy đủ họ tên và email');
                  return;
                }
                appState.updateProfile(
                  fullName: fullName,
                  role: role,
                  email: email,
                );
                Navigator.pop(dialogContext);
                showMessage('Đã cập nhật thông tin cá nhân.');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Lưu'),
            ),
          ],
        );
      },
    );
  }

  void showChangePasswordDialog(AppState appState) {
    String currentPassword = '';
    String newPassword = '';
    String confirmPassword = '';
    String? errorText;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Bảo mật tài khoản'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      obscureText: true,
                      onChanged: (value) => currentPassword = value,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu hiện tại',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      obscureText: true,
                      onChanged: (value) => newPassword = value,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu mới',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      obscureText: true,
                      onChanged: (value) => confirmPassword = value,
                      decoration: const InputDecoration(
                        labelText: 'Xác nhận mật khẩu mới',
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (newPassword.length < 6) {
                      setDialogState(() {
                        errorText = 'Mật khẩu mới phải có ít nhất 6 ký tự.';
                      });
                      return;
                    }
                    if (newPassword != confirmPassword) {
                      setDialogState(() {
                        errorText = 'Mật khẩu xác nhận không khớp.';
                      });
                      return;
                    }
                    final changed = appState.changePassword(
                      currentPassword: currentPassword,
                      newPassword: newPassword,
                    );
                    if (!changed) {
                      setDialogState(() {
                        errorText = 'Mật khẩu hiện tại không đúng.';
                      });
                      return;
                    }
                    Navigator.pop(dialogContext);
                    showMessage('Đã đổi mật khẩu thành công.');
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Cập nhật'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showLogoutDialog(AppState appState) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận đăng xuất'),
          content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                appState.logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              },
              child: const Text(
                'Đăng xuất',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppTheme.secondaryTextColor(context),
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget settingCard(List<Widget> children) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: AppTheme.cardColor(context),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Column(children: children),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.user;
    final primary = AppTheme.primaryColor(context);
    final softTint = AppTheme.softTintColor(context);

    return Scaffold(
      appBar: widget.showAppBar ? AppBar(title: const Text('Cài đặt')) : null,
      body: ListView(
        children: [
          sectionTitle('TÀI KHOẢN'),
          settingCard([
            ListTile(
              leading: CircleAvatar(
                backgroundColor: softTint,
                child: Icon(Icons.person, color: primary),
              ),
              title: Text(
                user.fullName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(user.email),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.account_circle_outlined),
              title: const Text('Hồ sơ cá nhân'),
              subtitle: const Text('Xem trang hồ sơ của bạn'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ProfilePage()),
                );
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: const Text('Thông tin cá nhân'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showEditProfileDialog(appState),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: const Text('Bảo mật tài khoản'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showChangePasswordDialog(appState),
            ),
          ]),
          sectionTitle('TÙY CHỈNH'),
          settingCard([
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text('Nhận thông báo'),
              value: appState.notificationsEnabled,
              onChanged: (value) {
                appState.setNotificationsEnabled(value);
                showMessage(value ? 'Đã bật thông báo' : 'Đã tắt thông báo');
              },
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Chế độ tối'),
              value: appState.darkMode,
              onChanged: appState.setDarkMode,
            ),
            const Divider(height: 1),
            SwitchListTile(
              secondary: const Icon(Icons.remember_me_outlined),
              title: const Text('Nhớ đăng nhập'),
              value: appState.rememberLogin,
              onChanged: (value) {
                appState.setRememberLogin(value);
                showMessage(
                  value ? 'Đã bật nhớ đăng nhập' : 'Đã tắt nhớ đăng nhập',
                );
              },
            ),
          ]),
          sectionTitle('ỨNG DỤNG'),
          settingCard([
            ListTile(
              leading: const Icon(Icons.language_outlined),
              title: const Text('Ngôn ngữ'),
              subtitle: Text(appState.language),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => chooseOption(
                'Chọn ngôn ngữ',
                ['Tiếng Việt', 'English', '日本語'],
                appState.language,
                (value) {
                  appState.setLanguage(value);
                  showMessage('Đã chọn ngôn ngữ: $value');
                },
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.text_fields),
              title: const Text('Cỡ chữ'),
              subtitle: Text(appState.fontSize),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => chooseOption(
                'Chọn cỡ chữ',
                ['Nhỏ', 'Vừa', 'Lớn'],
                appState.fontSize,
                appState.setFontSize,
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Về ứng dụng'),
              subtitle: const Text('ShopEasy phiên bản 1.0.0'),
              onTap: () {
                showAboutDialog(
                  context: context,
                  applicationName: 'ShopEasy',
                  applicationVersion: '1.0.0',
                  applicationLegalese: 'Ứng dụng thực hành Flutter.',
                );
              },
            ),
          ]),
          Padding(
            padding: const EdgeInsets.all(20),
            child: OutlinedButton.icon(
              onPressed: () => showLogoutDialog(appState),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
