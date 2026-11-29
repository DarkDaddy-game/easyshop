import 'package:flutter/material.dart';
import '../login.dart';
import '../models/order.dart';
import '../models/user_profile.dart';
import '../profile.dart';
import '../settings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/price_formatter.dart';
import 'dashboard_page.dart';
import 'product_detail_page.dart';

class PersonalPage extends StatelessWidget {
  final bool showAppBar;
  final VoidCallback? onOpenSettingsTab;
  final VoidCallback? onOpenDashboardTab;

  const PersonalPage({
    super.key,
    this.showAppBar = true,
    this.onOpenSettingsTab,
    this.onOpenDashboardTab,
  });

  void openPage(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void showMyOrdersSheet(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final myOrders = appState.myOrders;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Đơn hàng của tôi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (myOrders.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text('Bạn chưa có đơn hàng nào.'),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: myOrders.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (_, index) {
                            final order = myOrders[index];
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor:
                                    order.status.color.withValues(alpha: 0.12),
                                child: Icon(
                                  Icons.receipt_long_outlined,
                                  color: order.status.color,
                                ),
                              ),
                              title: Text(
                                '${order.id} • ${order.status.label}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${order.productSummary}\n${formatPrice(order.amount)}',
                              ),
                              isThreeLine: true,
                              trailing: order.status == OrderStatus.pending
                                  ? TextButton(
                                      onPressed: () {
                                        appState.updateOrderStatus(
                                          order.id,
                                          OrderStatus.cancelled,
                                        );
                                        setSheetState(() {});
                                      },
                                      child: const Text(
                                        'Hủy',
                                        style: TextStyle(color: Colors.red),
                                      ),
                                    )
                                  : null,
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showFavoritesSheet(BuildContext context, AppState appState) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final favorites = appState.favoriteProducts;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sản phẩm yêu thích',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (favorites.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('Bạn chưa lưu sản phẩm yêu thích nào.'),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: favorites.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final product = favorites[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              product.imageUrl,
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.image_not_supported_outlined,
                              ),
                            ),
                          ),
                          title: Text(
                            product.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            formatPrice(product.price),
                            style: TextStyle(
                              color: AppTheme.primaryColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.favorite, color: Colors.red),
                            onPressed: () {
                              appState.toggleFavorite(product);
                              if (appState.favoriteCount == 0) {
                                Navigator.pop(sheetContext);
                              }
                            },
                          ),
                          onTap: () {
                            Navigator.pop(sheetContext);
                            openPage(
                              context,
                              ProductDetailPage(product: product),
                            );
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget menuItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      color: AppTheme.cardColor(context),
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: color.withAlpha(25),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 25),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final user = appState.user;
    final secondaryColor = AppTheme.secondaryTextColor(context);
    final cardColor = AppTheme.cardColor(context);

    return Scaffold(
      appBar: showAppBar
          ? AppBar(
              title: const Text(
                'Cá nhân',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3977F6), Color(0xFF244BCB)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Icon(
                    appState.isAdmin
                        ? Icons.admin_panel_settings
                        : Icons.person,
                    size: 44,
                    color: const Color(0xFF244BCB),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  appState.isLoggedIn ? user.fullName : 'Không gian của bạn',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    user.accountRole.label,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  appState.isLoggedIn
                      ? '${user.role} • ${user.email}'
                      : 'Đăng nhập để quản lý hồ sơ và tài khoản ShopEasy',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'TÀI KHOẢN',
            style: TextStyle(
              color: secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          menuItem(
            context,
            title: 'Hồ sơ cá nhân',
            subtitle: 'Xem trang hồ sơ của bạn',
            icon: Icons.account_circle_outlined,
            color: const Color(0xFF159568),
            onTap: () => openPage(context, const ProfilePage()),
          ),
          if (appState.isAdmin)
            menuItem(
              context,
              title: 'Tổng quan & Quản lý đơn',
              subtitle: '${appState.orders.length} đơn hàng • Thống kê cửa hàng',
              icon: Icons.dashboard_outlined,
              color: const Color(0xFF356AE6),
              onTap: () {
                if (onOpenDashboardTab != null) {
                  onOpenDashboardTab!();
                } else {
                  openPage(context, const DashboardPage());
                }
              },
            )
          else ...[
            menuItem(
              context,
              title: 'Đơn hàng của tôi',
              subtitle: '${appState.myOrders.length} đơn hàng đã đặt',
              icon: Icons.receipt_long_outlined,
              color: const Color(0xFF356AE6),
              onTap: () => showMyOrdersSheet(context, appState),
            ),
            menuItem(
              context,
              title: 'Sản phẩm yêu thích',
              subtitle: '${appState.favoriteCount} sản phẩm đã lưu',
              icon: Icons.favorite_border,
              color: const Color(0xFFE84D4D),
              onTap: () => showFavoritesSheet(context, appState),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'CÀI ĐẶT',
            style: TextStyle(
              color: secondaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          menuItem(
            context,
            title: 'Cài đặt cá nhân',
            subtitle: 'Thông tin, bảo mật và thông báo',
            icon: Icons.settings_outlined,
            color: const Color(0xFF8B5CF6),
            onTap: () {
              if (onOpenSettingsTab != null) {
                onOpenSettingsTab!();
              } else {
                openPage(context, const SettingsPage());
              }
            },
          ),
          menuItem(
            context,
            title: appState.isLoggedIn ? 'Đăng xuất' : 'Đăng nhập',
            subtitle: appState.isLoggedIn
                ? 'Thoát khỏi tài khoản hiện tại'
                : 'Truy cập tài khoản cá nhân',
            icon: appState.isLoggedIn
                ? Icons.logout_rounded
                : Icons.login_rounded,
            color: appState.isLoggedIn
                ? const Color(0xFFE34B4B)
                : const Color(0xFF244BCB),
            onTap: () {
              if (appState.isLoggedIn) {
                appState.logout();
              }
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF159568),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Bảo vệ tài khoản',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Không chia sẻ mật khẩu với người khác.',
                        style: TextStyle(color: secondaryColor, height: 1.4),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
