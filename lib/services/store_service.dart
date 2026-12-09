import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/product.dart';
import '../models/store_models.dart';

class StoreService {
  final Dio _dio;

  StoreService(ApiClient client) : _dio = client.dio;

  Future<PagedResponse<Product>> getProducts({
    String? category,
    int page = 0,
    int size = 50,
  }) async {
    final response = await _dio.get<dynamic>(
      '/products',
      queryParameters: {
        if (category != null && category.isNotEmpty) 'category': category,
        'page': page,
        'size': size,
      },
    );
    return PagedResponse<Product>.fromJson(
      response.data,
      Product.fromJson,
    );
  }

  Future<Product> getProductById(String id) async {
    final response = await _dio.get<dynamic>('/products/$id');
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Product?> getProductByBarcode(String barcode) async {
    final response = await _dio.get<dynamic>(
      '/products/barcode/${Uri.encodeComponent(barcode.trim())}',
    );
    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      final data = raw['data'];
      if (data is Map<String, dynamic>) {
        return Product.fromJson(data);
      }
      if (raw['id'] != null) {
        return Product.fromJson(raw);
      }
    }
    return null;
  }

  Future<List<ProductCategory>> getCategories() async {
    final response = await _dio.get<dynamic>('/categories');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(ProductCategory.fromJson)
        .toList();
  }

  Future<List<DiscountPromotion>> getActiveDiscounts() async {
    final response = await _dio.get<dynamic>('/discounts/active');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(DiscountPromotion.fromJson)
        .toList();
  }

  Future<List<DeliveryZone>> getDeliveryZones() async {
    final response = await _dio.get<dynamic>('/delivery-zones');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(DeliveryZone.fromJson)
        .toList();
  }

  Future<PagedResponse<ProductReview>> getProductReviews(
    String productId, {
    int page = 0,
    int size = 20,
  }) async {
    final response = await _dio.get<dynamic>(
      '/products/$productId/reviews',
      queryParameters: {'page': page, 'size': size},
    );
    return PagedResponse<ProductReview>.fromJson(
      response.data,
      ProductReview.fromJson,
    );
  }

  Future<ReviewSummary> getReviewSummary(String productId) async {
    final response =
        await _dio.get<dynamic>('/products/$productId/reviews/summary');
    return ReviewSummary.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ProductReview> submitReview({
    required String productId,
    required int rating,
    required String comment,
  }) async {
    final response = await _dio.post<dynamic>(
      '/reviews',
      data: {
        'productId': productId,
        'rating': rating,
        'comment': comment.trim(),
      },
    );
    return ProductReview.fromJson(response.data as Map<String, dynamic>);
  }
}
