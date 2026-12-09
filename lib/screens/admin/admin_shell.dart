import 'package:flutter/material.dart';
import '../../core/app_theme.dart';
import '../../core/user_role.dart';
import '../../state/app_state.dart';
import '../profile_screen.dart';
import 'admin_dashboard_tab.dart';
import 'admin_orders_tab.dart';
import 'admin_people_tab.dart';
import 'admin_products_tab.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final canManageStaff = state.currentRole.canManageStaff;

    final screens = [
      AdminDashboardTab(
        onOpenOrders: () => setState(() => _selectedIndex = 1),
        onOpenProducts: () => setState(() => _selectedIndex = 2),
      ),
      const AdminOrdersTab(),
      const AdminProductsTab(),
      const AdminPeopleTab(),
      const ProfileScreen(),
    ];

    final navItems = [
      (
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
        label: s.t('ទិដ្ឋភាព', 'Overview'),
      ),
      (
        icon: Icons.receipt_long_outlined,
        activeIcon: Icons.receipt_long_rounded,
        label: s.navOrders,
      ),
      (
        icon: Icons.inventory_2_outlined,
        activeIcon: Icons.inventory_2_rounded,
        label: s.t('ស្តុក', 'Stock'),
      ),
      (
        icon: Icons.groups_outlined,
        activeIcon: Icons.groups_rounded,
        label: canManageStaff
            ? s.t('បុគ្គលិក', 'People')
            : s.t('អតិថិជន', 'Customers'),
      ),
      (
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
        label: s.navAccount,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: List.generate(navItems.length, (index) {
                final item = navItems[index];
                final selected = _selectedIndex == index;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedIndex = index),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 23,
                            color: selected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.25,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
