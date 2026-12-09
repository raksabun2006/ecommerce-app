import 'package:ecommerce_app/core/currency_formatter.dart';
import 'package:ecommerce_app/core/user_role.dart';
import 'package:ecommerce_app/main.dart';
import 'package:ecommerce_app/models/auth_models.dart';
import 'package:ecommerce_app/models/product.dart';
import 'package:ecommerce_app/models/store_models.dart';
import 'package:ecommerce_app/screens/auth/login_screen.dart';
import 'package:ecommerce_app/screens/auth/register_screen.dart';
import 'package:ecommerce_app/screens/checkout_screen.dart';
import 'package:ecommerce_app/screens/payment_qr_screen.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  final sampleProduct = Product(
    id: '42f19f1c-c2d8-43d2-b31f-d0b689542510',
    sku: 'COC-592039',
    barcode: 'MART-COC-592039',
    name: 'Coca',
    imageUrl: '',
    description: 'Cold drink',
    price: 0.25,
    costPrice: 0.20,
    stockQuantity: 68,
    category: const ProductCategory(id: 'cat-1', name: 'Drink'),
    status: 'ACTIVE',
    discountPercent: 25,
    discountAmount: 0.06,
    finalPrice: 0.19,
    discountName: 'Promo',
  );

  test('Parses live MartSystem paginated product payload safely', () {
    final payload = {
      'content': [
        {
          'id': '42f19f1c-c2d8-43d2-b31f-d0b689542510',
          'sku': 'COC-592039',
          'barcode': 'MART-COC-592039',
          'name': 'Coca',
          'description': null,
          'price': 0.25,
          'imageUrl': 'https://example.com/coca.png',
          'costPrice': 0.20,
          'stockQuantity': 68,
          'category': {
            'id': '6771de29-7e2c-46ea-8956-898d2e8d3d6b',
            'name': 'Drink',
          },
          'status': 'ACTIVE',
          'discountPercent': 25.0,
          'discountAmount': 0.06,
          'finalPrice': 0.19,
          'discountName': 'Songsa Som Bek',
        },
      ],
      'totalElements': 1,
      'totalPages': 1,
      'size': 20,
      'number': 0,
      'last': true,
    };

    final paged = PagedResponse<Product>.fromJson(payload, Product.fromJson);
    expect(paged.content.length, 1);
    final product = paged.content.first;
    expect(product.name, 'Coca');
    expect(product.hasDiscount, isTrue);
    expect(product.effectivePrice, 0.19);
    expect(CurrencyFormatter.usd(product.effectivePrice), '\$0.19');
    expect(CurrencyFormatter.khr(product.effectivePrice), '800៛');
  });

  test('Maps user roles and enforces RBAC permissions correctly', () {
    final admin = UserRoleX.fromRaw('ROLE_ADMIN');
    expect(admin, UserRole.admin);
    expect(admin.isBackoffice, isTrue);
    expect(admin.canManageStaff, isTrue);
    expect(admin.canDeleteProducts, isTrue);
    expect(admin.canCreateEditProducts, isTrue);

    final manager = UserRoleX.fromRaw('MANAGER');
    expect(manager, UserRole.manager);
    expect(manager.canCreateEditProducts, isTrue);
    expect(manager.canViewReports, isTrue);
    expect(manager.canDeleteProducts, isFalse);
    expect(manager.canManageStaff, isFalse);

    final staff = UserRoleX.fromRaw('ROLE_STAFF');
    expect(staff, UserRole.staff);
    expect(staff.canManageOrders, isTrue);
    expect(staff.canManageStock, isTrue);
    expect(staff.canCreateEditProducts, isFalse);
    expect(staff.canManageStaff, isFalse);

    final customer = UserRoleX.fromRaw('CUSTOMER');
    expect(customer, UserRole.customer);
    expect(customer.isBackoffice, isFalse);
    expect(customer.canManageOrders, isFalse);
  });

  testWidgets('Full navigation, cart checkout, and role switching stress test',
      (tester) async {
    final state = AppState()
      ..isInitializing = false
      ..products = [sampleProduct]
      ..categories = [const ProductCategory(id: 'cat-1', name: 'Drink')];

    await tester.pumpWidget(MartSystemKhApp(appState: state));
    await tester.pump();

    // Tap all 5 customer tabs via their nav icons
    await tester.tap(find.byIcon(Icons.grid_view_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.home_outlined).last);
    await tester.pumpAndSettle();

    // Open ProductDetailScreen and pop
    await tester.ensureVisible(find.text('Coca'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coca'));
    await tester.pumpAndSettle();
    expect(find.byType(ProductDetailScreen), findsOneWidget);
    Navigator.pop(tester.element(find.byType(ProductDetailScreen)));
    await tester.pumpAndSettle();

    // Login as Customer with items in cart
    state.cart = const CartModel(
      id: 'c1',
      items: [
        CartItemModel(
          id: 'ci1',
          productId: '42f19f1c-c2d8-43d2-b31f-d0b689542510',
          productName: 'Coca',
          imageUrl: '',
          unitPrice: 0.25,
          quantity: 3,
          lineTotal: 0.75,
          discountAmount: 0.18,
          finalUnitPrice: 0.19,
          finalLineTotal: 0.57,
          appliedDiscountName: 'Promo',
        ),
      ],
      subtotal: 0.75,
      discount: 0.18,
      deliveryFee: 0.0,
      total: 0.0,
      itemCount: 3,
    );
    state.setTestSession(
      token: 'cust-token',
      profile: const UserProfile(
        id: '2',
        username: 'cust',
        email: 'cust@test.com',
        displayName: 'Dara',
        phoneNumber: '+85512345678',
        avatarUrl: '',
        role: 'CUSTOMER',
        phoneVerified: true,
        emailVerified: true,
        status: 'ACTIVE',
      ),
    );
    await tester.pumpAndSettle();

    // Open Cart tab and verify accurate $0.57 total (not $0.00!)
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).last);
    await tester.pumpAndSettle();
    expect(find.text('\$0.57'), findsAtLeastNWidgets(1));

    // Proceed from Cart to CheckoutScreen and back cleanly
    await tester.tap(find.textContaining('បន្តទៅបញ្ជាក់ការកម្ម៉ង់'));
    await tester.pumpAndSettle();
    expect(find.byType(CheckoutScreen), findsOneWidget);
    Navigator.pop(tester.element(find.byType(CheckoutScreen)));
    await tester.pumpAndSettle();

    // Push PaymentQrScreen and empty cart underneath
    Navigator.push(
      tester.element(find.text('កន្ត្រក')),
      MaterialPageRoute<void>(
        builder: (_) => const PaymentQrScreen(
          orderId: 'ord-1',
          orderNumber: 'ORD-001',
          initialPayment: PaymentQrModel(
            paymentId: 'p1',
            orderId: 'ord-1',
            qrString: '00020101021229300012kh.bakong',
            md5: 'abc',
            amount: 0.57,
            currency: 'USD',
            status: 'PENDING',
            billNumber: 'B1',
            expiresAt: '',
            paid: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    state.cart = const CartModel.empty();
    state.notifyListeners();
    await tester.pumpAndSettle();
    Navigator.pop(tester.element(find.byType(PaymentQrScreen)));
    await tester.pumpAndSettle();

    // Switch to Login -> Register -> Back -> Admin login
    Navigator.push(
      tester.element(find.text('កន្ត្រក')),
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
    await tester.pumpAndSettle();
    Navigator.push(
      tester.element(find.byType(LoginScreen)),
      MaterialPageRoute<void>(builder: (_) => const RegisterScreen()),
    );
    await tester.pumpAndSettle();
    Navigator.pop(tester.element(find.byType(RegisterScreen)));
    await tester.pumpAndSettle();

    state.setTestSession(
      token: 'admin-token',
      profile: const UserProfile(
        id: '1',
        username: 'admin',
        email: 'admin@martsystemkh.software',
        displayName: 'Admin KH',
        phoneNumber: '+85512345678',
        avatarUrl: '',
        role: 'ADMIN',
        phoneVerified: true,
        emailVerified: true,
        status: 'ACTIVE',
      ),
    );
    await tester.pump();
    Navigator.pop(tester.element(find.byType(LoginScreen)));
    await tester.pumpAndSettle();

    // Tap every AdminShell tab including Profile, plus open & close Add Product modal!
    await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.inventory_2_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('បន្ថែមទំនិញ'));
    await tester.pumpAndSettle();
    expect(find.text('បន្ថែមទំនិញថ្មី'), findsOneWidget);
    Navigator.pop(tester.element(find.text('បន្ថែមទំនិញថ្មី')));
    await tester.pumpAndSettle();

    // Switch to Categories segment and open/close New Category dialog
    await tester.tap(find.textContaining('ប្រភេទ ('));
    await tester.pumpAndSettle();
    await tester.tap(find.text('បន្ថែមប្រភេទ'));
    await tester.pumpAndSettle();
    expect(find.text('បន្ថែមប្រភេទទំនិញថ្មី'), findsOneWidget);
    Navigator.pop(tester.element(find.text('បន្ថែមប្រភេទទំនិញថ្មី')));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.groups_outlined).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('បន្ថែមបុគ្គលិក'));
    await tester.pumpAndSettle();
    expect(find.text('បង្កើតគណនីបុគ្គលិកថ្មី'), findsOneWidget);
    Navigator.pop(tester.element(find.text('បង្កើតគណនីបុគ្គលិកថ្មី')));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.person_outline_rounded).last);
    await tester.pumpAndSettle();

    // Tap Switch button inside ProfileScreen while in AdminShell!
    await tester.tap(find.text('ប្តូរ'));
    await tester.pumpAndSettle();
    expect(find.text('ទំព័រដើម'), findsOneWidget);

    // Go to Account tab in Customer view and Switch back to Admin
    await tester.tap(find.byIcon(Icons.person_outline_rounded).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ប្តូរ'));
    await tester.pumpAndSettle();
    expect(find.text('Admin KH'), findsOneWidget);

    // Logout from AdminShell
    await state.logout(silent: true);
    await tester.pumpAndSettle();
    expect(find.text('Ecommerce App'), findsOneWidget);
  });
}
