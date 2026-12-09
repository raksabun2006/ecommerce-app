import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/constants/app_colors.dart';
import '../core/currency_formatter.dart';
import '../models/product.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../shared/widgets/price_widget.dart';
import '../shared/widgets/rating_widget.dart';
import '../shared/widgets/quantity_selector.dart';
import '../shared/widgets/primary_button.dart';
import '../widgets/common_widgets.dart';
import 'auth/login_screen.dart';
import 'checkout_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  int _quantity = 1;
  int _selectedVariantIndex = 0;
  bool _adding = false;
  bool _buyingNow = false;
  bool _loadingReviews = true;
  ReviewSummary? _reviewSummary;
  List<ProductReview> _reviews = const [];

  bool get _isFashionCategory {
    final cat = widget.product.category?.name.toLowerCase() ?? '';
    return cat.contains('cloth') ||
        cat.contains('fashion') ||
        cat.contains('shoe') ||
        cat.contains('wear') ||
        cat.contains('apparel');
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReviews());
  }

  Future<void> _loadReviews() async {
    final state = AppStateScope.read(context);
    setState(() => _loadingReviews = true);
    try {
      final results = await Future.wait<dynamic>([
        state.storeService.getReviewSummary(widget.product.id).catchError(
              (_) => const ReviewSummary(averageRating: 0, totalReviews: 0),
            ),
        state.storeService.getProductReviews(widget.product.id).catchError(
              (_) => const PagedResponse<ProductReview>(
                content: [],
                pageNumber: 0,
                pageSize: 0,
                totalElements: 0,
                totalPages: 0,
                last: true,
              ),
            ),
      ]);
      if (!mounted) return;
      setState(() {
        _reviewSummary = results[0] as ReviewSummary;
        _reviews = (results[1] as PagedResponse<ProductReview>).content;
      });
    } finally {
      if (mounted) setState(() => _loadingReviews = false);
    }
  }

  void _goToCart() {
    final state = AppStateScope.read(context);
    state.setCustomerTab(2);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _addToCart({bool buyNow = false}) async {
    final state = AppStateScope.read(context);
    if (!state.isLoggedIn) {
      final ok = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      if (ok != true || !mounted) return;
    }
    setState(() {
      if (buyNow) {
        _buyingNow = true;
      } else {
        _adding = true;
      }
    });
    try {
      await state.addToCart(widget.product.id, quantity: _quantity);
      if (!mounted) return;
      if (buyNow) {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CheckoutScreen()),
        );
      } else {
        showAppSnackBar(
          context,
          'Added "${widget.product.name}" (x$_quantity) to cart',
          actionLabel: 'View Cart',
          onAction: _goToCart,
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
      if (mounted) {
        setState(() {
          _adding = false;
          _buyingNow = false;
        });
      }
    }
  }

  Future<void> _showWriteReviewDialog() async {
    final state = AppStateScope.read(context);
    if (!state.isLoggedIn) {
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
      return;
    }

    final submitted = await showDialog<bool>(
      context: context,
      builder: (_) => _WriteReviewDialog(productId: widget.product.id),
    );
    if (submitted == true && mounted) {
      await _loadReviews();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final product = widget.product;
    final inStock = product.stockQuantity > 0;
    final isWishlisted = state.wishlist.containsProduct(product.id);
    final totalPrice = product.effectivePrice * _quantity;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          product.category?.name.isNotEmpty == true
              ? product.category!.name
              : 'Product Details',
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final appState = AppStateScope.read(context);
              if (!appState.isLoggedIn) {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
                return;
              }
              await appState.toggleWishlist(product.id);
            },
            icon: Icon(
              isWishlisted
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isWishlisted ? AppColors.error : AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: _goToCart,
            icon: Badge(
              isLabelVisible: state.cart.itemCount > 0,
              label: Text('${state.cart.itemCount}'),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Product Image Showcase
                Container(
                  height: 280,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: product.imageUrl.isNotEmpty
                              ? Image.network(
                                  product.imageUrl,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.shopping_bag_outlined,
                                    size: 72,
                                    color: AppColors.textMuted,
                                  ),
                                )
                              : const Icon(
                                  Icons.shopping_bag_outlined,
                                  size: 72,
                                  color: AppColors.textMuted,
                                ),
                        ),
                      ),
                      if (product.hasDiscount &&
                          product.discountPercent != null)
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '-${product.discountPercent!.toStringAsFixed(0)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: inStock
                                ? AppColors.successSoft
                                : AppColors.errorSoft,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            inStock
                                ? 'In Stock (${product.stockQuantity})'
                                : 'Out of Stock',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color:
                                  inStock ? AppColors.success : AppColors.error,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Category Tag & Title
                if (product.category != null) ...[
                  Text(
                    product.category!.name.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),

                // Rating & Review Bar
                Row(
                  children: [
                    RatingWidget(
                      rating: _reviewSummary?.averageRating ?? 4.5,
                      reviewCount: _reviewSummary?.totalReviews ?? 12,
                      iconSize: 16,
                    ),
                    const SizedBox(width: 12),
                    if (product.discountName != null &&
                        product.discountName!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          product.discountName!,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                // Pricing Card
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Unit Price',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          PriceWidget(
                            price: product.effectivePrice,
                            originalPrice:
                                product.hasDiscount ? product.price : null,
                            fontSize: 20,
                          ),
                          Text(
                            '≈ ${CurrencyFormatter.khr(product.effectivePrice)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text(
                            'Quantity',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          QuantitySelector(
                            quantity: _quantity,
                            onChanged: (q) => setState(() => _quantity = q),
                            maxQuantity: product.stockQuantity > 0
                                ? product.stockQuantity
                                : 1,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Optional Fashion Variants (Only shown if category is fashion)
                if (_isFashionCategory) ...[
                  const Text(
                    'Options / Sizes',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(4, (index) {
                      final sizes = ['Standard', 'S', 'M', 'L'];
                      final selected = index == _selectedVariantIndex;
                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedVariantIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.primary : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.border,
                            ),
                          ),
                          child: Text(
                            sizes[index],
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                ],

                // Trust Badges Grid (Genuine Quality, Instant KHQR, Fast Delivery)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _trustBadge(
                          icon: Icons.verified_outlined,
                          title: 'Authentic',
                          subtitle: '100% Quality',
                        ),
                      ),
                      Container(height: 24, width: 1, color: AppColors.border),
                      Expanded(
                        child: _trustBadge(
                          icon: Icons.local_shipping_outlined,
                          title: 'Fast Shipping',
                          subtitle: '25 Provinces',
                        ),
                      ),
                      Container(height: 24, width: 1, color: AppColors.border),
                      Expanded(
                        child: _trustBadge(
                          icon: Icons.qr_code_2_rounded,
                          title: 'Bakong KHQR',
                          subtitle: 'Instant Pay',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Specifications / Info Table
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      if (product.category != null)
                        _specRow('Category', product.category!.name),
                      if (product.sku.isNotEmpty)
                        _specRow('SKU', product.sku),
                      if (product.barcode.isNotEmpty)
                        _specRow('Barcode', product.barcode),
                      _specRow('Stock Available', '${product.stockQuantity} units'),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Product Description Section
                const Text(
                  'Product Overview',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    product.description.isNotEmpty
                        ? product.description
                        : 'No additional description provided for this product.',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Reviews Header & List
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Customer Reviews',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showWriteReviewDialog,
                      icon: const Icon(Icons.rate_review_outlined, size: 16),
                      label: const Text('Write Review'),
                    ),
                  ],
                ),
                if (_loadingReviews)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                else if (_reviews.isEmpty)
                  const Text(
                    'No reviews yet. Be the first to review!',
                    style: TextStyle(
                        fontSize: 13, color: AppColors.textSecondary),
                  )
                else
                  ..._reviews.map(
                    (r) => Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                r.customerName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                              RatingWidget(rating: r.rating.toDouble()),
                            ],
                          ),
                          if (r.comment.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              r.comment,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Bottom Action Bar (Total + Add to Cart + Buy Now)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
              boxShadow: [
                BoxShadow(
                  color: Color(0x08000000),
                  blurRadius: 10,
                  offset: Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total ($_quantity ${_quantity == 1 ? "item" : "items"})',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            CurrencyFormatter.usd(totalPrice),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '(${CurrencyFormatter.khr(totalPrice)})',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: PrimaryButton(
                          text: 'Add to Cart',
                          isOutlined: true,
                          isLoading: _adding,
                          onPressed:
                              inStock ? () => _addToCart(buyNow: false) : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          text: 'Buy Now',
                          isLoading: _buyingNow,
                          onPressed:
                              inStock ? () => _addToCart(buyNow: true) : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _trustBadge({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(height: 2),
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          subtitle,
          style: const TextStyle(
            fontSize: 9.5,
            color: AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _specRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WriteReviewDialog extends StatefulWidget {
  final String productId;

  const _WriteReviewDialog({required this.productId});

  @override
  State<_WriteReviewDialog> createState() => _WriteReviewDialogState();
}

class _WriteReviewDialogState extends State<_WriteReviewDialog> {
  int _rating = 5;
  final _commentCtrl = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.read(context);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text('Write a Review'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final star = i + 1;
              return IconButton(
                onPressed: () => setState(() => _rating = star),
                icon: Icon(
                  star <= _rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: AppColors.gold,
                  size: 30,
                ),
              );
            }),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _commentCtrl,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Share your thoughts on this product...',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitting
              ? null
              : () async {
                  setState(() => _submitting = true);
                  try {
                    await state.storeService.submitReview(
                      productId: widget.productId,
                      rating: _rating,
                      comment: _commentCtrl.text,
                    );
                    if (!context.mounted) return;
                    Navigator.pop(context, true);
                    showAppSnackBar(context, 'Review submitted successfully!');
                  } catch (e) {
                    if (!context.mounted) return;
                    showAppSnackBar(
                      context,
                      ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
                      isError: true,
                    );
                  } finally {
                    if (mounted) setState(() => _submitting = false);
                  }
                },
          child: const Text('Submit'),
        ),
      ],
    );
  }
}
