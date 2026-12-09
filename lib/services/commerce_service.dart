import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/product.dart';
import '../models/store_models.dart';

class CommerceService {
  final Dio _dio;

  CommerceService(ApiClient client) : _dio = client.dio;

  // --- Cart ---
  Future<CartModel> getCart() async {
    final response = await _dio.get<dynamic>('/cart');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartModel> addToCart({
    required String productId,
    int quantity = 1,
  }) async {
    final response = await _dio.post<dynamic>(
      '/cart/items',
      data: {'productId': productId, 'quantity': quantity},
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartModel> updateCartItem({
    required String itemId,
    required int quantity,
  }) async {
    final response = await _dio.put<dynamic>(
      '/cart/items/$itemId',
      data: {'quantity': quantity},
    );
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartModel> removeCartItem(String itemId) async {
    final response = await _dio.delete<dynamic>('/cart/items/$itemId');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<CartModel> clearCart() async {
    final response = await _dio.delete<dynamic>('/cart');
    return CartModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Wishlist ---
  Future<WishlistModel> getWishlist() async {
    final response = await _dio.get<dynamic>('/wishlist');
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<WishlistModel> addToWishlist(String productId) async {
    final response = await _dio.post<dynamic>('/wishlist/$productId');
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<WishlistModel> removeFromWishlist(String productId) async {
    final response = await _dio.delete<dynamic>('/wishlist/$productId');
    return WishlistModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Coupon ---
  Future<CouponValidation> validateCoupon({
    required String code,
    required double subtotal,
  }) async {
    final response = await _dio.post<dynamic>(
      '/coupons/validate',
      data: {'code': code.trim(), 'subtotal': subtotal},
    );
    return CouponValidation.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Addresses ---
  Future<List<CustomerAddress>> getAddresses() async {
    final response = await _dio.get<dynamic>('/customer/addresses');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CustomerAddress.fromJson)
        .toList();
  }

  Future<CustomerAddress> createAddress({
    required String receiverName,
    required String phoneNumber,
    required String address,
    required String province,
    String district = '',
    String commune = '',
    String village = '',
    String note = '',
    bool defaultAddress = false,
  }) async {
    final response = await _dio.post<dynamic>(
      '/customer/addresses',
      data: {
        'receiverName': receiverName.trim(),
        'recipientName': receiverName.trim(),
        'phoneNumber': phoneNumber.trim(),
        'phone': phoneNumber.trim(),
        'address': address.trim(),
        'addressLine': address.trim(),
        'province': province.trim(),
        'district': district.trim(),
        'commune': commune.trim(),
        'village': village.trim(),
        'note': note.trim(),
        'defaultAddress': defaultAddress,
        'isDefault': defaultAddress,
      },
    );
    return CustomerAddress.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteAddress(String id) async {
    await _dio.delete<dynamic>('/customer/addresses/$id');
  }

  Future<CustomerAddress> setDefaultAddress(String id) async {
    final response = await _dio.patch<dynamic>('/customer/addresses/$id/default');
    return CustomerAddress.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Orders & Bakong KHQR Payment ---
  Future<CheckoutResult> checkout({
    String? deliveryAddressId,
    required String deliveryMethod, // DELIVERY or PICKUP
    double? deliveryFee,
    String? couponCode,
    String? note,
  }) async {
    final key = 'chk-${DateTime.now().millisecondsSinceEpoch}';
    final response = await _dio.post<dynamic>(
      '/orders/checkout',
      options: Options(headers: {'Idempotency-Key': key}),
      data: {
        if (deliveryAddressId != null && deliveryAddressId.isNotEmpty)
          'deliveryAddressId': deliveryAddressId,
        'deliveryMethod': deliveryMethod,
        'deliveryFee': ?deliveryFee,
        if (couponCode != null && couponCode.trim().isNotEmpty)
          'couponCode': couponCode.trim(),
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
        'idempotencyKey': key,
      },
    );
    return CheckoutResult.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PagedResponse<OrderModel>> getMyOrders({
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get<dynamic>(
      '/customer/orders',
      queryParameters: {'page': page, 'size': size},
    );
    return PagedResponse<OrderModel>.fromJson(
      response.data,
      OrderModel.fromJson,
    );
  }

  Future<OrderModel> cancelOrder(String orderId) async {
    final response = await _dio.post<dynamic>('/customer/orders/$orderId/cancel');
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PaymentQrModel> getOrCreateOrderPaymentQr(String orderId) async {
    try {
      final response = await _dio.get<dynamic>('/orders/$orderId/payment');
      final raw = response.data as Map<String, dynamic>;
      final data = raw['data'] is Map<String, dynamic>
          ? raw['data'] as Map<String, dynamic>
          : raw;
      final qr = PaymentQrModel.fromJson(data);
      if (qr.qrString.isNotEmpty) return qr;
    } catch (_) {
      // Create new QR below
    }
    final response = await _dio.post<dynamic>('/orders/$orderId/payment');
    final raw = response.data as Map<String, dynamic>;
    final data = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;
    return PaymentQrModel.fromJson(data);
  }

  Future<PaymentQrModel> checkOrderPaymentStatus(String orderId) async {
    final response = await _dio.get<dynamic>('/orders/$orderId/payment/status');
    final raw = response.data as Map<String, dynamic>;
    final data = raw['data'] is Map<String, dynamic>
        ? raw['data'] as Map<String, dynamic>
        : raw;
    return PaymentQrModel.fromJson(data);
  }

  // --- Customer Dashboard, Loyalty, Notifications ---
  Future<CustomerDashboard> getDashboard() async {
    final response = await _dio.get<dynamic>('/customer/dashboard');
    return CustomerDashboard.fromJson(response.data as Map<String, dynamic>);
  }

  Future<LoyaltyAccount> getLoyaltyAccount() async {
    final response = await _dio.get<dynamic>('/loyalty/me');
    return LoyaltyAccount.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PagedResponse<CustomerNotification>> getNotifications({
    int page = 0,
    int size = 25,
  }) async {
    final response = await _dio.get<dynamic>(
      '/notifications',
      queryParameters: {'page': page, 'size': size},
    );
    return PagedResponse<CustomerNotification>.fromJson(
      response.data,
      CustomerNotification.fromJson,
    );
  }

  Future<int> getUnreadNotificationCount() async {
    final response = await _dio.get<dynamic>('/notifications/unread-count');
    final map = response.data as Map<String, dynamic>;
    return (map['unreadCount'] ?? map['count'] ?? 0) as int;
  }

  Future<void> markAllNotificationsRead() async {
    await _dio.patch<dynamic>('/notifications/read-all');
  }
}
