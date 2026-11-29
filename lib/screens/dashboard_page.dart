import 'package:flutter/material.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/price_formatter.dart';

class DashboardPage extends StatefulWidget {
  final bool showAppBar;

  const DashboardPage({super.key, this.showAppBar = true});

  static void showNotifications(BuildContext context, AppState appState) {
    final notifications = appState.notifications;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Thông báo',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    if (appState.unreadNotificationCount > 0)
                      TextButton(
                        onPressed: () {
                          appState.markAllNotificationsRead();
                          Navigator.pop(sheetContext);
                        },
                        child: const Text('Đánh dấu đã đọc'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (notifications.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('Chưa có thông báo nào.'),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: notifications.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (_, index) {
                        final item = notifications[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.softTintColor(context),
                            child: Icon(
                              Icons.notifications_outlined,
                              color: AppTheme.primaryColor(context),
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: item.isRead
                                  ? FontWeight.w500
                                  : FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(item.message),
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

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool showAllOrders = false;
  OrderStatus? statusFilter;

  void showOrderDetailSheet(AppState appState, ShopOrder order) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Đơn hàng ${order.id}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: order.status.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        order.status.label,
                        style: TextStyle(
                          color: order.status.color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _detailRow('Khách hàng', order.customer),
                _detailRow('Số điện thoại', order.phone),
                _detailRow('Địa chỉ', order.address),
                _detailRow('Sản phẩm', order.productSummary),
                _detailRow('Thanh toán', order.paymentMethod),
                _detailRow('Tổng tiền', formatPrice(order.amount)),
                if (order.status == OrderStatus.pending ||
                    order.status == OrderStatus.shipping) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      if (order.status == OrderStatus.pending)
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              appState.updateOrderStatus(
                                order.id,
                                OrderStatus.cancelled,
                              );
                              Navigator.pop(sheetContext);
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                            ),
                            child: const Text('Hủy đơn'),
                          ),
                        ),
                      if (order.status == OrderStatus.pending)
                        const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final nextStatus =
                                order.status == OrderStatus.pending
                                ? OrderStatus.shipping
                                : OrderStatus.delivered;
                            appState.updateOrderStatus(order.id, nextStatus);
                            Navigator.pop(sheetContext);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            order.status == OrderStatus.pending
                                ? 'Giao hàng'
                                : 'Đã nhận hàng',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(color: AppTheme.secondaryTextColor(context)),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    if (!appState.isAdmin) {
      return Scaffold(
        appBar: widget.showAppBar ? AppBar(title: const Text('Tổng quan')) : null,
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Khu vực này chỉ dành cho tài khoản Quản trị viên.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final primary = AppTheme.primaryColor(context);
    final cardColor = AppTheme.cardColor(context);
    final borderColor = AppTheme.borderColor(context);
    final headingColor = AppTheme.headingColor(context);
    final secondaryColor = AppTheme.secondaryTextColor(context);

    final statistics = [
      {
        'title': 'Tổng đơn hàng',
        'value': '${appState.totalOrdersCount}',
        'icon': Icons.shopping_bag_outlined,
        'color': const Color(0xFF244BCB),
      },
      {
        'title': 'Doanh thu',
        'value': formatCompactCurrency(appState.totalRevenue),
        'icon': Icons.account_balance_wallet_outlined,
        'color': const Color(0xFF16A36A),
      },
      {
        'title': 'Sản phẩm',
        'value': '${appState.products.length}',
        'icon': Icons.inventory_2_outlined,
        'color': const Color(0xFFEF9B27),
      },
      {
        'title': 'Khách hàng',
        'value': '${appState.totalCustomersCount}',
        'icon': Icons.people_outline,
        'color': const Color(0xFF8B5CF6),
      },
    ];

    final filteredOrders = statusFilter == null
        ? appState.orders
        : appState.orders.where((o) => o.status == statusFilter).toList();
    final visibleOrders = showAllOrders
        ? filteredOrders
        : filteredOrders.take(4).toList();

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text(
                'Tổng quan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              actions: [
                IconButton(
                  tooltip: 'Thông báo',
                  onPressed: () =>
                      DashboardPage.showNotifications(context, appState),
                  icon: Badge(
                    label: Text('${appState.unreadNotificationCount}'),
                    isLabelVisible: appState.unreadNotificationCount > 0,
                    child: const Icon(Icons.notifications_none),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Xin chào, ${appState.user.fullName}!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: headingColor,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Đây là tình hình cửa hàng của bạn hôm nay.',
              style: TextStyle(color: secondaryColor),
            ),
            const SizedBox(height: 22),
            const Text(
              'Thống kê tổng quan',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 800 ? 4 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: statistics.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: columns == 4 ? 1.35 : 1.4,
                  ),
                  itemBuilder: (context, index) {
                    final item = statistics[index];
                    final color = item['color'] as Color;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            radius: 19,
                            backgroundColor: color.withValues(alpha: 0.12),
                            child: Icon(
                              item['icon'] as IconData,
                              color: color,
                              size: 21,
                            ),
                          ),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              item['value'] as String,
                              style: TextStyle(
                                fontSize: 23,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ),
                          Text(
                            item['title'] as String,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryColor,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Đơn hàng gần đây',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => showAllOrders = !showAllOrders);
                  },
                  child: Text(showAllOrders ? 'Thu gọn' : 'Xem tất cả'),
                ),
              ],
            ),
            if (showAllOrders) ...[
              SizedBox(
                height: 42,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _statusChip('Tất cả', null),
                    const SizedBox(width: 8),
                    ...OrderStatus.values.map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _statusChip(s.label, s),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
            ] else
              const SizedBox(height: 8),
            if (visibleOrders.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Text(
                  'Không có đơn hàng nào ở trạng thái này.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondaryColor),
                ),
              )
            else
              ...visibleOrders.map((order) {
                final color = order.status.color;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => showOrderDetailSheet(appState, order),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.shopping_bag_outlined,
                              color: primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.id,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  order.customer,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryColor,
                                  ),
                                ),
                                Text(
                                  order.productSummary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: secondaryColor,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  formatPrice(order.amount),
                                  style: TextStyle(
                                    color: primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              order.status.label,
                              style: TextStyle(
                                color: color,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, OrderStatus? value) {
    final selected = statusFilter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.primary,
      backgroundColor: AppTheme.cardColor(context),
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: AppTheme.borderColor(context)),
      onSelected: (_) => setState(() => statusFilter = value),
    );
  }
}
