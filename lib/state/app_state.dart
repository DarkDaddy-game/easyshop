import 'package:flutter/material.dart';
import '../data/sample_products.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';
import '../services/auth_profile_api.dart';

class AppNotification {
  final String id;
  final String title;
  final String message;
  final DateTime time;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.time,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      message: message,
      time: time,
      isRead: isRead ?? this.isRead,
    );
  }
}

class AppState extends ChangeNotifier {
  static const double freeShippingThreshold = 500000;
  static const double standardShippingFee = 30000;

  bool _isLoggedIn = false;
  bool _isFollowingProfile = false;
  String _savedUsername = '';

  bool _notificationsEnabled = true;
  bool _darkMode = false;
  bool _rememberLogin = true;
  String _language = 'Tiếng Việt';
  String _fontSize = 'Vừa';

  UserProfile _user = const UserProfile(
    username: 'trandinhlam',
    fullName: 'Trần Đình Lãm',
    role: 'Sinh viên Công nghệ thông tin',
    email: '23t1020295@gmail.com',
    posts: '120',
    followersCount: 1500,
    following: '180',
  );

  final List<Product> _products = List<Product>.from(sampleProducts);
  final Map<int, int> _cartQuantities = {};
  final Set<int> _favoriteIds = {};

  final List<ShopOrder> _orders = [
    ShopOrder(
      id: '#DH001',
      customer: 'Nguyễn Văn An',
      productSummary: 'Tai nghe Bluetooth không dây',
      amount: 599000,
      status: OrderStatus.delivered,
      createdAt: DateTime(2026, 11, 25, 14, 30),
    ),
    ShopOrder(
      id: '#DH002',
      customer: 'Trần Minh Tuấn',
      productSummary: 'Đồng hồ thông minh thể thao',
      amount: 899000,
      status: OrderStatus.shipping,
      createdAt: DateTime(2026, 11, 27, 9, 15),
    ),
    ShopOrder(
      id: '#DH003',
      customer: 'Lê Hoàng Nam',
      productSummary: 'Balo đi học đa năng',
      amount: 429000,
      status: OrderStatus.pending,
      createdAt: DateTime(2026, 11, 28, 16, 45),
    ),
    ShopOrder(
      id: '#DH004',
      customer: 'Phạm Thu Hà',
      productSummary: 'Giày sneaker phong cách tối giản',
      amount: 750000,
      status: OrderStatus.cancelled,
      createdAt: DateTime(2026, 11, 24, 11, 10),
    ),
  ];

  final List<AppNotification> _notifications = [
    AppNotification(
      id: 'n1',
      title: 'Chào mừng đến với ShopEasy',
      message: 'Miễn phí vận chuyển cho đơn hàng từ 500.000 đ.',
      time: DateTime(2026, 11, 29, 8, 0),
    ),
    AppNotification(
      id: 'n2',
      title: 'Đơn hàng #DH002 đang được giao',
      message: 'Đơn hàng Đồng hồ thông minh thể thao đang trên đường giao.',
      time: DateTime(2026, 11, 28, 15, 20),
    ),
  ];

  bool get isLoggedIn => _isLoggedIn;
  bool get isAdmin => _user.isAdmin;
  bool get isFollowingProfile => _isFollowingProfile;
  String get savedUsername => _savedUsername;
  UserProfile get user => _user;

  bool get notificationsEnabled => _notificationsEnabled;
  bool get darkMode => _darkMode;
  bool get rememberLogin => _rememberLogin;
  String get language => _language;
  String get fontSize => _fontSize;

  double get textScaleFactor {
    switch (_fontSize) {
      case 'Nhỏ':
        return 0.9;
      case 'Lớn':
        return 1.12;
      default:
        return 1.0;
    }
  }

  List<Product> get products => List.unmodifiable(_products);

  Product? findProductById(int id) {
    final index = _products.indexWhere((p) => p.id == id);
    return index == -1 ? null : _products[index];
  }

  List<CartItem> get cartItems {
    final List<CartItem> items = [];
    for (final entry in _cartQuantities.entries) {
      if (entry.value <= 0) continue;
      final index = _products.indexWhere((p) => p.id == entry.key);
      if (index != -1 && _products[index].inStock) {
        items.add(CartItem(product: _products[index], quantity: entry.value));
      }
    }
    return items;
  }

  int get totalCartItems {
    int total = 0;
    for (final qty in _cartQuantities.values) {
      total += qty;
    }
    return total;
  }

  double get cartSubtotal {
    double sum = 0;
    for (final item in cartItems) {
      sum += item.subtotal;
    }
    return sum;
  }

  double get cartShipping {
    if (cartSubtotal == 0 || cartSubtotal >= freeShippingThreshold) {
      return 0;
    }
    return standardShippingFee;
  }

  double get cartTotal => cartSubtotal + cartShipping;

  List<Product> get favoriteProducts =>
      _products.where((p) => _favoriteIds.contains(p.id)).toList();

  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(int productId) => _favoriteIds.contains(productId);

  List<ShopOrder> get orders => List.unmodifiable(_orders);

  List<ShopOrder> get myOrders => List.unmodifiable(
    _orders.where((o) => o.customerUsername == _user.username),
  );

  int get totalOrdersCount => 124 + _orders.length;

  double get totalRevenue {
    double extra = 0;
    // Initial 4 orders are already reflected in the baseline 25.8M metric;
    // add any new non-cancelled orders placed during the session.
    for (int i = 0; i < _orders.length - 4; i++) {
      if (_orders[i].status != OrderStatus.cancelled) {
        extra += _orders[i].amount;
      }
    }
    return 25800000 + extra;
  }

  int get totalCustomersCount => 96 + (_orders.length > 4 ? 1 : 0);

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  Future<bool> login(String username, String password) async {
    final ok = await AuthProfileApi.login(username, password);
    if (!ok) {
      return false;
    }

    _isLoggedIn = true;
    _savedUsername = _rememberLogin ? username : '';
    await refreshProfile();
    notifyListeners();
    return true;
  }

  Future<void> refreshProfile() async {
    try {
      final data = await AuthProfileApi.getProfile();
      final accountType = data['accountType'] as String?;
      _user = UserProfile(
        username: (data['username'] as String?) ?? _user.username,
        fullName: (data['fullName'] as String?) ?? _user.fullName,
        role: (data['role'] as String?) ?? _user.role,
        email: (data['email'] as String?) ?? _user.email,
        posts: (data['posts'] as String?) ?? _user.posts,
        followersCount: (data['followers'] as int?) ?? _user.followersCount,
        following: (data['following'] as String?) ?? _user.following,
        accountRole:
            accountType == 'admin' ? UserRole.admin : UserRole.customer,
      );
      notifyListeners();
    } catch (_) {
      // Keep current cached user profile if network refresh fails.
    }
  }

  void logout() {
    AuthProfileApi.logout();
    _isLoggedIn = false;
    _isFollowingProfile = false;
    _cartQuantities.clear();
    _favoriteIds.clear();
    if (!_rememberLogin) {
      _savedUsername = '';
    }
    notifyListeners();
  }

  void updateProfile({
    required String fullName,
    required String role,
    required String email,
  }) {
    _user = _user.copyWith(
      fullName: fullName.trim(),
      role: role.trim(),
      email: email.trim(),
    );
    notifyListeners();
  }

  bool changePassword({
    required String currentPassword,
    required String newPassword,
  }) {
    final changed = AuthProfileApi.changeDemoPassword(
      username: _user.username,
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
    if (changed) {
      notifyListeners();
    }
    return changed;
  }

  void toggleFollowProfile() {
    _isFollowingProfile = !_isFollowingProfile;
    final nextFollowers = _isFollowingProfile
        ? _user.followersCount + 1
        : (_user.followersCount > 0 ? _user.followersCount - 1 : 0);
    _user = _user.copyWith(followersCount: nextFollowers);
    notifyListeners();
  }

  void addToCart(Product product, {int quantity = 1}) {
    if (!product.inStock) return;
    final current = _cartQuantities[product.id] ?? 0;
    _cartQuantities[product.id] = (current + quantity).clamp(1, 99);
    notifyListeners();
  }

  void toggleProductStock(int productId) {
    final index = _products.indexWhere((p) => p.id == productId);
    if (index == -1) return;

    final nextInStock = !_products[index].inStock;
    _products[index] = _products[index].copyWith(inStock: nextInStock);
    if (!nextInStock) {
      _cartQuantities.remove(productId);
    }
    notifyListeners();
  }

  Product addProduct({
    required String name,
    required String category,
    required double price,
    double? originalPrice,
    String imageUrl = '',
    required String description,
    bool inStock = true,
  }) {
    int maxId = 0;
    for (final product in _products) {
      if (product.id > maxId) {
        maxId = product.id;
      }
    }

    final resolvedOriginalPrice =
        (originalPrice != null && originalPrice >= price)
        ? originalPrice
        : price;

    final newProduct = Product(
      id: maxId + 1,
      name: name.trim(),
      category: category.trim(),
      imageUrl: imageUrl.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1523275335684-37898b6baf30'
          : imageUrl.trim(),
      originalPrice: resolvedOriginalPrice,
      price: price,
      rating: 5.0,
      reviewCount: 0,
      description: description.trim().isEmpty
          ? 'Sản phẩm mới được thêm vào cửa hàng ShopEasy.'
          : description.trim(),
      inStock: inStock,
    );

    _products.insert(0, newProduct);
    notifyListeners();
    return newProduct;
  }

  void deleteProduct(int productId) {
    _products.removeWhere((p) => p.id == productId);
    _cartQuantities.remove(productId);
    _favoriteIds.remove(productId);
    notifyListeners();
  }

  void updateCartQuantity(Product product, int delta) {
    final current = _cartQuantities[product.id] ?? 0;
    final next = current + delta;
    if (next <= 0) {
      _cartQuantities.remove(product.id);
    } else {
      _cartQuantities[product.id] = next.clamp(1, 99);
    }
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _cartQuantities.remove(product.id);
    notifyListeners();
  }

  void clearCart() {
    _cartQuantities.clear();
    notifyListeners();
  }

  void toggleFavorite(Product product) {
    if (_favoriteIds.contains(product.id)) {
      _favoriteIds.remove(product.id);
    } else {
      _favoriteIds.add(product.id);
    }
    notifyListeners();
  }

  ShopOrder placeOrder({
    required String customerName,
    required String phone,
    required String address,
    required String paymentMethod,
  }) {
    final items = cartItems;
    final orderNumber = _orders.length + 1;
    final orderId = '#DH${orderNumber.toString().padLeft(3, '0')}';

    final summary = items.length == 1
        ? '${items.first.product.name} x${items.first.quantity}'
        : '${items.first.product.name} và ${items.length - 1} sản phẩm khác';

    final order = ShopOrder(
      id: orderId,
      customer: customerName.trim(),
      customerUsername: _user.username,
      phone: phone.trim(),
      address: address.trim(),
      paymentMethod: paymentMethod,
      productSummary: summary,
      amount: cartTotal,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, order);
    _cartQuantities.clear();

    if (_notificationsEnabled) {
      _notifications.insert(
        0,
        AppNotification(
          id: 'order_$orderId',
          title: 'Đặt hàng thành công $orderId',
          message: 'Đơn hàng "$summary" đang chờ xử lý.',
          time: DateTime.now(),
        ),
      );
    }

    notifyListeners();
    return order;
  }

  void updateOrderStatus(String orderId, OrderStatus status) {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _orders[index] = _orders[index].copyWith(status: status);
      notifyListeners();
    }
  }

  void markAllNotificationsRead() {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void setNotificationsEnabled(bool value) {
    _notificationsEnabled = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    _darkMode = value;
    notifyListeners();
  }

  void setRememberLogin(bool value) {
    _rememberLogin = value;
    if (!value) {
      _savedUsername = '';
    } else if (_isLoggedIn) {
      _savedUsername = _user.username;
    }
    notifyListeners();
  }

  void setLanguage(String value) {
    _language = value;
    notifyListeners();
  }

  void setFontSize(String value) {
    _fontSize = value;
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
