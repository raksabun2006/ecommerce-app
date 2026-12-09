import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/currency_formatter.dart';
import '../../models/store_models.dart';
import '../../state/app_state.dart';
import '../../widgets/common_widgets.dart';

class AdminOrdersTab extends StatefulWidget {
  const AdminOrdersTab({super.key});

  @override
  State<AdminOrdersTab> createState() => _AdminOrdersTabState();
}

class _AdminOrdersTabState extends State<AdminOrdersTab> {
  String _statusFilter = 'ALL';

  static const _allStatuses = [
    'PENDING_PAYMENT',
    'PAID',
    'CONFIRMED',
    'PREPARING',
    'READY_FOR_DELIVERY',
    'SHIPPED',
    'DELIVERED',
    'CANCELLED',
  ];

  Future<void> _showUpdateStatusSheet(OrderModel order) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _UpdateOrderStatusSheet(
        order: order,
        allStatuses: _allStatuses,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final filtered = _statusFilter == 'ALL'
        ? state.adminOrders
        : state.adminOrders
            .where((o) => o.status.toUpperCase() == _statusFilter)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('គ្រប់គ្រងការកម្ម៉ង់', 'Manage Orders')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            color: AppColors.surface,
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              children: ['ALL', ..._allStatuses].map((st) {
                final sel = _statusFilter == st;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => setState(() => _statusFilter = st),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: sel ? AppColors.primary : AppColors.background,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: sel ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        st == 'ALL' ? s.all : s.orderStatusLabel(st),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: sel ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: state.refreshAdminData,
              child: filtered.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.55,
                          child: Center(child: Text(s.noData)),
                        ),
                      ],
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final order = filtered[index];
                        return Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '#${order.orderNumber.isNotEmpty ? order.orderNumber : order.id.substring(0, 8)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySoft,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      s.orderStatusLabel(order.status),
                                      style: const TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${order.deliveryMethod} • ${order.items.length} ${s.t("មុខទំនិញ", "items")}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (order.deliveryAddressSnapshot.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 3),
                                  child: Text(
                                    order.deliveryAddressSnapshot,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    CurrencyFormatter.dual(order.amount),
                                    style: const TextStyle(
                                      color: AppColors.crimson,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  FilledButton.tonalIcon(
                                    onPressed: () =>
                                        _showUpdateStatusSheet(order),
                                    icon: const Icon(
                                      Icons.edit_note_rounded,
                                      size: 18,
                                    ),
                                    label: Text(
                                      s.t('កែស្ថានភាព', 'Status'),
                                    ),
                                  ),
                                ],
                              ),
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

class _UpdateOrderStatusSheet extends StatefulWidget {
  final OrderModel order;
  final List<String> allStatuses;

  const _UpdateOrderStatusSheet({
    required this.order,
    required this.allStatuses,
  });

  @override
  State<_UpdateOrderStatusSheet> createState() =>
      _UpdateOrderStatusSheetState();
}

class _UpdateOrderStatusSheetState extends State<_UpdateOrderStatusSheet> {
  late String _selected;
  final _noteCtrl = TextEditingController();
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    final cur = widget.order.status.toUpperCase();
    _selected = widget.allStatuses.contains(cur) ? cur : 'CONFIRMED';
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    final s = state.s;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${s.t("ផ្លាស់ប្តូរស្ថានភាពកម្ម៉ង់", "Update Order Status")} #${widget.order.orderNumber}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.allStatuses.map((st) {
                final isSel = _selected == st;
                return InkWell(
                  onTap: () => setState(() => _selected = st),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.primary : AppColors.background,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSel ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      s.orderStatusLabel(st),
                      style: TextStyle(
                        color: isSel ? Colors.white : AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _noteCtrl,
              decoration: InputDecoration(
                labelText: s.t('កំណត់ចំណាំ (ស្រេចចិត្ត)', 'Note (optional)'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _updating
                  ? null
                  : () async {
                      setState(() => _updating = true);
                      try {
                        await state.updateAdminOrderStatus(
                          orderId: widget.order.id,
                          status: _selected,
                          note: _noteCtrl.text,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        showAppSnackBar(
                          context,
                          s.t('បានផ្លាស់ប្តូរស្ថានភាពជោគជ័យ',
                              'Order status updated!'),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        showAppSnackBar(
                          context,
                          ApiClient.extractErrorMessage(
                            e,
                            isKhmer: state.isKhmer,
                          ),
                          isError: true,
                        );
                      } finally {
                        if (mounted) setState(() => _updating = false);
                      }
                    },
              child: _updating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}
