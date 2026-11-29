import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/product.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/price_formatter.dart';

class ProductDetailPage extends StatefulWidget {
  final Product product;
  final VoidCallback? onAddToCart;
  final VoidCallback? onBuyNow;

  const ProductDetailPage({
    super.key,
    required this.product,
    this.onAddToCart,
    this.onBuyNow,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  final PageController pageController = PageController();

  int currentImage = 0;
  bool showFullDescription = false;

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void handleAddToCart(Product product) {
    if (!product.inStock) return;
    if (widget.onAddToCart != null) {
      widget.onAddToCart!();
    } else {
      AppStateScope.of(context).addToCart(product);
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã thêm "${product.name}" vào giỏ hàng'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void handleBuyNow(Product product) {
    if (!product.inStock) return;
    AppStateScope.of(context).addToCart(product);
    if (widget.onBuyNow != null) {
      widget.onBuyNow!();
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> handleShare(Product product) async {
    final text = '${product.name} - ${formatPrice(product.price)} trên ShopEasy';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Đã sao chép thông tin sản phẩm để chia sẻ.'),
        ),
      );
  }

  Future<void> confirmDeleteProduct(AppState appState, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa sản phẩm'),
          content: Text('Bạn có chắc muốn xóa "${product.name}" không?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Xóa',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    appState.deleteProduct(product.id);
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Đã xóa sản phẩm "${product.name}".')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final product =
        appState.findProductById(widget.product.id) ?? widget.product;
    final images = [product.imageUrl];
    final hasDiscount = product.originalPrice > product.price;
    final isFavorite = appState.isFavorite(product.id);
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = (screenHeight * 0.38).clamp(220.0, 360.0);

    final primary = AppTheme.primaryColor(context);
    final cardColor = AppTheme.cardColor(context);
    final headingColor = AppTheme.headingColor(context);
    final secondaryColor = AppTheme.secondaryTextColor(context);
    final softTint = AppTheme.softTintColor(context);
    final borderColor = AppTheme.borderColor(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết sản phẩm', style: TextStyle(fontSize: 20)),
        actions: [
          if (!appState.isAdmin)
            IconButton(
              tooltip: 'Yêu thích',
              onPressed: () => appState.toggleFavorite(product),
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? Colors.red : headingColor,
              ),
            ),
          IconButton(
            tooltip: 'Chia sẻ',
            onPressed: () => handleShare(product),
            icon: const Icon(Icons.share_outlined),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            color: cardColor,
            child: Column(
              children: [
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: PageView.builder(
                    controller: pageController,
                    itemCount: images.length,
                    onPageChanged: (index) {
                      setState(() {
                        currentImage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.all(20),
                        child: Image.network(
                          images[index],
                          fit: BoxFit.contain,
                          width: double.infinity,
                          errorBuilder: (_, _, _) {
                            return Center(
                              child: Icon(
                                Icons.image_not_supported_outlined,
                                size: 64,
                                color: secondaryColor,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, progress) {
                            if (progress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                if (images.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(images.length, (index) {
                        final selected = currentImage == index;

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: selected ? 20 : 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: selected ? primary : Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        );
                      }),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.circle, size: 7, color: primary),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            color: cardColor,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: softTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.category,
                        style: TextStyle(
                          color: primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: product.inStock
                            ? const Color(0xFF16A36A).withValues(alpha: 0.14)
                            : const Color(0xFFE84D4D).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.inStock ? 'Còn hàng' : 'Hết hàng',
                        style: TextStyle(
                          color: product.inStock
                              ? const Color(0xFF16A36A)
                              : const Color(0xFFE84D4D),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (hasDiscount)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE9E9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Giảm ${product.discountPercent}%',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.3,
                    fontWeight: FontWeight.bold,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFFFB323),
                      size: 21,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      product.rating.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(width: 1, height: 15, color: borderColor),
                    const SizedBox(width: 7),
                    Text(
                      '${product.reviewCount} đánh giá',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    Text(
                      formatPrice(product.price),
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: primary,
                      ),
                    ),
                    if (hasDiscount)
                      Text(
                        formatPrice(product.originalPrice),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Divider(color: borderColor),
                const SizedBox(height: 12),
                Text(
                  'Thông tin sản phẩm',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: headingColor,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.category_outlined,
                      color: secondaryColor,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Danh mục: ',
                      style: TextStyle(color: secondaryColor),
                    ),
                    Expanded(
                      child: Text(
                        product.category,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Mô tả sản phẩm',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                AnimatedCrossFade(
                  duration: const Duration(milliseconds: 200),
                  crossFadeState: showFullDescription
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  firstChild: SizedBox(
                    width: double.infinity,
                    child: Text(
                      product.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: secondaryColor,
                        height: 1.6,
                      ),
                    ),
                  ),
                  secondChild: SizedBox(
                    width: double.infinity,
                    child: Text(
                      product.description,
                      style: TextStyle(
                        color: secondaryColor,
                        height: 1.6,
                      ),
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        showFullDescription = !showFullDescription;
                      });
                    },
                    child: Text(
                      showFullDescription ? 'Thu gọn' : 'Xem thêm',
                      style: TextStyle(
                        color: primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            color: cardColor,
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.local_shipping_outlined,
                  color: Color(0xFF159568),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thông tin giao hàng',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Miễn phí vận chuyển cho đơn từ 500.000 đ.',
                        style: TextStyle(color: secondaryColor, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          decoration: BoxDecoration(
            color: cardColor,
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: appState.isAdmin
              ? Row(
                  children: [
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            confirmDeleteProduct(appState, product),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        label: const Text(
                          'Xóa',
                          style: TextStyle(color: Colors.red),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            appState.toggleProductStock(product.id);
                            ScaffoldMessenger.of(context)
                              ..hideCurrentSnackBar()
                              ..showSnackBar(
                                SnackBar(
                                  content: Text(
                                    !product.inStock
                                        ? 'Đã cập nhật "${product.name}": Còn hàng'
                                        : 'Đã báo "${product.name}": Hết hàng',
                                  ),
                                ),
                              );
                          },
                          icon: Icon(
                            product.inStock
                                ? Icons.remove_shopping_cart_outlined
                                : Icons.inventory_2_outlined,
                          ),
                          label: Text(
                            product.inStock
                                ? 'Báo hết hàng'
                                : 'Báo còn hàng',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: product.inStock
                                ? const Color(0xFFE84D4D)
                                : const Color(0xFF16A36A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : Row(
                  children: [
                    SizedBox(
                      width: 54,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: product.inStock
                            ? () => handleAddToCart(product)
                            : null,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(
                            color: product.inStock ? primary : secondaryColor,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Icon(
                          Icons.add_shopping_cart,
                          color: product.inStock ? primary : secondaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: product.inStock
                              ? () => handleBuyNow(product)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            product.inStock ? 'Mua ngay' : 'Tạm hết hàng',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
