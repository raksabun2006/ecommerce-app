import 'package:ecommerce_app/core/app_theme.dart';
import 'package:ecommerce_app/models/store_models.dart';
import 'package:ecommerce_app/screens/payment_qr_screen.dart';
import 'package:ecommerce_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Widget wrap(AppState state, Widget child) {
    return AppStateScope(
      notifier: state,
      child: MaterialApp(
        theme: AppTheme.build(),
        home: child,
      ),
    );
  }

  testWidgets(
    'KHQR payment screen renders Khmer UX, bank strip, enlarge modal, and no overflow on 360x640',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..isInitializing = false;
      final expiresAt =
          DateTime.now().add(const Duration(minutes: 4, seconds: 30)).toIso8601String();

      await tester.pumpWidget(
        wrap(
          state,
          PaymentQrScreen(
            orderId: 'ord-100',
            orderNumber: 'ORD-2026-001',
            initialPayment: PaymentQrModel(
              paymentId: 'pay-1',
              orderId: 'ord-100',
              qrString: '00020101021229300012kh.bakong.demo5802KH5912ECOMMERCEAPP',
              md5: 'deadbeef',
              amount: 12.50,
              currency: 'USD',
              status: 'PENDING',
              billNumber: 'BILL-8899',
              expiresAt: expiresAt,
              paid: false,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      // Verify KHQR branding, dual currency, bank badges, and Khmer CTA
      expect(find.text('KHQR'), findsAtLeastNWidgets(2));
      expect(find.text('\$12.50'), findsOneWidget);
      expect(find.textContaining('៛'), findsAtLeastNWidgets(1));
      expect(find.text('Bakong'), findsOneWidget);
      expect(find.text('ABA'), findsOneWidget);
      expect(find.text('ACLEDA'), findsOneWidget);
      expect(find.text('Wing'), findsOneWidget);
      expect(find.text('ពង្រីក QR'), findsOneWidget);

      // Open fullscreen QR modal
      await tester.ensureVisible(find.text('ពង្រីក QR'));
      await tester.pump();
      await tester.tap(find.text('ពង្រីក QR'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        find.text('ថតអេក្រង់ (Screenshot) ឬឱ្យទូរស័ព្ទផ្សេងស្កេន'),
        findsOneWidget,
      );

      // Close modal
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      // Switch to English via AppBar toggle
      await tester.tap(find.text('ខ្មែរ'));
      await tester.pump();
      expect(find.text('Enlarge QR'), findsOneWidget);
      expect(find.text("I've Paid • Verify Payment"), findsOneWidget);
    },
  );

  testWidgets(
    'KHQR paid receipt renders confirmed Khmer receipt card cleanly',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..isInitializing = false;

      await tester.pumpWidget(
        wrap(
          state,
          const PaymentQrScreen(
            orderId: 'ord-101',
            orderNumber: 'ORD-2026-002',
            initialPayment: PaymentQrModel(
              paymentId: 'pay-2',
              orderId: 'ord-101',
              qrString: '00020101021229300012kh.bakong.demo',
              md5: 'abc123',
              amount: 25.00,
              currency: 'USD',
              status: 'PAID',
              billNumber: 'BILL-9001',
              expiresAt: '',
              paid: true,
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('បង់ប្រាក់តាម KHQR ជោគជ័យ!'), findsOneWidget);
      expect(find.text('\$25.00'), findsOneWidget);
      expect(find.text('#ORD-2026-002'), findsOneWidget);
      expect(find.text('BILL-9001'), findsOneWidget);
      expect(find.text('បានបង់ប្រាក់'), findsOneWidget);
    },
  );
}
