class PagedResponse<T> {
  final List<T> content;
  final int pageNumber;
  final int pageSize;
  final int totalElements;
  final int totalPages;
  final bool last;

  const PagedResponse({
    required this.content,
    required this.pageNumber,
    required this.pageSize,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory PagedResponse.fromJson(
    dynamic raw,
    T Function(Map<String, dynamic>) fromItem,
  ) {
    if (raw is List) {
      final items = raw
          .whereType<Map<String, dynamic>>()
          .map(fromItem)
          .toList();
      return PagedResponse<T>(
        content: items,
        pageNumber: 0,
        pageSize: items.length,
        totalElements: items.length,
        totalPages: 1,
        last: true,
      );
    }
    final json = raw as Map<String, dynamic>;
    final list = (json['content'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(fromItem)
        .toList();
    return PagedResponse<T>(
      content: list,
      pageNumber: (json['number'] as num?)?.toInt() ?? 0,
      pageSize: (json['size'] as num?)?.toInt() ?? list.length,
      totalElements: (json['totalElements'] as num?)?.toInt() ?? list.length,
      totalPages: (json['totalPages'] as num?)?.toInt() ?? 1,
      last: json['last'] as bool? ?? true,
    );
  }
}

class ProductCategory {
  final String id;
  final String name;

  const ProductCategory({
    required this.id,
    required this.name,
  });

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name};
}

class Product {
  final String id;
  final String sku;
  final String barcode;
  final String name;
  final String imageUrl;
  final String description;
  final double price;
  final double costPrice;
  final int stockQuantity;
  final ProductCategory? category;
  final String status;
  final double? discountPercent;
  final double? discountAmount;
  final double? finalPrice;
  final String? discountName;
  final String? createdAt;

  const Product({
    required this.id,
    required this.sku,
    required this.barcode,
    required this.name,
    required this.imageUrl,
    required this.description,
    required this.price,
    required this.costPrice,
    required this.stockQuantity,
    this.category,
    required this.status,
    this.discountPercent,
    this.discountAmount,
    this.finalPrice,
    this.discountName,
    this.createdAt,
  });

  double get effectivePrice => finalPrice ?? price;

  bool get hasDiscount =>
      (discountPercent != null && discountPercent! > 0) ||
      (finalPrice != null && finalPrice! < price);

  int get stock => stockQuantity;

  factory Product.fromJson(Map<String, dynamic> json) {
    final categoryJson = json['category'];
    return Product(
      id: (json['id'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      barcode: (json['barcode'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      imageUrl: (json['imageUrl'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0.0,
      stockQuantity: (json['stockQuantity'] as num?)?.toInt() ?? 0,
      category: categoryJson is Map<String, dynamic>
          ? ProductCategory.fromJson(categoryJson)
          : null,
      status: (json['status'] ?? 'ACTIVE').toString(),
      discountPercent: (json['discountPercent'] as num?)?.toDouble(),
      discountAmount: (json['discountAmount'] as num?)?.toDouble(),
      finalPrice: (json['finalPrice'] as num?)?.toDouble(),
      discountName: json['discountName']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}
