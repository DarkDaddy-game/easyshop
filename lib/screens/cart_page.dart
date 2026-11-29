import 'package:flutter/material.dart';
import '../models/order.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/price_formatter.dart';

class CartPage extends StatefulWidget {
  final bool showAppBar;
  final VoidCallback? onContinueShopping;
  final VoidCallback? onViewOrders;

  const CartPage({
    super.key,
    this.showAppBar = true,
    this.onContinueShopping,
    this.onViewOrders,
  });

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  Future<void> showCheckoutSheet(AppState appState) async {
    String customerName = appState.user.fullName;
    String phone = '0901 234 567';
    String address = '77 Nguyễn Huệ, TP. Huế';
    String paymentMethod = 'Thanh toán khi nhận hàng (COD)';
    String? errorText;

    final ShopOrder? createdOrder = await showModalBottomSheet<ShopOrder>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final primary = AppTheme.primaryColor(sheetContext);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                18,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Xác nhận đặt hàng',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: customerName,
                      onChanged: (value) => customerName = value,
                      decoration: InputDecoration(
                        labelText: 'Người nhận',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: phone,
                      onChanged: (value) => phone = value,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Số điện thoại',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      initialValue: address,
                      onChanged: (value) => address = value,
                      decoration: InputDecoration(
                        labelText: 'Địa chỉ giao hàng',
                        prefixIcon: const Icon(Icons.location_on_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: paymentMethod,
                      decoration: InputDecoration(
                        labelText: 'Phương thức thanh toán',
                        prefixIcon: const Icon(Icons.payments_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Thanh toán khi nhận hàng (COD)',
                          child: Text('Thanh toán khi nhận hàng (COD)'),
                        ),
                        DropdownMenuItem(
                          value: 'Chuyển khoản ngân hàng',
                          child: Text('Chuyển khoản ngân hàng'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => paymentMethod = value);
                        }
                      },
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Tổng thanh toán',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          formatPrice(appState.cartTotal),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          if (customerName.trim().isEmpty ||
                              phone.trim().isEmpty ||
                              address.trim().isEmpty) {
                            setSheetState(() {
                              errorText =
                                  'Vui lòng nhập đầy đủ thông tin nhận hàng.';
                            });
                            return;
                          }

                          final order = appState.placeOrder(
                            customerName: customerName,
                            phone: phone,
                            address: address,
                            paymentMethod: paymentMethod,
                          );
                          Navigator.pop(sheetContext, order);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Đặt hàng ngay',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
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

    if (createdOrder == null || !mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF16A36A),
            size: 52,
          ),
          title: const Text('Đặt hàng thành công'),
          content: Text(
            'Đơn hàng ${createdOrder.id} (${formatPrice(createdOrder.amount)}) đã được ghi nhận.',
            textAlign: TextAlign.center,
          ),
          actions: [
            if (widget.onViewOrders != null)
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                  widget.onViewOrders!.call();
                },
                child: const Text('Xem đơn hàng'),
              ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                widget.onContinueShopping?.call();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Tiếp tục mua sắm'),
            ),
          ],
        );
      },
    );
  }

  Widget buildProductItem(AppState appState, CartItem item) {
    final product = item.product;
    final quantity = item.quantity;
    final cardColor = AppTheme.cardColor(context);
    final primary = AppTheme.primaryColor(context);
    final softTint = AppTheme.softTintColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dismissible(
      key: ValueKey(product.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
      ),
      onDismissed: (_) => appState.removeFromCart(product),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  product.imageUrl,
                  width: 75,
                  height: 75,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return Container(
                      width: 75,
                      height: 75,
                      color: isDark
                          ? const Color(0xFF334155)
                          : Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.grey,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      formatPrice(product.price),
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        quantityButton(
                          icon: Icons.remove,
                          backgroundColor: softTint,
                          onPressed: () =>
                              appState.updateCartQuantity(product, -1),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 13),
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        quantityButton(
                          icon: Icons.add,
                          backgroundColor: softTint,
                          onPressed: () =>
                              appState.updateCartQuantity(product, 1),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Xóa sản phẩm',
                onPressed: () => appState.removeFromCart(product),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget quantityButton({
    required IconData icon,
    required Color backgroundColor,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 28,
        height: 27,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Icon(icon, size: 17),
      ),
    );
  }

  Widget buildSummary(AppState appState) {
    final subtotal = appState.cartSubtotal;
    final shipping = appState.cartShipping;
    final total = appState.cartTotal;
    final cardColor = AppTheme.cardColor(context);
    final primary = AppTheme.primaryColor(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            summaryRow('Tạm tính', formatPrice(subtotal)),
            const SizedBox(height: 10),
            summaryRow(
              'Phí vận chuyển',
              shipping == 0 ? 'Miễn phí' : formatPrice(shipping),
              valueColor: shipping == 0 ? Colors.green : null,
            ),
            const Divider(height: 22),
            summaryRow(
              'Tổng thanh toán',
              formatPrice(total),
              isBold: true,
              valueColor: primary,
            ),
            if (subtotal < AppState.freeShippingThreshold && subtotal > 0) ...[
              const SizedBox(height: 10),
              Text(
                'Mua thêm ${formatPrice(AppState.freeShippingThreshold - subtotal)} để được miễn phí vận chuyển',
                style: const TextStyle(color: Colors.orange, fontSize: 12),
              ),
            ],
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => showCheckoutSheet(appState),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Tiến hành thanh toán',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget summaryRow(
    String title,
    String value, {
    bool isBold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isBold ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget buildEmptyCart() {
    final secondaryColor = AppTheme.secondaryTextColor(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 85,
              color: secondaryColor.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            const Text(
              'Giỏ hàng của bạn đang trống',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Hãy khám phá sản phẩm và thêm vào giỏ hàng nhé!',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondaryColor),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed:
                  widget.onContinueShopping ??
                  () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Hãy chọn tab Sản phẩm để mua sắm.'),
                      ),
                    );
                  },
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Tiếp tục mua sắm'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final items = appState.cartItems;

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: const Text(
                'Giỏ hàng',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
      body: items.isEmpty
          ? buildEmptyCart()
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return buildProductItem(appState, items[index]);
                    },
                  ),
                ),
                buildSummary(appState),
              ],
            ),
    );
  }
}
