import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/app_theme.dart';
import '../core/currency_formatter.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'payment_qr_screen.dart';
import 'profile_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final CouponValidation? initialCoupon;
  final String? initialCouponCode;

  const CheckoutScreen({
    super.key,
    this.initialCoupon,
    this.initialCouponCode,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  late final TextEditingController _couponCtrl;
  final _noteCtrl = TextEditingController();
  String _deliveryMethod = 'DELIVERY';
  String? _selectedAddressId;
  CouponValidation? _appliedCoupon;
  bool _applyingCoupon = false;
  bool _placingOrder = false;

  @override
  void initState() {
    super.initState();
    _appliedCoupon = widget.initialCoupon;
    _couponCtrl = TextEditingController(
      text: widget.initialCouponCode ?? widget.initialCoupon?.code ?? '',
    );
  }

  @override
  void dispose() {
    _couponCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double _computeSubtotal(CartModel cart) {
    if (cart.subtotal > 0) return cart.subtotal;
    return cart.items.fold<double>(
      0.0,
      (sum, item) =>
          sum +
          (item.lineTotal > 0 ? item.lineTotal : item.unitPrice * item.quantity),
    );
  }

  double _computeItemDiscount(CartModel cart) {
    if (cart.discount > 0) return cart.discount;
    return cart.items.fold<double>(
      0.0,
      (sum, item) => sum + item.discountAmount,
    );
  }

  Future<void> _addAddress() async {
    final created = await showAddAddressSheet(context);
    if (!mounted) return;
    if (created != null && created.id.isNotEmpty) {
      setState(() => _selectedAddressId = created.id);
    } else {
      setState(() {});
    }
  }

  Future<void> _applyCoupon(double subtotal) async {
    final code = _couponCtrl.text.trim();
    if (code.isEmpty) return;
    FocusScope.of(context).unfocus();
    final state = AppStateScope.read(context);
    setState(() => _applyingCoupon = true);
    try {
      final result = await state.validateCoupon(code, subtotal);
      if (!mounted) return;
      if (result.valid) {
        setState(() => _appliedCoupon = result);
        showAppSnackBar(
          context,
          result.message.isNotEmpty
              ? result.message
              : state.s.t('ប្រើកូដបញ្ចុះតម្លៃជោគជ័យ!', 'Coupon applied!'),
        );
      } else {
        setState(() => _appliedCoupon = null);
        showAppSnackBar(
          context,
          result.message.isNotEmpty
              ? result.message
              : state.s.t('កូដបញ្ចុះតម្លៃមិនត្រឹមត្រូវទេ', 'Invalid coupon code'),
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
      if (mounted) setState(() => _applyingCoupon = false);
    }
  }

  Future<void> _placeOrder() async {
    if (_placingOrder) return;
    final state = AppStateScope.read(context);
    final s = state.s;
    String? addressId = _selectedAddressId;

    if (_deliveryMethod == 'DELIVERY') {
      final validIds = state.addresses.map((a) => a.id).toSet();
      if (addressId == null || !validIds.contains(addressId)) {
        final def = state.addresses.where((a) => a.isDefault).toList();
        addressId = def.isNotEmpty
            ? def.first.id
            : (state.addresses.isNotEmpty ? state.addresses.first.id : null);
      }
      if (addressId == null) {
        // Guide user directly into adding an address instead of hitting a dead end
        showAppSnackBar(
          context,
          s.t(
            'សូមបន្ថែមអាសយដ្ឋានដឹកជញ្ជូនជាមុនសិន',
            'Please add a delivery address to continue',
          ),
        );
        await _addAddress();
        return;
      }
    }

    setState(() => _placingOrder = true);
    try {
      final result = await state.checkout(
        deliveryAddressId: _deliveryMethod == 'DELIVERY' ? addressId : null,
        deliveryMethod: _deliveryMethod,
        deliveryFee: _deliveryMethod == 'PICKUP' ? 0.0 : state.cart.deliveryFee,
        couponCode: _appliedCoupon?.valid == true ? _appliedCoupon!.code : null,
        note: _noteCtrl.text,
      );
      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentQrScreen(
            orderId: result.orderId,
            orderNumber: result.orderNumber,
            initialPayment: result.payment,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer),
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _placingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final s = state.s;
    final cart = state.cart;

    if (_selectedAddressId == null && state.addresses.isNotEmpty) {
      final def = state.addresses.where((a) => a.isDefault).toList();
      _selectedAddressId =
          def.isNotEmpty ? def.first.id : state.addresses.first.id;
    }

    final subtotal = _computeSubtotal(cart);
    final itemDiscount = _computeItemDiscount(cart);
    final couponSavings = _appliedCoupon?.discountAmount ?? 0.0;
    final totalDiscount = itemDiscount + couponSavings;
    final deliveryFee = _deliveryMethod == 'PICKUP' ? 0.0 : cart.deliveryFee;
    final grandTotal =
        (subtotal - totalDiscount + deliveryFee).clamp(0.0, double.infinity);

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(s.t('បញ្ជាក់ការកម្ម៉ង់', 'Checkout')),
        ),
        body: Column(
          children: [
            const CheckoutStepBar(currentStep: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
                children: [
                  // 1. Delivery Method
                  _sectionTitle(
                    context,
                    Icons.local_shipping_outlined,
                    s.t('វិធីសាស្រ្តទទួលទំនិញ', 'Delivery Method'),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _deliveryMethodCard(
                          icon: Icons.local_shipping_outlined,
                          title: s.homeDelivery,
                          subtitle: cart.deliveryFee == 0
                              ? s.t('ដឹកជញ្ជូនឥតគិតថ្លៃ', 'Free delivery')
                              : CurrencyFormatter.usd(cart.deliveryFee),
                          selected: _deliveryMethod == 'DELIVERY',
                          onTap: () =>
                              setState(() => _deliveryMethod = 'DELIVERY'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _deliveryMethodCard(
                          icon: Icons.store_mall_directory_outlined,
                          title: s.storePickup,
                          subtitle: s.t('ឥតគិតថ្លៃ • រហ័ស', 'Free • Fast'),
                          selected: _deliveryMethod == 'PICKUP',
                          onTap: () =>
                              setState(() => _deliveryMethod = 'PICKUP'),
                        ),
                      ),
                    ],
                  ),

                  // 2. Delivery Address
                  if (_deliveryMethod == 'DELIVERY') ...[
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _sectionTitle(
                          context,
                          Icons.location_on_outlined,
                          s.selectAddress,
                        ),
                        TextButton.icon(
                          onPressed: _addAddress,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 17),
                          label: Text(s.t('បន្ថែមថ្មី', 'Add New')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (state.addresses.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.add_location_alt_outlined,
                              color: AppColors.primary,
                              size: 28,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              s.t(
                                'មិនទាន់មានអាសយដ្ឋានដឹកជញ្ជូនទេ',
                                'No delivery address yet',
                              ),
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              s.t(
                                'បន្ថែមអាសយដ្ឋានរបស់អ្នក ឬប្តូរទៅមកយកនៅហាង',
                                'Add your address or switch to Store Pickup above.',
                              ),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: _addAddress,
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 42),
                              ),
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(s.addAddress),
                            ),
                          ],
                        ),
                      )
                    else
                      ...state.addresses.map((addr) {
                        final selected = _selectedAddressId == addr.id;
                        return InkWell(
                          onTap: () =>
                              setState(() => _selectedAddressId = addr.id),
                          borderRadius: BorderRadius.circular(14),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primarySoft
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: selected ? 1.4 : 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Icon(
                                    selected
                                        ? Icons.radio_button_checked
                                        : Icons.radio_button_off,
                                    color: selected
                                        ? AppColors.primary
                                        : AppColors.textMuted,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              '${addr.receiverName} • ${addr.phoneNumber}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                                fontSize: 13.5,
                                              ),
                                            ),
                                          ),
                                          if (addr.isDefault)
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                s.t('លំនាំដើម', 'Default'),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        addr.fullAddress,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: AppColors.textSecondary,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                  ],

                  // 3. Payment Method (Bakong KHQR)
                  const SizedBox(height: 18),
                  _sectionTitle(
                    context,
                    Icons.account_balance_wallet_outlined,
                    s.t('វិធីសាស្រ្តទូទាត់', 'Payment Method'),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8F8),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFE1232E).withValues(alpha: 0.45),
                        width: 1.3,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE1232E),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: const Text(
                                'KHQR',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.6,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      Text(
                                        s.bakongKhqr,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.successSoft,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          s.t('រហ័ស', 'Instant'),
                                          style: const TextStyle(
                                            color: AppColors.success,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.t(
                                      'ស្កេនជាមួយ Bakong, ABA, ACLEDA, Wing និងធនាគារទាំងអស់',
                                      'Scan with Bakong, ABA, ACLEDA, Wing & all KHQR apps',
                                    ),
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.check_circle_rounded,
                              color: Color(0xFFE1232E),
                              size: 21,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // 4. Order Items Summary
                  const SizedBox(height: 18),
                  _sectionTitle(
                    context,
                    Icons.shopping_bag_outlined,
                    '${s.t("ទំនិញក្នុងការកម្ម៉ង់", "Order Items")} (${cart.itemCount})',
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: List.generate(cart.items.length, (index) {
                        final item = cart.items[index];
                        final linePrice = item.finalLineTotal > 0
                            ? item.finalLineTotal
                            : item.finalUnitPrice * item.quantity;
                        return Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 44,
                                      height: 44,
                                      color: AppColors.cardFill,
                                      padding: const EdgeInsets.all(4),
                                      child: item.imageUrl.isNotEmpty
                                          ? Image.network(
                                              item.imageUrl,
                                              fit: BoxFit.contain,
                                              errorBuilder: (_, _, _) =>
                                                  const Icon(
                                                Icons.shopping_bag_outlined,
                                                size: 18,
                                                color: AppColors.textMuted,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.shopping_bag_outlined,
                                              size: 18,
                                              color: AppColors.textMuted,
                                            ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.productName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        Text(
                                          '${CurrencyFormatter.usd(item.finalUnitPrice)} × ${item.quantity}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    CurrencyFormatter.usd(linePrice),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (index < cart.items.length - 1) const Divider(),
                          ],
                        );
                      }),
                    ),
                  ),

                  // 5. Promo Code & Note
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _couponCtrl,
                          decoration: InputDecoration(
                            hintText: s.t('កូដបញ្ចុះតម្លៃ', 'Promo Code'),
                            isDense: true,
                            prefixIcon: const Icon(
                              Icons.confirmation_number_outlined,
                              size: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 44,
                        child: OutlinedButton(
                          onPressed: _applyingCoupon
                              ? null
                              : () => _applyCoupon(subtotal),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.primarySoft,
                            foregroundColor: AppColors.primary,
                            side: BorderSide(
                              color: AppColors.primary.withValues(alpha: 0.25),
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: _applyingCoupon
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(s.apply),
                        ),
                      ),
                    ],
                  ),
                  if (_appliedCoupon?.valid == true) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            color: AppColors.success,
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${_appliedCoupon!.code} (-${CurrencyFormatter.usd(_appliedCoupon!.discountAmount)})',
                              style: const TextStyle(
                                color: AppColors.success,
                                fontWeight: FontWeight.w600,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _appliedCoupon = null),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextField(
                    controller: _noteCtrl,
                    decoration: InputDecoration(
                      hintText: s.orderNote,
                      isDense: true,
                      prefixIcon: const Icon(
                        Icons.note_alt_outlined,
                        size: 18,
                      ),
                    ),
                  ),

                  // 6. Price Breakdown
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.cardFill,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        _summaryRow(
                          s.t('សរុបរង', 'Subtotal'),
                          CurrencyFormatter.usd(subtotal),
                        ),
                        if (totalDiscount > 0)
                          _summaryRow(
                            s.discount,
                            '-${CurrencyFormatter.usd(totalDiscount)}',
                            valueColor: AppColors.success,
                          ),
                        _summaryRow(
                          s.t('ថ្លៃដឹកជញ្ជូន', 'Delivery Fee'),
                          deliveryFee == 0
                              ? s.t('ឥតគិតថ្លៃ', 'Free')
                              : CurrencyFormatter.usd(deliveryFee),
                          valueColor:
                              deliveryFee == 0 ? AppColors.success : null,
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Divider(),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              s.total,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  CurrencyFormatter.usd(grandTotal),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                                Text(
                                  '≈ ${CurrencyFormatter.khr(grandTotal)}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textSecondary,
                                    fontWeight: FontWeight.w500,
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
            ),

            // Docked Place Order & Pay CTA
            Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            s.t('សរុបត្រូវបង់', 'Total'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.usd(grandTotal),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            CurrencyFormatter.khr(grandTotal),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed:
                              (_placingOrder || cart.items.isEmpty)
                                  ? null
                                  : _placeOrder,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            minimumSize: const Size(0, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _placingOrder
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.qr_code_2_rounded,
                                  size: 19,
                                ),
                          label: Text(
                            _placingOrder
                                ? s.t('កំពុងបង្កើត...', 'Creating...')
                                : s.t('បញ្ជាក់ និងបង់ប្រាក់', 'Place Order & Pay'),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, IconData icon, String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
        const SizedBox(width: 7),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }

  Widget _deliveryMethodCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.textSecondary,
                ),
                const Spacer(),
                Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  size: 18,
                  color: selected ? AppColors.primary : AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13.5,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13.5,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
