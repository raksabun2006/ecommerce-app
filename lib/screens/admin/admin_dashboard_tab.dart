import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/currency_formatter.dart';
import '../../core/user_role.dart';
import '../../state/app_state.dart';
import '../../widgets/common_widgets.dart';

class AdminDashboardTab extends StatelessWidget {
  final VoidCallback onOpenOrders;
  final VoidCallback onOpenProducts;

  const AdminDashboardTab({
    super.key,
    required this.onOpenOrders,
    required this.onOpenProducts,
  });

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final role = state.currentRole;
    final stats = state.orderStats;
    final fin = state.financialDashboard;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(s.appName),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await Future.wait([
            state.refreshAdminData(),
            state.refreshStoreData(),
          ]);
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Simple Minimal Role Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              role.icon,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.user?.bestName ?? s.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 3),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: role.badgeColor,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    role.label(isKhmer: state.isKhmer),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () => state.setBackofficeMode(false),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 38),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                              ),
                            ),
                            child: Text(s.t('មើលហាង', 'Shop')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Order Statistics KPIs
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('ស្ថិតិការកម្ម៉ង់', 'Order Statistics'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      if (state.isLoadingAdminData)
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 1.65,
                    children: [
                      _kpiCard(
                        icon: Icons.payments_outlined,
                        color: AppColors.primary,
                        title: s.t('ចំណូលសរុប', 'Total Revenue'),
                        value: CurrencyFormatter.usd(stats?.totalRevenue ?? 0),
                        subtitle:
                            CurrencyFormatter.khr(stats?.totalRevenue ?? 0),
                      ),
                      _kpiCard(
                        icon: Icons.receipt_long_outlined,
                        color: const Color(0xFF2563EB),
                        title: s.t('ការកម្ម៉ង់សរុប', 'Total Orders'),
                        value: '${stats?.totalOrders ?? state.adminOrders.length}',
                        subtitle: s.t('ចុចដើម្បីគ្រប់គ្រង', 'Tap Orders tab'),
                        onTap: onOpenOrders,
                      ),
                      _kpiCard(
                        icon: Icons.pending_actions_rounded,
                        color: AppColors.gold,
                        title: s.t('កំពុងរង់ចាំ', 'Pending Orders'),
                        value: '${stats?.pendingOrders ?? 0}',
                        subtitle: s.t('ត្រូវពិនិត្យ', 'Needs action'),
                        onTap: onOpenOrders,
                      ),
                      _kpiCard(
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        title: s.t('បានបញ្ចប់', 'Completed'),
                        value: '${stats?.completedOrders ?? 0}',
                        subtitle:
                            '${s.t("បរាជ័យ", "Failed")}: ${stats?.failedOrders ?? 0}',
                      ),
                    ],
                  ),

                  // Financial Reports (Manager & Admin only)
                  if (role.canViewReports && fin != null) ...[
                    const SizedBox(height: 18),
                    Text(
                      s.t('របាយការណ៍ហិរញ្ញវត្ថុ', 'Financial Summary'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.t('ថ្ងៃនេះ', 'Today'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.usd(
                                    fin.today?.revenue ?? 0,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  '${s.t("ចំណេញ", "Profit")}: ${CurrencyFormatter.usd(fin.today?.netProfit ?? 0)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 46,
                            color: AppColors.border,
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  s.t('ខែនេះ', 'This Month'),
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  CurrencyFormatter.usd(
                                    fin.thisMonth?.revenue ?? 0,
                                  ),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.success,
                                  ),
                                ),
                                Text(
                                  '${s.t("ចំណេញ", "Profit")}: ${CurrencyFormatter.usd(fin.thisMonth?.netProfit ?? 0)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  // Low Stock Alerts
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        s.t('ស្តុកជិតអស់', 'Low Stock Alerts'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: onOpenProducts,
                        child: Text(s.t('គ្រប់គ្រងស្តុក', 'Manage Stock')),
                      ),
                    ],
                  ),
                  if (state.lowStockItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.inventory_2_outlined,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              s.t(
                                'ស្តុកទំនិញទាំងអស់មានគ្រប់គ្រាន់ល្អ!',
                                'All product stock levels look healthy!',
                              ),
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...state.lowStockItems.take(5).map(
                          (item) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.crimsonSoft,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.crimson.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.warning_amber_rounded,
                                  color: AppColors.crimson,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.product,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${item.quantity} / min ${item.minimumStock}',
                                  style: const TextStyle(
                                    color: AppColors.crimson,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                  // Role Permissions Matrix
                  const SizedBox(height: 18),
                  Text(
                    s.t('សិទ្ធិប្រើប្រាស់តាមតួនាទី', 'Role Permissions'),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _permRow(
                          s.t('គ្រប់គ្រងការកម្ម៉ង់ (Orders)', 'Manage Orders'),
                          role.canManageOrders,
                        ),
                        _permRow(
                          s.t('កែប្រែស្តុកទំនិញ (Stock)', 'Adjust Inventory Stock'),
                          role.canManageStock,
                        ),
                        _permRow(
                          s.t('មើលបញ្ជីអតិថិជន (Customers)', 'View Customers'),
                          role.canViewCustomers,
                        ),
                        _permRow(
                          s.t('បន្ថែម / កែប្រែទំនិញ (Products)', 'Create & Edit Products'),
                          role.canCreateEditProducts,
                        ),
                        _permRow(
                          s.t('របាយការណ៍ហិរញ្ញវត្ថុ (Reports)', 'Financial Reports'),
                          role.canViewReports,
                        ),
                        _permRow(
                          s.t('លុបទំនិញ (Delete Products)', 'Delete Products'),
                          role.canDeleteProducts,
                        ),
                        _permRow(
                          s.t('គ្រប់គ្រងបុគ្គលិក (Staff)', 'Manage Staff Accounts'),
                          role.canManageStaff,
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kpiCard({
    required IconData icon,
    required Color color,
    required String title,
    required String value,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: color,
                height: 1.2,
              ),
            ),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _permRow(String label, bool allowed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(
            allowed ? Icons.check_circle_rounded : Icons.lock_outline_rounded,
            size: 18,
            color: allowed ? AppColors.success : AppColors.textMuted,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                color: allowed ? AppColors.textPrimary : AppColors.textMuted,
                fontWeight: allowed ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
