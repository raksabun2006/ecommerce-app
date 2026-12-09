class OrderStatistics {
  final int totalOrders;
  final int completedOrders;
  final int pendingOrders;
  final int failedOrders;
  final double totalRevenue;

  const OrderStatistics({
    required this.totalOrders,
    required this.completedOrders,
    required this.pendingOrders,
    required this.failedOrders,
    required this.totalRevenue,
  });

  factory OrderStatistics.fromJson(Map<String, dynamic> json) {
    return OrderStatistics(
      totalOrders: (json['totalOrders'] as num?)?.toInt() ?? 0,
      completedOrders: (json['completedOrders'] as num?)?.toInt() ?? 0,
      pendingOrders: (json['pendingOrders'] as num?)?.toInt() ?? 0,
      failedOrders: (json['failedOrders'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class PeriodSummary {
  final double revenue;
  final double expenses;
  final double netProfit;
  final int orderCount;

  const PeriodSummary({
    required this.revenue,
    required this.expenses,
    required this.netProfit,
    required this.orderCount,
  });

  factory PeriodSummary.fromJson(Map<String, dynamic> json) {
    return PeriodSummary(
      revenue: (json['revenue'] ?? json['totalRevenue'] ?? json['sales'] ?? 0)
          .toDouble(),
      expenses: (json['expenses'] ?? json['totalExpenses'] ?? 0).toDouble(),
      netProfit: (json['netProfit'] ?? json['profit'] ?? 0).toDouble(),
      orderCount:
          ((json['orderCount'] ?? json['totalOrders'] ?? json['salesCount'] ?? 0)
                  as num)
              .toInt(),
    );
  }
}

class FinancialDashboard {
  final String date;
  final PeriodSummary? today;
  final PeriodSummary? thisMonth;

  const FinancialDashboard({
    required this.date,
    this.today,
    this.thisMonth,
  });

  factory FinancialDashboard.fromJson(Map<String, dynamic> json) {
    return FinancialDashboard(
      date: (json['date'] ?? '').toString(),
      today: json['today'] is Map<String, dynamic>
          ? PeriodSummary.fromJson(json['today'] as Map<String, dynamic>)
          : null,
      thisMonth: json['thisMonth'] is Map<String, dynamic>
          ? PeriodSummary.fromJson(json['thisMonth'] as Map<String, dynamic>)
          : null,
    );
  }
}

class InventoryItem {
  final String id;
  final String product;
  final int quantity;
  final int minimumStock;
  final String location;
  final String updatedAt;

  const InventoryItem({
    required this.id,
    required this.product,
    required this.quantity,
    required this.minimumStock,
    required this.location,
    required this.updatedAt,
  });

  bool get isLowStock => quantity <= minimumStock;

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: (json['id'] ?? '').toString(),
      product: (json['product'] ?? '').toString(),
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
      minimumStock: (json['minimumStock'] as num?)?.toInt() ?? 0,
      location: (json['location'] ?? '').toString(),
      updatedAt: (json['updatedAt'] ?? '').toString(),
    );
  }
}

class StaffMember {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String createdAt;

  const StaffMember({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.createdAt,
  });

  bool get isActive => status.toUpperCase() == 'ACTIVE';

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: (json['id'] ?? '').toString(),
      fullName: (json['fullName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      role: (json['role'] ?? 'STAFF').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}

class CustomerSummary {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String address;
  final int loyaltyPoint;
  final String createdAt;

  const CustomerSummary({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.address,
    required this.loyaltyPoint,
    required this.createdAt,
  });

  factory CustomerSummary.fromJson(Map<String, dynamic> json) {
    return CustomerSummary(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      phone: (json['phone'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      address: (json['address'] ?? '').toString(),
      loyaltyPoint: (json['loyaltyPoint'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] ?? '').toString(),
    );
  }
}
