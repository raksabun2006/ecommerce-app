import 'package:dio/dio.dart';
import '../core/api_client.dart';
import '../models/admin_models.dart';
import '../models/product.dart';
import '../models/store_models.dart';

class AdminService {
  final Dio _dio;

  AdminService(ApiClient client) : _dio = client.dio;

  // --- Orders & Statistics (Staff / Manager / Admin) ---
  Future<OrderStatistics> getOrderStatistics() async {
    final response = await _dio.get<dynamic>('/admin/orders/statistics');
    return OrderStatistics.fromJson(response.data as Map<String, dynamic>);
  }

  Future<PagedResponse<OrderModel>> getAdminOrders({
    int page = 0,
    int size = 30,
  }) async {
    final response = await _dio.get<dynamic>(
      '/admin/orders',
      queryParameters: {'page': page, 'size': size},
    );
    return PagedResponse<OrderModel>.fromJson(
      response.data,
      OrderModel.fromJson,
    );
  }

  Future<OrderModel> updateOrderStatus({
    required String orderId,
    required String status,
    String? note,
  }) async {
    final response = await _dio.patch<dynamic>(
      '/admin/orders/$orderId/status',
      queryParameters: {
        'status': status,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );
    return OrderModel.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Financial Reports (Manager / Admin) ---
  Future<FinancialDashboard> getFinancialDashboard() async {
    final response = await _dio.get<dynamic>('/reports/dashboard');
    return FinancialDashboard.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Products Administration (Manager / Admin; Delete = Admin only) ---
  Future<PagedResponse<Product>> getAdminProducts({
    int page = 0,
    int size = 50,
  }) async {
    final response = await _dio.get<dynamic>(
      '/admin/products',
      queryParameters: {'page': page, 'size': size},
    );
    return PagedResponse<Product>.fromJson(response.data, Product.fromJson);
  }

  Future<Product> createProduct({
    required String sku,
    required String barcode,
    required String name,
    required String imageUrl,
    required String description,
    required double price,
    required double costPrice,
    required int stockQuantity,
    ProductCategory? category,
    String status = 'ACTIVE',
  }) async {
    final response = await _dio.post<dynamic>(
      '/admin/products',
      data: {
        'sku': sku.trim(),
        'barcode': barcode.trim(),
        'name': name.trim(),
        'imageUrl': imageUrl.trim(),
        'description': description.trim(),
        'price': price,
        'costPrice': costPrice,
        'stockQuantity': stockQuantity,
        if (category != null && category.id.isNotEmpty)
          'category': category.toJson(),
        'status': status,
      },
    );
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<Product> updateProduct({
    required String id,
    required String sku,
    required String barcode,
    required String name,
    required String imageUrl,
    required String description,
    required double price,
    required double costPrice,
    required int stockQuantity,
    ProductCategory? category,
    String status = 'ACTIVE',
  }) async {
    final response = await _dio.put<dynamic>(
      '/admin/products/$id',
      data: {
        'sku': sku.trim(),
        'barcode': barcode.trim(),
        'name': name.trim(),
        'imageUrl': imageUrl.trim(),
        'description': description.trim(),
        'price': price,
        'costPrice': costPrice,
        'stockQuantity': stockQuantity,
        if (category != null && category.id.isNotEmpty)
          'category': category.toJson(),
        'status': status,
      },
    );
    return Product.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteProduct(String id) async {
    await _dio.delete<dynamic>('/admin/products/$id');
  }

  Future<ProductCategory> createCategory(String name) async {
    final response = await _dio.post<dynamic>(
      '/categories',
      data: {'name': name.trim()},
    );
    return ProductCategory.fromJson(response.data as Map<String, dynamic>);
  }

  Future<ProductCategory> updateCategory({
    required String id,
    required String name,
  }) async {
    final response = await _dio.put<dynamic>(
      '/categories/$id',
      data: {'name': name.trim()},
    );
    return ProductCategory.fromJson(response.data as Map<String, dynamic>);
  }

  Future<void> deleteCategory(String id) async {
    await _dio.delete<dynamic>('/categories/$id');
  }

  // --- Inventory & Stock (Staff / Manager / Admin) ---
  Future<List<InventoryItem>> getLowStockInventory() async {
    final response = await _dio.get<dynamic>('/inventory/low-stock');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(InventoryItem.fromJson)
        .toList();
  }

  Future<void> updateProductStock({
    required String productId,
    required String type, // IN, OUT, ADJUSTMENT
    int? quantity,
    int? targetQuantity,
    String? reason,
  }) async {
    await _dio.post<dynamic>(
      '/products/$productId/stock',
      data: {
        'type': type,
        'quantity': ?quantity,
        'targetQuantity': ?targetQuantity,
        if (reason != null && reason.trim().isNotEmpty) 'reason': reason.trim(),
      },
    );
  }

  // --- Staff Management (Admin only) ---
  Future<List<StaffMember>> getStaffList() async {
    final response = await _dio.get<dynamic>('/staff');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(StaffMember.fromJson)
        .toList();
  }

  Future<StaffMember> createStaff({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final response = await _dio.post<dynamic>(
      '/staff',
      data: {
        'fullName': fullName.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'password': password,
        'role': 'STAFF',
      },
    );
    return StaffMember.fromJson(response.data as Map<String, dynamic>);
  }

  Future<StaffMember> updateStaffStatus({
    required String id,
    required bool active,
  }) async {
    final response = await _dio.patch<dynamic>(
      '/staff/$id/status',
      data: {
        'status': active ? 'ACTIVE' : 'INACTIVE',
        'enabled': active,
      },
    );
    return StaffMember.fromJson(response.data as Map<String, dynamic>);
  }

  // --- Customers Directory (Staff / Manager / Admin) ---
  Future<List<CustomerSummary>> getCustomers() async {
    final response = await _dio.get<dynamic>('/customers');
    final list = response.data as List<dynamic>? ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(CustomerSummary.fromJson)
        .toList();
  }
}
