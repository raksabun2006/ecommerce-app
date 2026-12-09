import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../core/currency_formatter.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'auth/login_screen.dart';
import 'auth/register_screen.dart';
import 'payment_qr_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedFilter = 'ALL';

  bool _matchesFilter(String status) {
    final s = status.toUpperCase();
    switch (_selectedFilter) {
      case 'PENDING':
        return s == 'PENDING_PAYMENT' || s == 'PENDING' || s == 'UNPAID';
      case 'PROCESSING':
        return s == 'PAID' ||
            s == 'CONFIRMED' ||
            s == 'PROCESSING' ||
            s == 'PREPARING';
      case 'SHIPPED':
        return s == 'SHIPPED' ||
            s == 'DELIVERING' ||
            s == 'OUT_FOR_DELIVERY';
      case 'DELIVERED':
        return s == 'DELIVERED' || s == 'COMPLETED';
      case 'CANCELLED':
        return s == 'CANCELLED' || s == 'FAILED' || s == 'EXPIRED';
      default:
        return true;
    }
  }

  Color _statusBg(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'DELIVERED':
      case 'COMPLETED':
        return AppColors.successSoft;
      case 'SHIPPED':
      case 'DELIVERING':
      case 'OUT_FOR_DELIVERY':
        return AppColors.primarySoft;
      case 'CANCELLED':
      case 'FAILED':
      case 'EXPIRED':
        return AppColors.crimsonSoft;
      case 'PENDING_PAYMENT':
      case 'PENDING':
      case 'PROCESSING':
      case 'PREPARING':
        return AppColors.warningSoft;
      default:
        return AppColors.primarySoft;
    }
  }

  Color _statusFg(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'DELIVERED':
      case 'COMPLETED':
        return AppColors.success;
      case 'SHIPPED':
      case 'DELIVERING':
      case 'OUT_FOR_DELIVERY':
        return AppColors.primary;
      case 'CANCELLED':
      case 'FAILED':
      case 'EXPIRED':
        return AppColors.crimson;
      case 'PENDING_PAYMENT':
      case 'PENDING':
      case 'PROCESSING':
      case 'PREPARING':
        return AppColors.warning;
      default:
        return AppColors.primary;
    }
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw.length > 10 ? raw.substring(0, 10) : raw;
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final local = parsed.toLocal();
    return '${months[local.month - 1]} ${local.day}, ${local.year}';
  }

  String _lookupThumb(AppState state, OrderModel order) {
    if (order.items.isEmpty) return '';
    final firstId = order.items.first.productId;
    for (final p in state.products) {
      if (p.id == firstId && p.imageUrl.isNotEmpty) {
        return p.imageUrl;
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;

    if (!state.isLoggedIn) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(s.myOrders),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 14),
              child: Center(child: LanguageToggleChip()),
            ),
          ],
        ),
        body: GuestAuthPrompt(
          icon: Icons.receipt_long_outlined,
          promptContext: GuestPromptContext.orders,
          onBrowseStore: () => state.setCustomerTab(0),
          onLogin: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          ),
          onRegister: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RegisterScreen()),
          ),
        ),
      );
    }

    final filters = [
      ('ALL', s.t('ទាំងអស់', 'All')),
      ('PENDING', s.t('រង់ចាំបង់', 'Pending')),
      ('PROCESSING', s.t('កំពុងរៀបចំ', 'Processing')),
      ('SHIPPED', s.t('កំពុងដឹក', 'Shipped')),
      ('DELIVERED', s.t('បានដឹកដល់', 'Delivered')),
      ('CANCELLED', s.t('បានបោះបង់', 'Cancelled')),
    ];

    final filteredOrders =
        state.orders.where((o) => _matchesFilter(o.status)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.myOrders),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Horizontal Status Filter Pills (matching UI Kit Far-Right Phone!)
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final (key, label) = filters[index];
                  final selected = _selectedFilter == key;
                  return InkWell(
                    onTap: () => setState(() => _selectedFilter = key),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.cardFill,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: state.refreshUserData,
              child: filteredOrders.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.56,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: const BoxDecoration(
                                  color: AppColors.primarySoft,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.receipt_long_outlined,
                                  size: 36,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _selectedFilter == 'ALL'
                                    ? s.noOrdersYet
                                    : s.t(
                                        'មិនមានការកម្ម៉ង់ក្នុងស្ថានភាពនេះទេ',
                                        'No orders in this status',
                                      ),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                      itemCount: filteredOrders.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final OrderModel order = filteredOrders[index];
                        final isPending =
                            order.status.toUpperCase() == 'PENDING_PAYMENT';
                        final thumbUrl = _lookupThumb(state, order);
                        final totalQty = order.items.fold<int>(
                          0,
                          (sum, i) => sum + i.quantity,
                        );
                        final shortOrderNum = order.orderNumber.isNotEmpty
                            ? order.orderNumber
                            : (order.id.length > 8
                                ? order.id.substring(0, 8)
                                : order.id);
                        final dateStr = _formatDate(order.createdAt);

                        return Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top UI-Kit Row: Thumbnail | Order # + date + count | Status pill + Amount
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      color: AppColors.cardFill,
                                      padding: const EdgeInsets.all(6),
                                      child: thumbUrl.isNotEmpty
                                          ? Image.network(
                                              thumbUrl,
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, _, _) =>
                                                  const Icon(
                                                Icons.inventory_2_outlined,
                                                color: AppColors.primary,
                                                size: 24,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.inventory_2_outlined,
                                              color: AppColors.primary,
                                              size: 24,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${s.t("ការកម្ម៉ង់", "Order")} #$shortOrderNum',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleSmall
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 9,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: _statusBg(order.status),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                s.orderStatusLabel(
                                                    order.status),
                                                style: TextStyle(
                                                  color:
                                                      _statusFg(order.status),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        if (dateStr.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            dateStr,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '$totalQty ${s.t("មុខទំនិញ", totalQty == 1 ? "item" : "items")}',
                                                style: const TextStyle(
                                                  fontSize: 12.5,
                                                  color:
                                                      AppColors.textSecondary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  CurrencyFormatter.usd(
                                                    order.amount,
                                                  ),
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textPrimary,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 15,
                                                    height: 1.15,
                                                  ),
                                                ),
                                                Text(
                                                  CurrencyFormatter.khr(
                                                    order.amount,
                                                  ),
                                                  style: const TextStyle(
                                                    color:
                                                        AppColors.textSecondary,
                                                    fontSize: 11,
                                                    height: 1.2,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              // Compact item summary preview
                              if (order.items.isNotEmpty) ...[
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 10),
                                  child: Divider(),
                                ),
                                ...order.items.take(2).map(
                                      (item) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${item.productName} ×${item.quantity}',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                              ),
                                            ),
                                            Text(
                                              CurrencyFormatter.usd(
                                                  item.subtotal),
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 12.5,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                if (order.items.length > 2)
                                  Text(
                                    '+${order.items.length - 2} ${s.t("មុខទៀត", "more items")}',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],

                              if (isPending) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () async {
                                          final appState =
                                              AppStateScope.read(context);
                                          try {
                                            await appState
                                                .cancelOrder(order.id);
                                            if (!context.mounted) return;
                                            showAppSnackBar(
                                              context,
                                              s.t(
                                                'បានបោះបង់ការកម្ម៉ង់',
                                                'Order cancelled',
                                              ),
                                            );
                                          } catch (e) {
                                            if (!context.mounted) return;
                                            showAppSnackBar(
                                              context,
                                              ApiClient.extractErrorMessage(
                                                e,
                                                isKhmer: appState.isKhmer,
                                              ),
                                              isError: true,
                                            );
                                          }
                                        },
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: AppColors.crimson,
                                          minimumSize: const Size(0, 42),
                                          side: BorderSide(
                                            color: AppColors.crimson
                                                .withValues(alpha: 0.35),
                                          ),
                                        ),
                                        child: Text(s.cancelOrder),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: FilledButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => PaymentQrScreen(
                                                orderId: order.id,
                                                orderNumber: order.orderNumber,
                                              ),
                                            ),
                                          );
                                        },
                                        style: FilledButton.styleFrom(
                                          minimumSize: const Size(0, 42),
                                        ),
                                        icon: const Icon(
                                          Icons.qr_code_2_rounded,
                                          size: 17,
                                        ),
                                        label: Text(s.payWithKhqr),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
