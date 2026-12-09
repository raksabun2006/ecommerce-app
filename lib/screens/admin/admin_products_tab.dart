import 'package:flutter/material.dart';
import '../../core/api_client.dart';
import '../../core/app_theme.dart';
import '../../core/currency_formatter.dart';
import '../../core/user_role.dart';
import '../../models/product.dart';
import '../../state/app_state.dart';
import '../../widgets/common_widgets.dart';

class AdminProductsTab extends StatefulWidget {
  const AdminProductsTab({super.key});

  @override
  State<AdminProductsTab> createState() => _AdminProductsTabState();
}

class _AdminProductsTabState extends State<AdminProductsTab> {
  int _segment = 0; // 0 = Products, 1 = Categories
  String _query = '';
  String? _selectedCategoryId;
  String _statusFilter = 'ALL'; // ALL, ACTIVE, DRAFT, INACTIVE, ARCHIVED
  bool _onlyLowStock = false;

  Future<void> _showStockSheet(Product product) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _AdjustStockSheet(product: product),
    );
  }

  Future<void> _showProductFormSheet({Product? existing}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProductFormSheet(existing: existing),
    );
  }

  Future<void> _showCategoryDialog({ProductCategory? existing}) {
    return showDialog<void>(
      context: context,
      builder: (_) => _CategoryFormDialog(existing: existing),
    );
  }

  Future<void> _confirmDeleteCategory(ProductCategory cat, int count) async {
    final state = AppStateScope.read(context);
    final s = state.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(s.t('លុបប្រភេទទំនិញនេះ?', 'Delete Category?')),
        content: Text(
          count > 0
              ? s.t(
                  'ប្រភេទ "${cat.name}" មានទំនិញ $count មុខ។ តើអ្នកពិតជាចង់សាកល្បងលុបមែនទេ?',
                  '"${cat.name}" has $count linked products. Delete anyway?',
                )
              : cat.name,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await state.deleteCategory(cat.id);
      if (!mounted) return;
      if (_selectedCategoryId == cat.id) {
        setState(() => _selectedCategoryId = null);
      }
      showAppSnackBar(
        context,
        s.t('បានលុបប្រភេទទំនិញជោគជ័យ', 'Category deleted'),
      );
    } catch (e) {
      if (!mounted) return;
      final msg = ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer);
      final isFk = msg.toLowerCase().contains('foreign key') ||
          msg.toLowerCase().contains('referenced record');
      showAppSnackBar(
        context,
        isFk
            ? s.t(
                'មិនអាចលុបប្រភេទដែលកំពុងមានទំនិញប្រើប្រាស់បានទេ សូមប្តូរប្រភេទទំនិញជាមុនសិន',
                'Cannot delete a category that still has products assigned to it.',
              )
            : msg,
        isError: true,
      );
    }
  }

  Future<void> _confirmDeleteProduct(Product p) async {
    final state = AppStateScope.read(context);
    final s = state.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(s.t('លុបទំនិញនេះ?', 'Delete Product?')),
        content: Text(p.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(s.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.crimson),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.confirm),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    try {
      await state.deleteAdminProduct(p.id);
      if (!mounted) return;
      showAppSnackBar(context, s.t('បានលុបទំនិញ', 'Product deleted'));
    } catch (e) {
      if (!mounted) return;
      final msg = ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer);
      final isFkError = msg.toLowerCase().contains('foreign key') ||
          msg.toLowerCase().contains('referenced record');
      if (isFkError) {
        final archive = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            title: Text(s.t('មិនអាចលុបទំនិញបានទេ', 'Cannot Delete Product')),
            content: Text(
              s.t(
                'ទំនិញ "${p.name}" ត្រូវបានប្រើក្នុងការកម្ម៉ង់ ឬស្តុករួចហើយ។ តើអ្នកចង់បិទលក់ (Archive) ជំនួសវិញទេ?',
                '"${p.name}" is already linked to existing orders or stock records. Archive it to hide from the store instead?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.t('បិទលក់ (Archive)', 'Archive')),
              ),
            ],
          ),
        );
        if (archive == true && mounted) {
          try {
            await state.updateAdminProduct(
              id: p.id,
              sku: p.sku,
              barcode: p.barcode,
              name: p.name,
              imageUrl: p.imageUrl,
              description: p.description,
              price: p.price,
              costPrice: p.costPrice,
              stockQuantity: p.stockQuantity,
              category: p.category,
              status: 'ARCHIVED',
            );
            if (!mounted) return;
            showAppSnackBar(
              context,
              s.t('បានបិទលក់ទំនិញជោគជ័យ (Archived)', 'Product archived'),
            );
          } catch (archiveErr) {
            if (!mounted) return;
            showAppSnackBar(
              context,
              ApiClient.extractErrorMessage(
                archiveErr,
                isKhmer: state.isKhmer,
              ),
              isError: true,
            );
          }
        }
      } else {
        showAppSnackBar(context, msg, isError: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final role = state.currentRole;

    final allProducts =
        state.adminProducts.isNotEmpty ? state.adminProducts : state.products;
    final activeCount =
        allProducts.where((p) => p.status.toUpperCase() == 'ACTIVE').length;
    final lowStockCount =
        allProducts.where((p) => p.stockQuantity <= 5).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('ទំនិញ និង ប្រភេទ', 'Products & Categories')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      floatingActionButton: role.canCreateEditProducts
          ? FloatingActionButton.extended(
              heroTag: 'fab_add_product',
              onPressed: () {
                if (_segment == 0) {
                  _showProductFormSheet();
                } else {
                  _showCategoryDialog();
                }
              },
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: Text(
                _segment == 0
                    ? s.t('បន្ថែមទំនិញ', 'Add Product')
                    : s.t('បន្ថែមប្រភេទ', 'Add Category'),
              ),
            )
          : null,
      body: Column(
        children: [
          // Clean Segmented Switcher (Products | Categories)
          Container(
            color: AppColors.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _segmentBtn(
                      '${s.t("ទំនិញ", "Products")} (${allProducts.length})',
                      _segment == 0,
                      () => setState(() => _segment = 0),
                    ),
                  ),
                  Expanded(
                    child: _segmentBtn(
                      '${s.t("ប្រភេទ", "Categories")} (${state.categories.length})',
                      _segment == 1,
                      () => setState(() => _segment = 1),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Expanded(
            child: _segment == 0
                ? _buildProductsView(
                    state: state,
                    allProducts: allProducts,
                    activeCount: activeCount,
                    lowStockCount: lowStockCount,
                  )
                : _buildCategoriesView(state: state, allProducts: allProducts),
          ),
        ],
      ),
    );
  }

  Widget _segmentBtn(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? AppColors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(9),
          border: selected ? Border.all(color: AppColors.border) : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildProductsView({
    required AppState state,
    required List<Product> allProducts,
    required int activeCount,
    required int lowStockCount,
  }) {
    final s = state.s;
    final role = state.currentRole;
    final q = _query.trim().toLowerCase();

    final filtered = allProducts.where((p) {
      if (_selectedCategoryId != null &&
          p.category?.id != _selectedCategoryId) {
        return false;
      }
      if (_statusFilter != 'ALL' && p.status.toUpperCase() != _statusFilter) {
        return false;
      }
      if (_onlyLowStock && p.stockQuantity > 5) {
        return false;
      }
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.barcode.toLowerCase().contains(q);
    }).toList();

    return Column(
      children: [
        // Compact Summary & Filters
        Container(
          color: AppColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(
            children: [
              // Quick Stats Chips
              Row(
                children: [
                  Expanded(
                    child: _miniStatPill(
                      label: s.t('សរុប', 'Total'),
                      value: '${allProducts.length}',
                      active: !_onlyLowStock && _statusFilter == 'ALL',
                      onTap: () => setState(() {
                        _onlyLowStock = false;
                        _statusFilter = 'ALL';
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatPill(
                      label: s.t('កំពុងលក់', 'Active'),
                      value: '$activeCount',
                      active: !_onlyLowStock && _statusFilter == 'ACTIVE',
                      accent: AppColors.success,
                      onTap: () => setState(() {
                        _onlyLowStock = false;
                        _statusFilter =
                            _statusFilter == 'ACTIVE' ? 'ALL' : 'ACTIVE';
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _miniStatPill(
                      label: s.t('ស្តុកតិច', 'Low Stock'),
                      value: '$lowStockCount',
                      active: _onlyLowStock,
                      accent: AppColors.crimson,
                      onTap: () => setState(() {
                        _onlyLowStock = !_onlyLowStock;
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Search + Status Menu
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: s.searchHint,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<String>(
                    initialValue: _statusFilter,
                    onSelected: (v) => setState(() => _statusFilter = v),
                    child: Container(
                      height: 46,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.filter_list_rounded,
                            size: 18,
                            color: AppColors.textPrimary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _statusFilter == 'ALL' ? s.all : _statusFilter,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    itemBuilder: (_) => [
                      PopupMenuItem(value: 'ALL', child: Text(s.all)),
                      const PopupMenuItem(value: 'ACTIVE', child: Text('ACTIVE')),
                      const PopupMenuItem(value: 'DRAFT', child: Text('DRAFT')),
                      const PopupMenuItem(
                        value: 'INACTIVE',
                        child: Text('INACTIVE'),
                      ),
                      const PopupMenuItem(
                        value: 'ARCHIVED',
                        child: Text('ARCHIVED'),
                      ),
                    ],
                  ),
                ],
              ),
              if (state.categories.isNotEmpty) ...[
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _catFilterPill(
                        s.all,
                        _selectedCategoryId == null,
                        () => setState(() => _selectedCategoryId = null),
                      ),
                      ...state.categories.map(
                        (c) => _catFilterPill(
                          c.name,
                          _selectedCategoryId == c.id,
                          () => setState(() => _selectedCategoryId = c.id),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(),

        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              await Future.wait([
                state.refreshAdminData(),
                state.refreshStoreData(),
              ]);
            },
            child: filtered.isEmpty
                ? ListView(
                    children: [
                      SizedBox(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.inventory_2_outlined,
                                size: 48,
                                color: AppColors.textMuted,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                s.noData,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final p = filtered[index];
                      final profit = p.effectivePrice - p.costPrice;
                      final isLow = p.stockQuantity <= 5;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    color: AppColors.background,
                                    child: p.imageUrl.isNotEmpty
                                        ? Image.network(
                                            p.imageUrl,
                                            fit: BoxFit.cover,
                                            errorBuilder: (_, _, _) =>
                                                const Icon(
                                              Icons.inventory_2_outlined,
                                              color: AppColors.textMuted,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.inventory_2_outlined,
                                            color: AppColors.textMuted,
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
                                        children: [
                                          Expanded(
                                            child: Text(
                                              p.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleSmall,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          _statusBadge(p.status),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          if (p.category != null &&
                                              p.category!.name.isNotEmpty) ...[
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primarySoft,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                p.category!.name,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                          ],
                                          Expanded(
                                            child: Text(
                                              p.sku,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Row(
                                        children: [
                                          Text(
                                            CurrencyFormatter.usd(
                                              p.effectivePrice,
                                            ),
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.crimson,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            CurrencyFormatter.khr(
                                              p.effectivePrice,
                                            ),
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isLow
                                                  ? AppColors.crimsonSoft
                                                  : AppColors.successSoft,
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Text(
                                              '${s.t("ស្តុក", "Stock")}: ${p.stockQuantity}',
                                              style: TextStyle(
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w700,
                                                color: isLow
                                                    ? AppColors.crimson
                                                    : AppColors.success,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (p.costPrice > 0)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(top: 2),
                                          child: Text(
                                            '${s.t("តម្លៃដើម", "Cost")}: ${CurrencyFormatter.usd(p.costPrice)} • ${s.t("ចំណេញ", "Margin")}: ${profit >= 0 ? "+" : ""}${CurrencyFormatter.usd(profit)}',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: () => _showStockSheet(p),
                                  icon: const Icon(
                                    Icons.warehouse_outlined,
                                    size: 16,
                                  ),
                                  label: Text(s.t('កែស្តុក', 'Stock')),
                                ),
                                if (role.canCreateEditProducts)
                                  TextButton.icon(
                                    onPressed: () =>
                                        _showProductFormSheet(existing: p),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: Text(s.t('កែប្រែ', 'Edit')),
                                  ),
                                if (role.canDeleteProducts)
                                  TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.crimson,
                                    ),
                                    onPressed: () => _confirmDeleteProduct(p),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 16,
                                    ),
                                    label: Text(s.t('លុប', 'Delete')),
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
    );
  }

  Widget _buildCategoriesView({
    required AppState state,
    required List<Product> allProducts,
  }) {
    final s = state.s;
    final role = state.currentRole;

    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([state.refreshStoreData(), state.refreshAdminData()]);
      },
      child: state.categories.isEmpty
          ? ListView(
              children: [
                SizedBox(
                  height: 320,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.category_outlined,
                          size: 48,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          s.noData,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 92),
              itemCount: state.categories.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final cat = state.categories[index];
                final count = allProducts
                    .where((p) => p.category?.id == cat.id)
                    .length;

                return Material(
                  color: AppColors.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    onTap: () {
                      setState(() {
                        _selectedCategoryId = cat.id;
                        _segment = 0;
                      });
                    },
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.folder_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    title: Text(
                      cat.name,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '$count ${s.t("មុខទំនិញ • ចុចដើម្បីមើល", "products • Tap to filter")}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (role.canCreateEditProducts)
                          IconButton(
                            tooltip: s.t('កែឈ្មោះ', 'Rename'),
                            onPressed: () =>
                                _showCategoryDialog(existing: cat),
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        if (role.canDeleteProducts)
                          IconButton(
                            tooltip: s.t('លុប', 'Delete'),
                            onPressed: () => _confirmDeleteCategory(cat, count),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: AppColors.crimson,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _miniStatPill({
    required String label,
    required String value,
    required bool active,
    required VoidCallback onTap,
    Color? accent,
  }) {
    final c = accent ?? AppColors.primary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: active ? c.withValues(alpha: 0.1) : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? c : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: active ? c : AppColors.textSecondary,
                ),
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: active ? c : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _catFilterPill(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.background,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBadge(String status) {
    final up = status.toUpperCase();
    Color bg = AppColors.primarySoft;
    Color fg = AppColors.textSecondary;
    if (up == 'ACTIVE') {
      bg = AppColors.successSoft;
      fg = AppColors.success;
    } else if (up == 'INACTIVE') {
      bg = AppColors.warningSoft;
      fg = AppColors.warning;
    } else if (up == 'ARCHIVED') {
      bg = AppColors.crimsonSoft;
      fg = AppColors.crimson;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        up,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}

class _AdjustStockSheet extends StatefulWidget {
  final Product product;

  const _AdjustStockSheet({required this.product});

  @override
  State<_AdjustStockSheet> createState() => _AdjustStockSheetState();
}

class _AdjustStockSheetState extends State<_AdjustStockSheet> {
  String _type = 'IN';
  final _qtyCtrl = TextEditingController(text: '10');
  final _reasonCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  int _previewNewStock() {
    final cur = widget.product.stockQuantity;
    final val = int.tryParse(_qtyCtrl.text.trim()) ?? 0;
    if (_type == 'IN') return cur + val;
    if (_type == 'OUT') return (cur - val).clamp(0, 999999);
    return val.clamp(0, 999999);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    final s = state.s;
    final preview = _previewNewStock();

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
              '${s.t("កែស្តុកទំនិញ", "Adjust Stock")}: ${widget.product.name}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${s.t("បច្ចុប្បន្ន", "Current")}: ${widget.product.stockQuantity}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
                  Text(
                    '${s.t("ស្តុកថ្មី", "New")}: $preview',
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: ['IN', 'OUT', 'ADJUSTMENT'].map((t) {
                final sel = _type == t;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: InkWell(
                      onTap: () => setState(() => _type = t),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? AppColors.primary : AppColors.background,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: sel ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          t == 'IN'
                              ? s.t('+ ចូលស្តុក', '+ IN')
                              : t == 'OUT'
                                  ? s.t('- ដកស្តុក', '- OUT')
                                  : s.t('កំណត់ថ្មី', 'SET'),
                          style: TextStyle(
                            color: sel ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _qtyCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _type == 'ADJUSTMENT'
                    ? s.t('ចំនួនស្តុកគោលដៅថ្មី', 'New Target Stock Quantity')
                    : s.t('ចំនួន', 'Quantity'),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [5, 10, 25, 50].map((preset) {
                return ActionChip(
                  label: Text('+$preset'),
                  onPressed: () {
                    setState(() => _qtyCtrl.text = '$preset');
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _reasonCtrl,
              decoration: InputDecoration(
                labelText: s.t('មូលហេតុ (ស្រេចចិត្ត)', 'Reason (optional)'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving
                  ? null
                  : () async {
                      final numVal = int.tryParse(_qtyCtrl.text.trim());
                      if (numVal == null || numVal < 0) return;
                      setState(() => _saving = true);
                      try {
                        await state.adjustProductStock(
                          productId: widget.product.id,
                          type: _type,
                          quantity: _type == 'ADJUSTMENT' ? null : numVal,
                          targetQuantity:
                              _type == 'ADJUSTMENT' ? numVal : null,
                          reason: _reasonCtrl.text,
                        );
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        showAppSnackBar(
                          context,
                          s.t(
                            'បានធ្វើបច្ចុប្បន្នភាពស្តុកជោគជ័យ',
                            'Stock updated!',
                          ),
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
                        if (mounted) setState(() => _saving = false);
                      }
                    },
              child: _saving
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

class _ProductFormSheet extends StatefulWidget {
  final Product? existing;

  const _ProductFormSheet({this.existing});

  @override
  State<_ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<_ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _skuCtrl;
  late final TextEditingController _barcodeCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _costCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _imageCtrl;
  late final TextEditingController _descCtrl;
  String? _selectedCategoryId;
  late String _status;
  bool _saving = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final code = DateTime.now().millisecondsSinceEpoch % 1000000;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _skuCtrl = TextEditingController(text: e?.sku ?? 'SKU-$code');
    _barcodeCtrl = TextEditingController(text: e?.barcode ?? 'MART-$code');
    _priceCtrl = TextEditingController(text: e?.price.toString() ?? '');
    _costCtrl = TextEditingController(text: e?.costPrice.toString() ?? '0');
    _stockCtrl =
        TextEditingController(text: e?.stockQuantity.toString() ?? '10');
    _imageCtrl = TextEditingController(text: e?.imageUrl ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _status = e?.status ?? 'ACTIVE';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _barcodeCtrl.dispose();
    _priceCtrl.dispose();
    _costCtrl.dispose();
    _stockCtrl.dispose();
    _imageCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _generateCodes() {
    final code = DateTime.now().millisecondsSinceEpoch % 1000000;
    final prefix = _nameCtrl.text.trim().length >= 3
        ? _nameCtrl.text
            .trim()
            .substring(0, 3)
            .toUpperCase()
            .replaceAll(RegExp(r'[^A-Z0-9]'), 'P')
        : 'PRD';
    setState(() {
      _skuCtrl.text = '$prefix-$code';
      _barcodeCtrl.text = 'MART-$prefix-$code';
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final categories = state.categories;

    if (!_initialized) {
      _initialized = true;
      final existingCatId = widget.existing?.category?.id;
      if (existingCatId != null &&
          categories.any((c) => c.id == existingCatId)) {
        _selectedCategoryId = existingCatId;
      } else if (categories.isNotEmpty) {
        _selectedCategoryId = categories.first.id;
      }
    } else if (_selectedCategoryId != null &&
        !categories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId =
          categories.isNotEmpty ? categories.first.id : null;
    }

    final parsedPrice = double.tryParse(_priceCtrl.text.trim()) ?? 0;
    final parsedCost = double.tryParse(_costCtrl.text.trim()) ?? 0;
    final profit = parsedPrice - parsedCost;
    final marginPct = parsedPrice > 0 ? (profit / parsedPrice) * 100 : 0.0;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header + Live Image Preview
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.existing == null
                              ? s.t('បន្ថែមទំនិញថ្មី', 'Add New Product')
                              : s.t('កែប្រែទំនិញ', 'Edit Product'),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          s.t(
                            'បំពេញព័ត៌មានទំនិញខាងក្រោម',
                            'Fill in the product details below',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        border: Border.all(color: AppColors.border),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: _imageCtrl.text.trim().isNotEmpty
                          ? Image.network(
                              _imageCtrl.text.trim(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.broken_image_outlined,
                                color: AppColors.textMuted,
                              ),
                            )
                          : const Icon(
                              Icons.image_outlined,
                              color: AppColors.textMuted,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: s.t('ឈ្មោះទំនិញ *', 'Product Name *'),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return s.t('សូមបញ្ចូលឈ្មោះទំនិញ', 'Product name is required');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _skuCtrl,
                      decoration: const InputDecoration(labelText: 'SKU *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? s.t('ត្រូវការ SKU', 'Required')
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _barcodeCtrl,
                      decoration: const InputDecoration(labelText: 'Barcode'),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    tooltip: s.t('បង្កើតកូដស្វ័យប្រវត្តិ', 'Auto-generate'),
                    onPressed: _generateCodes,
                    icon: const Icon(Icons.auto_awesome_rounded, size: 19),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _priceCtrl,
                      onChanged: (_) => setState(() {}),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: s.t('តម្លៃលក់ (USD) *', 'Price (USD) *'),
                      ),
                      validator: (v) {
                        final p = double.tryParse(v?.trim() ?? '');
                        if (p == null || p < 0) {
                          return s.t('តម្លៃមិនត្រឹមត្រូវ', 'Invalid price');
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _costCtrl,
                      onChanged: (_) => setState(() {}),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: s.t('តម្លៃដើម (USD)', 'Cost (USD)'),
                      ),
                    ),
                  ),
                ],
              ),
              if (parsedPrice > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${CurrencyFormatter.khr(parsedPrice)} • ${s.t("ចំណេញ", "Profit")}: ${CurrencyFormatter.usd(profit)} (${marginPct.toStringAsFixed(0)}%)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: profit >= 0 ? AppColors.success : AppColors.crimson,
                    ),
                  ),
                ),
              const SizedBox(height: 10),

              // Stock & Category (+ Quick Add Category)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 100,
                    child: TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: s.t('ស្តុក *', 'Stock *'),
                      ),
                      validator: (v) {
                        final q = int.tryParse(v?.trim() ?? '');
                        if (q == null || q < 0) {
                          return s.t('មិនត្រឹមត្រូវ', 'Invalid');
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: categories.isNotEmpty
                        ? DropdownButtonFormField<String>(
                            initialValue: _selectedCategoryId,
                            isExpanded: true,
                            decoration: InputDecoration(labelText: s.categories),
                            items: categories
                                .map(
                                  (c) => DropdownMenuItem(
                                    value: c.id,
                                    child: Text(
                                      c.name,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (id) =>
                                setState(() => _selectedCategoryId = id),
                          )
                        : OutlinedButton.icon(
                            onPressed: () async {
                              await showDialog<void>(
                                context: context,
                                builder: (_) => const _CategoryFormDialog(),
                              );
                            },
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(s.t('បន្ថែមប្រភេទ', 'New Category')),
                          ),
                  ),
                  if (categories.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: IconButton.filledTonal(
                        tooltip: s.t('បន្ថែមប្រភេទថ្មី', 'New Category'),
                        onPressed: () async {
                          final created = await showDialog<ProductCategory?>(
                            context: context,
                            builder: (_) => const _CategoryFormDialog(),
                          );
                          if (created != null && mounted) {
                            setState(() => _selectedCategoryId = created.id);
                          }
                        },
                        icon: const Icon(Icons.add_rounded, size: 19),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),

              DropdownButtonFormField<String>(
                initialValue: const ['ACTIVE', 'DRAFT', 'INACTIVE', 'ARCHIVED']
                        .contains(_status)
                    ? _status
                    : 'ACTIVE',
                decoration: InputDecoration(
                  labelText: s.t('ស្ថានភាព', 'Status'),
                ),
                items: const ['ACTIVE', 'DRAFT', 'INACTIVE', 'ARCHIVED']
                    .map((st) => DropdownMenuItem(value: st, child: Text(st)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _status = v);
                },
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _imageCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: s.t('តំណរូបភាព (Image URL)', 'Image URL'),
                  prefixIcon: const Icon(Icons.link_rounded, size: 19),
                ),
              ),
              const SizedBox(height: 10),

              TextFormField(
                controller: _descCtrl,
                maxLines: 2,
                decoration: InputDecoration(labelText: s.description),
              ),
              const SizedBox(height: 16),

              FilledButton(
                onPressed: _saving
                    ? null
                    : () async {
                        if (!_formKey.currentState!.validate()) return;
                        final price =
                            double.tryParse(_priceCtrl.text.trim()) ?? 0;
                        final cost = double.tryParse(_costCtrl.text.trim()) ?? 0;
                        final stock = int.tryParse(_stockCtrl.text.trim()) ?? 0;

                        final selectedCategory = categories
                            .where((c) => c.id == _selectedCategoryId)
                            .firstOrNull;

                        setState(() => _saving = true);
                        try {
                          if (widget.existing == null) {
                            await state.createAdminProduct(
                              sku: _skuCtrl.text,
                              barcode: _barcodeCtrl.text,
                              name: _nameCtrl.text,
                              imageUrl: _imageCtrl.text,
                              description: _descCtrl.text,
                              price: price,
                              costPrice: cost,
                              stockQuantity: stock,
                              category: selectedCategory,
                              status: _status,
                            );
                          } else {
                            await state.updateAdminProduct(
                              id: widget.existing!.id,
                              sku: _skuCtrl.text,
                              barcode: _barcodeCtrl.text,
                              name: _nameCtrl.text,
                              imageUrl: _imageCtrl.text,
                              description: _descCtrl.text,
                              price: price,
                              costPrice: cost,
                              stockQuantity: stock,
                              category: selectedCategory,
                              status: _status,
                            );
                          }
                          if (!context.mounted) return;
                          Navigator.pop(context);
                          showAppSnackBar(
                            context,
                            s.t('បានរក្សាទុកទំនិញជោគជ័យ', 'Product saved!'),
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
                          if (mounted) setState(() => _saving = false);
                        }
                      },
                child: _saving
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
      ),
    );
  }
}

class _CategoryFormDialog extends StatefulWidget {
  final ProductCategory? existing;

  const _CategoryFormDialog({this.existing});

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  late final TextEditingController _ctrl;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.existing?.name ?? '');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    final s = state.s;
    final isEdit = widget.existing != null;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        isEdit
            ? s.t('កែឈ្មោះប្រភេទទំនិញ', 'Rename Category')
            : s.t('បន្ថែមប្រភេទទំនិញថ្មី', 'New Category'),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _ctrl,
            autofocus: true,
            decoration: InputDecoration(
              labelText: s.t('ឈ្មោះប្រភេទ', 'Category Name'),
              errorText: _error,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: _saving
              ? null
              : () async {
                  final name = _ctrl.text.trim();
                  if (name.isEmpty) {
                    setState(
                      () => _error = s.t(
                        'សូមបញ្ចូលឈ្មោះប្រភេទ',
                        'Category name is required',
                      ),
                    );
                    return;
                  }
                  setState(() {
                    _saving = true;
                    _error = null;
                  });
                  try {
                    if (isEdit) {
                      await state.updateCategory(
                        id: widget.existing!.id,
                        name: name,
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      showAppSnackBar(
                        context,
                        s.t('បានកែប្រែប្រភេទជោគជ័យ', 'Category updated!'),
                      );
                    } else {
                      final created =
                          await state.adminService.createCategory(name);
                      await state.refreshStoreData();
                      if (!context.mounted) return;
                      Navigator.pop(context, created);
                      showAppSnackBar(
                        context,
                        s.t('បានបង្កើតប្រភេទថ្មីជោគជ័យ', 'Category created!'),
                      );
                    }
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
                      isError: true,
                    );
                  } finally {
                    if (mounted) setState(() => _saving = false);
                  }
                },
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(s.save),
        ),
      ],
    );
  }
}
