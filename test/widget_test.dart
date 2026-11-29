import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bai_tap/main.dart';
import 'package:bai_tap/state/app_state.dart';

void main() {
  testWidgets('Login page hides demo credentials and customer flow works', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(ShopApp(appState: appState));

    // Verify LoginPage renders without demo credential hint
    expect(find.text('ĐĂNG NHẬP'), findsOneWidget);
    expect(find.textContaining('trandinhlam'), findsNothing);
    expect(find.textContaining('123456'), findsNothing);

    // Login as customer
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'trandinhlam');
    await tester.enterText(fields.at(1), '123456');

    await tester.tap(find.text('ĐĂNG NHẬP'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Customer sees ShopEasy & Product list, NOT admin dashboard
    expect(appState.isAdmin, isFalse);
    expect(find.text('ShopEasy'), findsOneWidget);
    expect(find.text('Danh sách sản phẩm'), findsOneWidget);
    expect(find.byIcon(Icons.dashboard_outlined), findsNothing);

    // Add first product to cart
    await tester.tap(find.byIcon(Icons.add_shopping_cart).first);
    await tester.pump();
    expect(appState.totalCartItems, 1);

    // Switch to Cart tab
    await tester.tap(find.text('Giỏ hàng'));
    await tester.pumpAndSettle();

    // Increase quantity and verify AppState stays synced
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    expect(appState.totalCartItems, 2);

    // Checkout and place order
    await tester.tap(find.text('Tiến hành thanh toán'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đặt hàng ngay'));
    await tester.pumpAndSettle();

    expect(find.text('Đặt hàng thành công'), findsOneWidget);
    expect(appState.totalCartItems, 0);
    expect(appState.myOrders.length, 1);
  });

  testWidgets('Admin login, stock toggle, add product, and delete product', (
    WidgetTester tester,
  ) async {
    final appState = AppState();
    await tester.pumpWidget(ShopApp(appState: appState));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'admin');
    await tester.enterText(fields.at(1), 'admin123');

    await tester.tap(find.text('ĐĂNG NHẬP'));
    await tester.pumpAndSettle(const Duration(seconds: 1));

    // Admin lands on Admin Dashboard with no Cart tab
    expect(appState.isAdmin, isTrue);
    expect(find.text('Quản trị ShopEasy'), findsOneWidget);
    expect(find.text('Thống kê tổng quan'), findsOneWidget);
    expect(find.text('Giỏ hàng'), findsNothing);

    // Switch to Products tab in Admin view
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Sản phẩm'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kho sản phẩm'), findsOneWidget);
    expect(appState.products.length, 8);

    // Toggle first product out of stock, then back to in stock
    await tester.tap(find.text('Còn hàng').first);
    await tester.pumpAndSettle();
    expect(appState.products.first.inStock, isFalse);

    await tester.tap(find.text('Hết hàng').first);
    await tester.pumpAndSettle();
    expect(appState.products.first.inStock, isTrue);

    // Add a new product
    await tester.tap(find.text('Thêm sản phẩm'));
    await tester.pumpAndSettle();

    final formFields = find.byType(TextFormField);
    await tester.enterText(formFields.at(0), 'Bàn phím cơ không dây');
    await tester.enterText(formFields.at(1), '1250000');
    await tester.tap(find.text('Lưu sản phẩm'));
    await tester.pumpAndSettle();

    expect(appState.products.length, 9);
    expect(find.text('Bàn phím cơ không dây'), findsOneWidget);

    // Delete the newly added product (first in grid)
    await tester.tap(find.byIcon(Icons.delete_outline).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa'));
    await tester.pumpAndSettle();

    expect(appState.products.length, 8);
    expect(find.text('Bàn phím cơ không dây'), findsNothing);

    // Open Personal tab and check admin role label
    await tester.tap(find.text('Cá nhân'));
    await tester.pumpAndSettle();
    expect(find.text('Quản trị viên'), findsOneWidget);

    // Open Settings tab and toggle Dark Mode
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chế độ tối'));
    await tester.pumpAndSettle();
    expect(appState.darkMode, isTrue);
  });
}
