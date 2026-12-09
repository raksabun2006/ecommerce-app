import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../models/product.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';
import 'auth/login_screen.dart';
import 'product_detail_screen.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategoryId;
  String _sortBy = 'default';
  bool _searchingBarcode = false;
  String? _addingProductId;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String name) {
    final n = name.toLowerCase();
    if (n.contains('drink') || n.contains('beverage') || n.contains('ភេសជ្ជ')) {
      return Icons.local_drink_outlined;
    }
    if (n.contains('food') || n.contains('snack') || n.contains('អាហារ')) {
      return Icons.fastfood_outlined;
    }
    if (n.contains('coffee') || n.contains('tea') || n.contains('កាហ្វេ')) {
      return Icons.coffee_outlined;
    }
    if (n.contains('beauty') || n.contains('skin') || n.contains('care')) {
      return Icons.spa_outlined;
    }
    if (n.contains('electr') || n.contains('phone') || n.contains('tech')) {
      return Icons.watch_outlined;
    }
    if (n.contains('cloth') || n.contains('fashion') || n.contains('shoe')) {
      return Icons.checkroom_outlined;
    }
    return Icons.shopping_bag_outlined;
  }

  Future<void> _lookupBarcode() async {
    final code = _searchCtrl.text.trim();
    if (code.isEmpty) return;
    final state = AppStateScope.read(context);
    setState(() => _searchingBarcode = true);
    try {
      final product = await state.lookupBarcode(code);
      if (!mounted) return;
      if (product != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetailScreen(product: product),
          ),
        );
      } else {
        showAppSnackBar(
          context,
          state.s.t(
            'រកមិនឃើញទំនិញសម្រាប់បាកូដ "$code" ទេ',
            'No product found for barcode "$code"',
          ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _searchingBarcode = false);
    }
  }

  Future<void> _addToCart(Product product) async {
    final state = AppStateScope.read(context);
    if (!state.isLoggedIn) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => _addingProductId = product.id);
    try {
      await state.addToCart(product.id);
      if (!mounted) return;
      showAppSnackBar(
        context,
        state.s.t(
          'បានបន្ថែម "${product.name}" ចូលកន្ត្រក',
          'Added "${product.name}" to cart',
        ),
        actionLabel: state.s.t('មើលកន្ត្រក', 'View Cart'),
        onAction: () => state.setCustomerTab(2),
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _addingProductId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;

    final q = _query.trim().toLowerCase();
    final filtered = state.products.where((p) {
      final matchesCat =
          _selectedCategoryId == null || p.category?.id == _selectedCategoryId;
      if (!matchesCat) return false;
      if (q.isEmpty) return true;
      return p.name.toLowerCase().contains(q) ||
          p.sku.toLowerCase().contains(q) ||
          p.barcode.toLowerCase().contains(q) ||
          (p.category?.name.toLowerCase().contains(q) ?? false);
    }).toList();

    switch (_sortBy) {
      case 'price_asc':
        filtered.sort((a, b) => a.effectivePrice.compareTo(b.effectivePrice));
        break;
      case 'price_desc':
        filtered.sort((a, b) => b.effectivePrice.compareTo(a.effectivePrice));
        break;
      case 'discount':
        filtered.sort(
          (a, b) => (b.discountPercent ?? 0).compareTo(a.discountPercent ?? 0),
        );
        break;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(s.categories),
        actions: [
          PopupMenuButton<String>(
            initialValue: _sortBy,
            onSelected: (v) => setState(() => _sortBy = v),
            icon: const Icon(Icons.sort_rounded),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'default',
                child: Text(s.t('លំនាំដើម', 'Default')),
              ),
              PopupMenuItem(
                value: 'price_asc',
                child: Text(s.t('តម្លៃ៖ ទាប -> ខ្ពស់', 'Price: Low to High')),
              ),
              PopupMenuItem(
                value: 'price_desc',
                child: Text(s.t('តម្លៃ៖ ខ្ពស់ -> ទាប', 'Price: High to Low')),
              ),
              PopupMenuItem(
                value: 'discount',
                child: Text(s.t('បញ្ចុះតម្លៃច្រើនជាងគេ', 'Biggest Discount')),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Search + Barcode Row
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (v) => setState(() => _query = v),
                      decoration: InputDecoration(
                        hintText: s.searchHint,
                        isDense: true,
                        prefixIcon: const Icon(Icons.search_rounded, size: 20),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchCtrl.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(Icons.close_rounded, size: 18),
                              )
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: s.barcodeLookup,
                    child: FilledButton(
                      onPressed: _searchingBarcode ? null : _lookupBarcode,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(48, 48),
                        padding: EdgeInsets.zero,
                      ),
                      child: _searchingBarcode
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.qr_code_scanner_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 3-Column Visual Category Grid (matching Left Phone of UI Kit!)
          if (state.categories.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.categories,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (_selectedCategoryId != null)
                      GestureDetector(
                        onTap: () => setState(() => _selectedCategoryId = null),
                        child: Text(
                          s.all,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final cat = state.categories[index];
                    final selected = _selectedCategoryId == cat.id;
                    final count = state.products
                        .where((p) => p.category?.id == cat.id)
                        .length;
                    return InkWell(
                      onTap: () => setState(
                        () => _selectedCategoryId = selected ? null : cat.id,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primarySoft
                              : AppColors.cardFill,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color:
                                selected ? AppColors.primary : AppColors.border,
                            width: selected ? 1.3 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _iconForCategory(cat.name),
                              size: 26,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              cat.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '$count ${s.t("មុខ", "items")}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: state.categories.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.05,
                ),
              ),
            ),
          ],

          // Products Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    s.t('ទំនិញទាំងអស់', 'Best Selling Products'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${filtered.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          if (filtered.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.search_off_rounded,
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
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final product = filtered[index];
                    return ProductCard(
                      product: product,
                      isWishlisted: state.wishlist.containsProduct(product.id),
                      isAdding: _addingProductId == product.id,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProductDetailScreen(product: product),
                          ),
                        );
                      },
                      onAddToCart: () => _addToCart(product),
                      onToggleWishlist: () async {
                        if (!state.isLoggedIn) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                          return;
                        }
                        await state.toggleWishlist(product.id);
                      },
                    );
                  },
                  childCount: filtered.length,
                ),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 220,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.68,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
