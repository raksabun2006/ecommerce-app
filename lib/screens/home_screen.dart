import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../models/product.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import '../widgets/product_card.dart';
import 'auth/login_screen.dart';
import 'product_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenExplore;
  final VoidCallback onOpenCart;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.onOpenExplore,
    required this.onOpenCart,
    required this.onOpenProfile,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _bannerController = PageController();
  int _bannerIndex = 0;
  String? _selectedCategoryId; // null = All, '_deals' = Deals
  String? _addingProductId;

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  Future<void> _handleAddToCart(Product product) async {
    final state = AppStateScope.read(context);
    if (!state.isLoggedIn) {
      final loggedIn = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (loggedIn != true || !mounted) return;
    }
    setState(() => _addingProductId = product.id);
    try {
      await state.addToCart(product.id, quantity: 1);
      if (!mounted) return;
      showAppSnackBar(
        context,
        state.s.t(
          'បានបន្ថែម "${product.name}" ចូលកន្ត្រកទំនិញ',
          'Added "${product.name}" to cart',
        ),
        actionLabel: state.s.t('មើលកន្ត្រក', 'View Cart'),
        onAction: widget.onOpenCart,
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

  Future<void> _handleToggleWishlist(Product product) async {
    final state = AppStateScope.read(context);
    if (!state.isLoggedIn) {
      final loggedIn = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (loggedIn != true || !mounted) return;
    }
    try {
      await state.toggleWishlist(product.id);
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
        isError: true,
      );
    }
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
    if (n.contains('home') || n.contains('kitchen')) {
      return Icons.home_outlined;
    }
    return Icons.shopping_bag_outlined;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final topPad = MediaQuery.of(context).padding.top;

    final List<Product> filteredProducts;
    if (_selectedCategoryId == '_deals') {
      filteredProducts = state.products.where((p) => p.hasDiscount).toList();
    } else if (_selectedCategoryId != null) {
      filteredProducts = state.products
          .where((p) => p.category?.id == _selectedCategoryId)
          .toList();
    } else {
      filteredProducts = state.products;
    }

    final bannerCount =
        state.promotions.isNotEmpty ? state.promotions.length : 1;
    final featuredImage = state.products
        .where((p) => p.imageUrl.isNotEmpty)
        .map((p) => p.imageUrl)
        .firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await state.refreshStoreData();
          if (state.isLoggedIn) await state.refreshUserData();
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Top Bar: Blue Brand Icon + Search Bar + Language + Notification Bell
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, topPad + 10, 16, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: widget.onOpenProfile,
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.shopping_bag_outlined,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: widget.onOpenExplore,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardFill,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.search_rounded,
                                color: AppColors.textMuted,
                                size: 19,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  s.searchHint,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const LanguageToggleChip(),
                    const SizedBox(width: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        if (state.isLoggedIn) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NotificationsScreen(),
                            ),
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginScreen(),
                            ),
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Badge(
                          isLabelVisible: state.unreadNotifications > 0,
                          label: Text(
                            '${state.unreadNotifications}',
                            style: const TextStyle(fontSize: 9.5),
                          ),
                          backgroundColor: AppColors.crimson,
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            size: 23,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Category Icon Tiles Strip (All, Deals, + Live API Categories)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 16),
                child: SizedBox(
                  height: 82,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _categoryIconTile(
                        icon: Icons.grid_view_rounded,
                        label: s.all,
                        selected: _selectedCategoryId == null,
                        onTap: () => setState(() => _selectedCategoryId = null),
                      ),
                      _categoryIconTile(
                        icon: Icons.local_offer_outlined,
                        label: s.t('ប្រូម៉ូសិន', 'Deals'),
                        selected: _selectedCategoryId == '_deals',
                        onTap: () =>
                            setState(() => _selectedCategoryId = '_deals'),
                      ),
                      ...state.categories.map((cat) {
                        return _categoryIconTile(
                          icon: _iconForCategory(cat.name),
                          label: cat.name,
                          selected: _selectedCategoryId == cat.id,
                          onTap: () =>
                              setState(() => _selectedCategoryId = cat.id),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),

            // Royal Blue Gradient Hero Banner ("SHOPPING ONLINE / Up to ... Off")
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  children: [
                    SizedBox(
                      height: 158,
                      child: PageView.builder(
                        controller: _bannerController,
                        itemCount: bannerCount,
                        onPageChanged: (i) => setState(() => _bannerIndex = i),
                        itemBuilder: (context, index) {
                          final promo = state.promotions.isNotEmpty
                              ? state.promotions[index]
                              : null;
                          return _buildBlueHeroBanner(
                            context,
                            state,
                            promo,
                            featuredImage,
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(bannerCount, (i) {
                        final active = _bannerIndex == i;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: active ? 18 : 6,
                          height: 5,
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primary
                                : AppColors.border,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),

            // 3-Column Trust Bar (exact match to UI kit!)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: _trustItem(
                        icon: Icons.local_shipping_outlined,
                        title: s.t('ដឹកជញ្ជូនរហ័ស', 'Fast Shipping'),
                        subtitle: s.t('ទូទាំង ២៥ ខេត្ត', 'All 25 provinces'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _trustItem(
                        icon: Icons.qr_code_2_rounded,
                        title: 'Bakong KHQR',
                        subtitle: s.t('បង់ប្រាក់ភ្លាមៗ', 'Instant scan'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _trustItem(
                        icon: Icons.verified_user_outlined,
                        title: s.t('សុវត្ថិភាព', 'Secure Pay'),
                        subtitle: s.t('ទំនិញសុទ្ធ ១០០%', '100% protected'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // "Recommended for you" + blue "View all"
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      s.t('ទំនិញណែនាំសម្រាប់អ្នក', 'Recommended for you'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    GestureDetector(
                      onTap: widget.onOpenExplore,
                      child: Text(
                        s.seeAll,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Product Grid / Loading Skeleton / Error / Empty
            if (state.isLoadingStore && state.products.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (_, _) => _skeletonCard(),
                    childCount: 4,
                  ),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                ),
              )
            else if (state.storeError != null && state.products.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 46,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        state.storeError!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: () => state.refreshStoreData(),
                        child: Text(s.retry),
                      ),
                    ],
                  ),
                ),
              )
            else if (filteredProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    s.noData,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = filteredProducts[index];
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
                        onAddToCart: () => _handleAddToCart(product),
                        onToggleWishlist: () => _handleToggleWishlist(product),
                      );
                    },
                    childCount: filteredProducts.length,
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
      ),
    );
  }

  Widget _categoryIconTile({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 66,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primarySoft : AppColors.cardFill,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? AppColors.primary : AppColors.border,
                    width: selected ? 1.3 : 1,
                  ),
                ),
                child: Icon(
                  icon,
                  size: 24,
                  color: selected ? AppColors.primary : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlueHeroBanner(
    BuildContext context,
    AppState state,
    DiscountPromotion? promo,
    String? featuredImage,
  ) {
    final s = state.s;
    final headline = promo != null
        ? promo.name.toUpperCase()
        : s.appName.toUpperCase();
    final subline = promo != null
        ? '${s.t("បញ្ចុះតម្លៃរហូតដល់", "Up to")} ${promo.badgeText.replaceFirst("-", "")} ${s.t("", "Off")}'
        : s.t('ទិញទំនិញងាយស្រួលនៅកម្ពុជា', 'Shop Smarter in Cambodia');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF0A58CA),
              Color(0xFF1677FF),
              Color(0xFF389BFF),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -24,
              child: Container(
                width: 130,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
              child: Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          headline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17.5,
                            fontWeight: FontWeight.w800,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.92),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: widget.onOpenExplore,
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primary,
                            minimumSize: const Size(0, 34),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          child: Text(
                            s.t('ទិញឥឡូវ', 'Shop Now'),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: Center(
                      child: featuredImage != null && featuredImage.isNotEmpty
                          ? Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  featuredImage,
                                  height: 92,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                    size: 44,
                                  ),
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.shopping_cart_outlined,
                              color: Colors.white,
                              size: 48,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _trustItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: AppColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.2,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: AppColors.textMuted,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.cardFill,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            height: 12,
            width: 86,
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 12,
            width: 55,
            decoration: BoxDecoration(
              color: AppColors.cardFill,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ],
      ),
    );
  }
}
