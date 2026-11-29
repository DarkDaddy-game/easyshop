import 'package:flutter/material.dart';

import '../models/product.dart';
import '../settings.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import 'cart_page.dart';
import 'dashboard_page.dart';
import 'personal_page.dart';
import 'product_detail_page.dart';

enum _ProductSort { defaultOrder, priceAsc, priceDesc, ratingDesc }

class ProductListPage extends StatefulWidget {
  const ProductListPage({super.key});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final TextEditingController searchController = TextEditingController();

  String selectedCategory = 'Tất cả';
  String searchText = '';
  int selectedTab = 0;
  _ProductSort sortOption = _ProductSort.defaultOrder;

  List<String> categoriesFor(List<Product> products) => [
    'Tất cả',
    ...products.map((product) => product.category).toSet(),
  ];

  List<Product> filteredProductsFrom(List<Product> source) {
    final results = source.where((product) {
      final categoryMatches =
          selectedCategory == 'Tất cả' || product.category == selectedCategory;

      final searchMatches = product.name.toLowerCase().contains(
        searchText.toLowerCase().trim(),
      );

      return categoryMatches && searchMatches;
    }).toList();

    switch (sortOption) {
      case _ProductSort.priceAsc:
        results.sort((a, b) => a.price.compareTo(b.price));
      case _ProductSort.priceDesc:
        results.sort((a, b) => b.price.compareTo(a.price));
      case _ProductSort.ratingDesc:
        results.sort((a, b) => b.rating.compareTo(a.rating));
      case _ProductSort.defaultOrder:
        break;
    }

    return results;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void selectTab(int index) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() => selectedTab = index);
  }

  void addProductToCart(Product product) {
    if (!product.inStock) return;
    final appState = AppStateScope.of(context);
    appState.addToCart(product);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Đã thêm "${product.name}" vào giỏ hàng'),
          duration: const Duration(seconds: 2),
          action: SnackBarAction(
            label: 'Xem giỏ',
            onPressed: () {
              if (mounted) {
                selectTab(1);
              }
            },
          ),
        ),
      );
  }

  void toggleStock(AppState appState, Product product) {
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
          duration: const Duration(seconds: 2),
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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Đã xóa sản phẩm "${product.name}".')),
      );
  }

  Future<void> showAddProductSheet(AppState appState) async {
    String name = '';
    String category = 'Điện tử';
    String priceText = '';
    String originalPriceText = '';
    String imageUrl = '';
    String description = '';
    bool inStock = true;
    String? errorText;

    final created = await showModalBottomSheet<Product>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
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
                          'Thêm sản phẩm mới',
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
                      onChanged: (value) => name = value,
                      decoration: InputDecoration(
                        labelText: 'Tên sản phẩm *',
                        prefixIcon: const Icon(Icons.shopping_bag_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: InputDecoration(
                        labelText: 'Danh mục',
                        prefixIcon: const Icon(Icons.category_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Điện tử',
                          child: Text('Điện tử'),
                        ),
                        DropdownMenuItem(
                          value: 'Thời trang',
                          child: Text('Thời trang'),
                        ),
                        DropdownMenuItem(
                          value: 'Phụ kiện',
                          child: Text('Phụ kiện'),
                        ),
                        DropdownMenuItem(
                          value: 'Gia dụng',
                          child: Text('Gia dụng'),
                        ),
                        DropdownMenuItem(
                          value: 'Khác',
                          child: Text('Khác'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => category = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            keyboardType: TextInputType.number,
                            onChanged: (value) => priceText = value,
                            decoration: InputDecoration(
                              labelText: 'Giá bán (đ) *',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            keyboardType: TextInputType.number,
                            onChanged: (value) => originalPriceText = value,
                            decoration: InputDecoration(
                              labelText: 'Giá gốc (đ)',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      onChanged: (value) => imageUrl = value,
                      decoration: InputDecoration(
                        labelText: 'URL hình ảnh (tùy chọn)',
                        prefixIcon: const Icon(Icons.image_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      maxLines: 2,
                      onChanged: (value) => description = value,
                      decoration: InputDecoration(
                        labelText: 'Mô tả sản phẩm',
                        prefixIcon: const Icon(Icons.description_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Trạng thái còn hàng'),
                      value: inStock,
                      onChanged: (value) {
                        setSheetState(() => inStock = value);
                      },
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        errorText!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          final parsedPrice = double.tryParse(
                            priceText.replaceAll('.', '').trim(),
                          );
                          final parsedOriginal = double.tryParse(
                            originalPriceText.replaceAll('.', '').trim(),
                          );

                          if (name.trim().isEmpty) {
                            setSheetState(() {
                              errorText = 'Vui lòng nhập tên sản phẩm.';
                            });
                            return;
                          }
                          if (parsedPrice == null || parsedPrice <= 0) {
                            setSheetState(() {
                              errorText = 'Vui lòng nhập giá bán hợp lệ.';
                            });
                            return;
                          }

                          final product = appState.addProduct(
                            name: name,
                            category: category,
                            price: parsedPrice,
                            originalPrice: parsedOriginal,
                            imageUrl: imageUrl,
                            description: description,
                            inStock: inStock,
                          );
                          Navigator.pop(sheetContext, product);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Lưu sản phẩm',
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

    if (created == null || !mounted) return;
    setState(() => selectedCategory = 'Tất cả');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Đã thêm sản phẩm "${created.name}".')),
      );
  }

  String pageTitle(bool isAdmin) {
    if (isAdmin) {
      switch (selectedTab) {
        case 1:
          return 'Sản phẩm';
        case 2:
          return 'Cá nhân';
        case 3:
          return 'Cài đặt';
        default:
          return 'Quản trị ShopEasy';
      }
    }

    switch (selectedTab) {
      case 1:
        return 'Giỏ hàng';
      case 2:
        return 'Cá nhân';
      case 3:
        return 'Cài đặt';
      default:
        return 'ShopEasy';
    }
  }

  String get sortLabel {
    switch (sortOption) {
      case _ProductSort.priceAsc:
        return 'Giá tăng';
      case _ProductSort.priceDesc:
        return 'Giá giảm';
      case _ProductSort.ratingDesc:
        return 'Đánh giá';
      case _ProductSort.defaultOrder:
        return 'Sắp xếp';
    }
  }

  Widget buildProductList(AppState appState, {required bool isAdminView}) {
    final allProducts = appState.products;
    final categories = categoriesFor(allProducts);
    if (!categories.contains(selectedCategory)) {
      selectedCategory = 'Tất cả';
    }
    final products = filteredProductsFrom(allProducts);
    final cardColor = AppTheme.cardColor(context);
    final headingColor = AppTheme.headingColor(context);
    final secondaryColor = AppTheme.secondaryTextColor(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: searchController,
            onChanged: (value) {
              setState(() => searchText = value);
            },
            decoration: InputDecoration(
              hintText: 'Tìm kiếm sản phẩm...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: searchText.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        setState(() => searchText = '');
                      },
                      icon: const Icon(Icons.close),
                    )
                  : null,
              filled: true,
              fillColor: cardColor,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(28),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final selected = selectedCategory == category;

              return FilterChip(
                label: Text(category),
                selected: selected,
                showCheckmark: false,
                onSelected: (_) {
                  setState(() => selectedCategory = category);
                },
                backgroundColor: cardColor,
                selectedColor: AppColors.primary,
                labelStyle: TextStyle(
                  color: selected
                      ? Colors.white
                      : (isDark
                            ? const Color(0xFFCBD5E1)
                            : const Color(0xFF475569)),
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide.none,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 12, 6),
          child: Row(
            children: [
              Text(
                isAdminView ? 'Kho sản phẩm' : 'Danh sách sản phẩm',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: headingColor,
                ),
              ),
              const Spacer(),
              Text(
                '${products.length} sản phẩm',
                style: TextStyle(color: secondaryColor, fontSize: 12),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<_ProductSort>(
                tooltip: 'Sắp xếp sản phẩm',
                initialValue: sortOption,
                onSelected: (value) => setState(() => sortOption = value),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: _ProductSort.defaultOrder,
                    child: Text('Mặc định'),
                  ),
                  PopupMenuItem(
                    value: _ProductSort.priceAsc,
                    child: Text('Giá thấp đến cao'),
                  ),
                  PopupMenuItem(
                    value: _ProductSort.priceDesc,
                    child: Text('Giá cao đến thấp'),
                  ),
                  PopupMenuItem(
                    value: _ProductSort.ratingDesc,
                    child: Text('Đánh giá cao nhất'),
                  ),
                ],
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.sort,
                        size: 16,
                        color: AppTheme.primaryColor(context),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        sortLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 56,
                        color: secondaryColor,
                      ),
                      const SizedBox(height: 10),
                      const Text('Không tìm thấy sản phẩm phù hợp.'),
                      if (searchText.isNotEmpty || selectedCategory != 'Tất cả')
                        TextButton(
                          onPressed: () {
                            searchController.clear();
                            setState(() {
                              searchText = '';
                              selectedCategory = 'Tất cả';
                              sortOption = _ProductSort.defaultOrder;
                            });
                          },
                          child: const Text('Xóa bộ lọc'),
                        ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final columns = constraints.maxWidth >= 1200
                        ? 4
                        : constraints.maxWidth >= 700
                        ? 3
                        : 2;

                    return GridView.builder(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        isAdminView ? 84 : 16,
                      ),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: columns == 2
                            ? 0.78
                            : columns == 3
                            ? 0.88
                            : 0.98,
                      ),
                      itemCount: products.length,
                      itemBuilder: (context, index) {
                        final product = products[index];

                        return ProductCard(
                          product: product,
                          isFavorite:
                              !isAdminView && appState.isFavorite(product.id),
                          onToggleFavorite: isAdminView
                              ? null
                              : () => appState.toggleFavorite(product),
                          onToggleStock: isAdminView
                              ? () => toggleStock(appState, product)
                              : null,
                          onDelete: isAdminView
                              ? () => confirmDeleteProduct(appState, product)
                              : null,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ProductDetailPage(
                                  product: product,
                                  onBuyNow: isAdminView
                                      ? null
                                      : () {
                                          Navigator.of(context).pop();
                                          if (mounted) {
                                            selectTab(1);
                                          }
                                        },
                                ),
                              ),
                            );
                          },
                          onAddToCart: isAdminView
                              ? null
                              : () => addProductToCart(product),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isAdmin = appState.isAdmin;
    final totalCartItems = appState.totalCartItems;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          pageTitle(isAdmin),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              tooltip: 'Thông báo',
              onPressed: () =>
                  DashboardPage.showNotifications(context, appState),
              icon: Badge(
                label: Text('${appState.unreadNotificationCount}'),
                isLabelVisible: appState.unreadNotificationCount > 0,
                child: const Icon(Icons.notifications_none),
              ),
            )
          else if (selectedTab != 1)
            IconButton(
              tooltip: 'Giỏ hàng',
              onPressed: () => selectTab(1),
              icon: Badge(
                label: Text('$totalCartItems'),
                isLabelVisible: totalCartItems > 0,
                child: const Icon(Icons.shopping_cart_outlined),
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: isAdmin && selectedTab == 1
          ? FloatingActionButton.extended(
              onPressed: () => showAddProductSheet(appState),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Thêm sản phẩm'),
            )
          : null,
      body: IndexedStack(
        index: selectedTab,
        children: isAdmin
            ? [
                const DashboardPage(showAppBar: false),
                buildProductList(appState, isAdminView: true),
                PersonalPage(
                  showAppBar: false,
                  onOpenDashboardTab: () => selectTab(0),
                  onOpenSettingsTab: () => selectTab(3),
                ),
                const SettingsPage(showAppBar: false),
              ]
            : [
                buildProductList(appState, isAdminView: false),
                CartPage(
                  showAppBar: false,
                  onContinueShopping: () => selectTab(0),
                  onViewOrders: () => selectTab(2),
                ),
                PersonalPage(
                  showAppBar: false,
                  onOpenSettingsTab: () => selectTab(3),
                ),
                const SettingsPage(showAppBar: false),
              ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        onDestinationSelected: selectTab,
        destinations: isAdmin
            ? const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Tổng quan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(Icons.inventory_2),
                  label: 'Sản phẩm',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Cá nhân',
                ),
                NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Cài đặt',
                ),
              ]
            : [
                const NavigationDestination(
                  icon: Icon(Icons.shopping_bag_outlined),
                  selectedIcon: Icon(Icons.shopping_bag),
                  label: 'Sản phẩm',
                ),
                NavigationDestination(
                  icon: Badge(
                    label: Text('$totalCartItems'),
                    isLabelVisible: totalCartItems > 0,
                    child: const Icon(Icons.shopping_cart_outlined),
                  ),
                  selectedIcon: Badge(
                    label: Text('$totalCartItems'),
                    isLabelVisible: totalCartItems > 0,
                    child: const Icon(Icons.shopping_cart),
                  ),
                  label: 'Giỏ hàng',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Cá nhân',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.settings_outlined),
                  selectedIcon: Icon(Icons.settings),
                  label: 'Cài đặt',
                ),
              ],
      ),
    );
  }
}
