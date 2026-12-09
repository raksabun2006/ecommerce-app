import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/api_client.dart';
import '../core/constants/app_colors.dart';
import '../core/currency_formatter.dart';
import '../models/store_models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';

class PaymentQrScreen extends StatefulWidget {
  final String orderId;
  final String orderNumber;
  final PaymentQrModel? initialPayment;

  const PaymentQrScreen({
    super.key,
    required this.orderId,
    required this.orderNumber,
    this.initialPayment,
  });

  @override
  State<PaymentQrScreen> createState() => _PaymentQrScreenState();
}

class _PaymentQrScreenState extends State<PaymentQrScreen> {
  PaymentQrModel? _payment;
  bool _loading = true;
  bool _checking = false;
  String? _error;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    _payment = widget.initialPayment;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_payment == null || _payment!.qrString.isEmpty) {
        _loadPaymentQr();
      } else {
        setState(() => _loading = false);
        _startPolling();
      }
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _startPolling() {
    _pollTimer?.cancel();
    if (_payment?.paid == true) return;
    _pollTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      _checkStatusSilently();
    });
  }

  Future<void> _loadPaymentQr() async {
    final state = AppStateScope.read(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final qr = await state.commerceService.getOrCreateOrderPaymentQr(widget.orderId);
      if (!mounted) return;
      setState(() => _payment = qr);
      _startPolling();
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _checkStatusSilently() async {
    if (!mounted || (_payment?.paid ?? false)) return;
    try {
      final state = AppStateScope.read(context);
      final updated = await state.commerceService.checkOrderPaymentStatus(widget.orderId);
      if (!mounted) return;
      if (updated.paid) {
        _pollTimer?.cancel();
        setState(() => _payment = updated);
        await state.refreshUserData();
        if (!mounted) return;
        showAppSnackBar(context, state.s.paymentPaid);
      }
    } catch (_) {}
  }

  Future<void> _verifyPayment() async {
    final state = AppStateScope.read(context);
    setState(() => _checking = true);
    try {
      final updated = await state.commerceService.checkOrderPaymentStatus(widget.orderId);
      if (!mounted) return;
      setState(() => _payment = updated);
      if (updated.paid) {
        _pollTimer?.cancel();
        await state.refreshUserData();
        if (!mounted) return;
        showAppSnackBar(context, state.s.paymentPaid);
      } else {
        showAppSnackBar(context, state.s.paymentPending);
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackBar(context, ApiClient.extractErrorMessage(e, isKhmer: state.isKhmer), isError: true);
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _openTabAndPopToRoot(int tabIndex) {
    final state = AppStateScope.read(context);
    state.setCustomerTab(tabIndex);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  Future<void> _copyText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    showAppSnackBar(context, 'Copied to clipboard');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStateScope.of(context).s;
    final isPaid = _payment?.paid == true;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(isPaid ? s.t('ការទូទាត់ជោគជ័យ', 'Payment Success') : s.t('ទូទាត់តាម Bakong KHQR', 'Bakong KHQR Payment')),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Center(child: LanguageToggleChip()),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        FilledButton(onPressed: _loadPaymentQr, child: Text(s.retry)),
                      ],
                    ),
                  ),
                )
              : isPaid
                  ? _buildSuccessView(context)
                  : _buildQrView(context),
    );
  }

  Widget _buildSuccessView(BuildContext context) {
    final s = AppStateScope.of(context).s;
    final amount = _payment?.amount ?? 0;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.success,
                child: Icon(Icons.check_rounded, size: 40, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text(
                s.t('បង់ប្រាក់បានជោគជ័យ!', 'Payment Successful!'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 8),
              Text(
                CurrencyFormatter.usd(amount),
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary),
              ),
              Text(
                '≈ ${CurrencyFormatter.khr(amount)}',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(s.t('លេខកម្ម៉ង់', 'Order Number')),
                  Text('#${widget.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: () => _openTabAndPopToRoot(3),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(s.t('មើលការកម្ម៉ង់', 'View Orders')),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => _openTabAndPopToRoot(0),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(s.t('បន្តទិញទំនិញ', 'Continue Shopping')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQrView(BuildContext context) {
    final s = AppStateScope.of(context).s;
    final amount = _payment?.amount ?? 0;
    final qrString = _payment?.qrString ?? '';

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE1232E),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text('KHQR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 8),
                        const Text('Bakong Payment', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      CurrencyFormatter.usd(amount),
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
                    ),
                    Text(
                      '≈ ${CurrencyFormatter.khr(amount)}',
                      style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    if (qrString.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.border),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: QrImageView(
                          data: qrString,
                          version: QrVersions.auto,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      s.t('ស្កេនជាមួយកម្មវិធីធនាគារណាមួយ', 'Scan with any banking app'),
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => _copyText(widget.orderNumber),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Order #${widget.orderNumber}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(width: 4),
                            const Icon(Icons.copy_rounded, size: 14, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _checking ? null : _verifyPayment,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: _checking
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.verified_rounded),
                label: Text(s.t('ពិនិត្យការទូទាត់', 'Verify Payment')),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed: () => _openTabAndPopToRoot(3),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                child: Text(s.t('បង់ប្រាក់ពេលក្រោយ', 'Pay Later')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
