import 'auth_models.dart';

class DiscountPromotion {
  final String id;
  final String name;
  final String description;
  final String type; // PERCENTAGE or FIXED_AMOUNT
  final double value;
  final double minimumOrderAmount;
  final double? maximumDiscountAmount;
  final String status;
  final List<String> productNames;

  const DiscountPromotion({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.value,
    required this.minimumOrderAmount,
    this.maximumDiscountAmount,
    required this.status,
    required this.productNames,
  });

  String get badgeText {
    if (type.toUpperCase() == 'PERCENTAGE') {
      return '-${value.toStringAsFixed(0)}%';
    }
    return '-\$${value.toStringAsFixed(2)}';
  }

  factory DiscountPromotion.fromJson(Map<String, dynamic> json) {
    return DiscountPromotion(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? 'PERCENTAGE').toString(),
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      minimumOrderAmount: (json['minimumOrderAmount'] as num?)?.toDouble() ?? 0.0,
      maximumDiscountAmount: (json['maximumDiscountAmount'] as num?)?.toDouble(),
      status: (json['effectiveStatus'] ?? json['status'] ?? 'ACTIVE').toString(),
      productNames: (json['productNames'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class DeliveryZone {
  final String id;
  final String name;
  final String province;
  final String district;
  final String commune;
  final double fee;
  final double? freeDeliveryThreshold;
  final String estimatedDays;
  final bool active;

  const DeliveryZone({
    required this.id,
    required this.name,
    required this.province,
    required this.district,
    required this.commune,
    required this.fee,
    this.freeDeliveryThreshold,
    required this.estimatedDays,
    required this.active,
  });

  factory DeliveryZone.fromJson(Map<String, dynamic> json) {
    return DeliveryZone(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      province: (json['province'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      commune: (json['commune'] ?? '').toString(),
      fee: (json['fee'] as num?)?.toDouble() ??
          (json['baseFee'] as num?)?.toDouble() ??
          0.0,
      freeDeliveryThreshold: (json['freeDeliveryThreshold'] as num?)?.toDouble(),
      estimatedDays: (json['estimatedDays'] ?? '').toString(),
      active: json['active'] as bool? ?? json['enabled'] as bool? ?? true,
    );
  }
}

class CartItemModel {
  final String id;
  final String productId;
  final String productName;
  final String imageUrl;
  final double unitPrice;
  final int quantity;
  final double lineTotal;
  final double discountAmount;
  final double finalUnitPrice;
  final double finalLineTotal;
  final String? appliedDiscountName;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
    required this.lineTotal,
    required this.discountAmount,
    required this.finalUnitPrice,
    required this.finalLineTotal,
    this.appliedDiscountName,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final unit = (json['unitPrice'] as num?)?.toDouble() ?? 0.0;
    final line = (json['lineTotal'] as num?)?.toDouble() ?? 0.0;
    return CartItemModel(
      id: (json['id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      unitPrice: unit,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotal: line,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      finalUnitPrice: (json['finalUnitPrice'] as num?)?.toDouble() ?? unit,
      finalLineTotal: (json['finalLineTotal'] as num?)?.toDouble() ?? line,
      appliedDiscountName: json['appliedDiscountName']?.toString(),
    );
  }
}

class CartModel {
  final String id;
  final List<CartItemModel> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  final int itemCount;

  const CartModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.itemCount,
  });

  const CartModel.empty()
      : id = '',
        items = const [],
        subtotal = 0,
        discount = 0,
        deliveryFee = 0,
        total = 0,
        itemCount = 0;

  factory CartModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(CartItemModel.fromJson)
        .toList();
    return CartModel(
      id: (json['id'] ?? '').toString(),
      items: rawItems,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      itemCount: (json['itemCount'] as num?)?.toInt() ??
          rawItems.fold<int>(0, (sum, item) => sum + item.quantity),
    );
  }
}

class WishlistItemModel {
  final String id;
  final String productId;
  final String productName;
  final String productSku;
  final double productPrice;
  final String productCategory;
  final String productImageUrl;
  final int productStockQuantity;

  const WishlistItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productSku,
    required this.productPrice,
    required this.productCategory,
    required this.productImageUrl,
    required this.productStockQuantity,
  });

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    return WishlistItemModel(
      id: (json['id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      productSku: (json['productSku'] ?? '').toString(),
      productPrice: (json['productPrice'] as num?)?.toDouble() ?? 0.0,
      productCategory: (json['productCategory'] ?? '').toString(),
      productImageUrl: (json['productImageUrl'] ?? '').toString(),
      productStockQuantity:
          (json['productStockQuantity'] as num?)?.toInt() ?? 0,
    );
  }
}

class WishlistModel {
  final String id;
  final List<WishlistItemModel> items;
  final int totalItems;

  const WishlistModel({
    required this.id,
    required this.items,
    required this.totalItems,
  });

  const WishlistModel.empty()
      : id = '',
        items = const [],
        totalItems = 0;

  bool containsProduct(String productId) =>
      items.any((element) => element.productId == productId);

  factory WishlistModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WishlistItemModel.fromJson)
        .toList();
    return WishlistModel(
      id: (json['id'] ?? '').toString(),
      items: rawItems,
      totalItems: (json['totalItems'] as num?)?.toInt() ?? rawItems.length,
    );
  }
}

class CustomerAddress {
  final String id;
  final String receiverName;
  final String phoneNumber;
  final String address;
  final String province;
  final String district;
  final String commune;
  final String village;
  final String note;
  final bool isDefault;

  const CustomerAddress({
    required this.id,
    required this.receiverName,
    required this.phoneNumber,
    required this.address,
    required this.province,
    required this.district,
    required this.commune,
    required this.village,
    required this.note,
    required this.isDefault,
  });

  String get fullAddress {
    final parts = [address, village, commune, district, province]
        .where((e) => e.trim().isNotEmpty)
        .toList();
    return parts.join(', ');
  }

  factory CustomerAddress.fromJson(Map<String, dynamic> json) {
    return CustomerAddress(
      id: (json['id'] ?? '').toString(),
      receiverName:
          (json['receiverName'] ?? json['recipientName'] ?? '').toString(),
      phoneNumber: (json['phoneNumber'] ?? json['phone'] ?? '').toString(),
      address: (json['address'] ?? json['addressLine'] ?? '').toString(),
      province: (json['province'] ?? '').toString(),
      district: (json['district'] ?? '').toString(),
      commune: (json['commune'] ?? '').toString(),
      village: (json['village'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      isDefault: json['defaultAddress'] as bool? ??
          json['isDefault'] as bool? ??
          false,
    );
  }
}

class OrderItemModel {
  final String id;
  final String productId;
  final String productName;
  final double unitPrice;
  final double discountAmount;
  final double finalUnitPrice;
  final int quantity;
  final double subtotal;

  const OrderItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.discountAmount,
    required this.finalUnitPrice,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    final unit = (json['unitPrice'] as num?)?.toDouble() ?? 0.0;
    return OrderItemModel(
      id: (json['id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      unitPrice: unit,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      finalUnitPrice: (json['finalUnitPrice'] as num?)?.toDouble() ?? unit,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class OrderModel {
  final String id;
  final String orderNumber;
  final List<OrderItemModel> items;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double amount;
  final String currency;
  final String status;
  final String deliveryMethod;
  final String deliveryAddressSnapshot;
  final String note;
  final String createdAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.amount,
    required this.currency,
    required this.status,
    required this.deliveryMethod,
    required this.deliveryAddressSnapshot,
    required this.note,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(OrderItemModel.fromJson)
        .toList();
    return OrderModel(
      id: (json['id'] ?? '').toString(),
      orderNumber: (json['orderNumber'] ?? '').toString(),
      items: rawItems,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0.0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'USD').toString(),
      status: (json['status'] ?? 'PENDING_PAYMENT').toString(),
      deliveryMethod: (json['deliveryMethod'] ?? 'DELIVERY').toString(),
      deliveryAddressSnapshot:
          (json['deliveryAddressSnapshot'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class PaymentQrModel {
  final String paymentId;
  final String orderId;
  final String qrString;
  final String md5;
  final double amount;
  final String currency;
  final String status;
  final String billNumber;
  final String expiresAt;
  final bool paid;

  const PaymentQrModel({
    required this.paymentId,
    required this.orderId,
    required this.qrString,
    required this.md5,
    required this.amount,
    required this.currency,
    required this.status,
    required this.billNumber,
    required this.expiresAt,
    required this.paid,
  });

  factory PaymentQrModel.fromJson(Map<String, dynamic> json) {
    final rawStatus = (json['paymentStatus'] ?? json['status'] ?? 'PENDING')
        .toString()
        .toUpperCase();
    return PaymentQrModel(
      paymentId: (json['paymentId'] ?? '').toString(),
      orderId: (json['orderId'] ?? '').toString(),
      qrString: (json['qrString'] ?? json['qr'] ?? '').toString(),
      md5: (json['md5'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'USD').toString(),
      status: rawStatus,
      billNumber: (json['billNumber'] ?? '').toString(),
      expiresAt: (json['expiresAt'] ?? '').toString(),
      paid: (json['paid'] as bool? ?? false) || rawStatus == 'PAID',
    );
  }
}

class CheckoutResult {
  final String orderId;
  final String orderNumber;
  final double amount;
  final String currency;
  final String status;
  final OrderModel? order;
  final PaymentQrModel? payment;

  const CheckoutResult({
    required this.orderId,
    required this.orderNumber,
    required this.amount,
    required this.currency,
    required this.status,
    this.order,
    this.payment,
  });

  factory CheckoutResult.fromJson(Map<String, dynamic> json) {
    return CheckoutResult(
      orderId: (json['orderId'] ?? '').toString(),
      orderNumber: (json['orderNumber'] ?? '').toString(),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: (json['currency'] ?? 'USD').toString(),
      status: (json['status'] ?? 'PENDING_PAYMENT').toString(),
      order: json['order'] is Map<String, dynamic>
          ? OrderModel.fromJson(json['order'] as Map<String, dynamic>)
          : null,
      payment: json['payment'] is Map<String, dynamic>
          ? PaymentQrModel.fromJson(json['payment'] as Map<String, dynamic>)
          : null,
    );
  }
}

class ProductReview {
  final String id;
  final String productId;
  final String customerName;
  final int rating;
  final String comment;
  final String createdAt;

  const ProductReview({
    required this.id,
    required this.productId,
    required this.customerName,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory ProductReview.fromJson(Map<String, dynamic> json) {
    return ProductReview(
      id: (json['id'] ?? '').toString(),
      productId: (json['productId'] ?? '').toString(),
      customerName: (json['customerName'] ?? 'Customer').toString(),
      rating: (json['rating'] as num?)?.toInt() ?? 5,
      comment: (json['comment'] ?? '').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class ReviewSummary {
  final double averageRating;
  final int totalReviews;

  const ReviewSummary({
    required this.averageRating,
    required this.totalReviews,
  });

  factory ReviewSummary.fromJson(Map<String, dynamic> json) {
    return ReviewSummary(
      averageRating: (json['averageRating'] as num?)?.toDouble() ?? 0.0,
      totalReviews: (json['totalReviews'] as num?)?.toInt() ?? 0,
    );
  }
}

class LoyaltyAccount {
  final int pointsBalance;
  final int lifetimeEarned;

  const LoyaltyAccount({
    required this.pointsBalance,
    required this.lifetimeEarned,
  });

  factory LoyaltyAccount.fromJson(Map<String, dynamic> json) {
    return LoyaltyAccount(
      pointsBalance: (json['pointsBalance'] as num?)?.toInt() ?? 0,
      lifetimeEarned: (json['lifetimeEarned'] as num?)?.toInt() ?? 0,
    );
  }
}

class CustomerDashboard {
  final UserProfile? user;
  final int totalOrders;
  final int pendingOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalSpent;
  final int cartItemsCount;
  final CustomerAddress? defaultAddress;
  final List<OrderModel> recentOrders;

  const CustomerDashboard({
    this.user,
    required this.totalOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalSpent,
    required this.cartItemsCount,
    this.defaultAddress,
    required this.recentOrders,
  });

  factory CustomerDashboard.fromJson(Map<String, dynamic> json) {
    return CustomerDashboard(
      user: json['user'] is Map<String, dynamic>
          ? UserProfile.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? 0,
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
      completedOrders: (json['completedOrders'] as num?)?.toInt() ?? 0,
      cancelledOrders: (json['cancelledOrders'] as num?)?.toInt() ?? 0,
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0.0,
      cartItemsCount: (json['cartItemsCount'] as num?)?.toInt() ?? 0,
      defaultAddress: json['defaultAddress'] is Map<String, dynamic>
          ? CustomerAddress.fromJson(
              json['defaultAddress'] as Map<String, dynamic>)
          : null,
      recentOrders: (json['recentOrders'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(OrderModel.fromJson)
          .toList(),
    );
  }
}

class CustomerNotification {
  final String id;
  final String type;
  final String title;
  final String message;
  final bool read;
  final String createdAt;

  const CustomerNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  factory CustomerNotification.fromJson(Map<String, dynamic> json) {
    return CustomerNotification(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? 'SYSTEM').toString(),
      title: (json['title'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      read: json['read'] as bool? ?? json['readAt'] != null,
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class CouponValidation {
  final bool valid;
  final String code;
  final double discountAmount;
  final double subtotalAfterDiscount;
  final String message;

  const CouponValidation({
    required this.valid,
    required this.code,
    required this.discountAmount,
    required this.subtotalAfterDiscount,
    required this.message,
  });

  factory CouponValidation.fromJson(Map<String, dynamic> json) {
    return CouponValidation(
      valid: json['valid'] as bool? ?? false,
      code: (json['code'] ?? '').toString(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      subtotalAfterDiscount:
          (json['subtotalAfterDiscount'] as num?)?.toDouble() ?? 0.0,
      message: (json['message'] ?? '').toString(),
    );
  }
}
