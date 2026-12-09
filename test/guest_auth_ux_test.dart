import 'package:ecommerce_app/main.dart';
import 'package:ecommerce_app/screens/auth/login_screen.dart';
import 'package:ecommerce_app/screens/auth/register_screen.dart';
import 'package:ecommerce_app/screens/main_navigation.dart';
import 'package:ecommerce_app/screens/welcome_screen.dart';
import 'package:ecommerce_app/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'AppSplashScreen and WelcomeScreen render cleanly on compact screen and transition to store',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()
        ..isInitializing = true
        ..hasSeenWelcome = false;

      await tester.pumpWidget(MartSystemKhApp(appState: state));
      await tester.pump();
      expect(find.byType(AppSplashScreen), findsOneWidget);

      // Finish initializing -> shows WelcomeScreen
      state.isInitializing = false;
      state.notifyListeners();
      await tester.pumpAndSettle();
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.text('ចាប់ផ្តើមទិញទំនិញ'), findsOneWidget);

      // Swipe through slide 2 (Bakong KHQR) and slide 3 (Delivery)
      await tester.drag(find.byType(PageView), const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('ទូទាត់ភ្លាមៗ និងសុវត្ថិភាពតាម KHQR'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-320, 0));
      await tester.pumpAndSettle();
      expect(find.text('ដឹកជញ្ជូនរហ័សទូទាំង ២៥ រាជធានី-ខេត្ត'), findsOneWidget);

      // Switch language to English on WelcomeScreen
      await tester.tap(find.text('ខ្មែរ'));
      await tester.pumpAndSettle();
      expect(find.text('Fast Delivery Across Cambodia'), findsOneWidget);
      expect(find.text('Start Shopping'), findsOneWidget);

      // Tap Start Shopping -> completes welcome and opens MainNavigation
      state.setCustomerTab(4);
      await tester.tap(find.text('Start Shopping'));
      await tester.pumpAndSettle();
      expect(find.byType(MainNavigation), findsOneWidget);
      expect(state.hasSeenWelcome, isTrue);
    },
  );

  testWidgets(
    'Guest screens on Account, Cart, and Orders render contextual UX without overflow and navigate cleanly',
    (tester) async {
      // Test on a compact 360x640 phone screen to ensure zero layout overflow
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = AppState()..isInitializing = false;
      state.setCustomerTab(4);
      await tester.pumpWidget(MartSystemKhApp(appState: state));
      await tester.pumpAndSettle();

      // Verify Account tab (guest state)
      expect(find.text('ចូលរួមជាសមាជិក ដើម្បីទទួលអត្ថប្រយោជន៍'), findsOneWidget);
      expect(find.text('បង្កើតគណនីថ្មី (ឥតគិតថ្លៃ)'), findsOneWidget);
      expect(find.text('បន្តជាមួយគណនី Google'), findsOneWidget);

      // Tap Create Free Account -> opens RegisterScreen
      await tester.tap(find.text('បង្កើតគណនីថ្មី (ឥតគិតថ្លៃ)'));
      await tester.pumpAndSettle();
      expect(find.byType(RegisterScreen), findsOneWidget);
      expect(find.text('ព័ត៌មានផ្ទាល់ខ្លួន'), findsOneWidget);
      expect(find.text('សុវត្ថិភាពគណនី'), findsOneWidget);

      // Tapping Sign In tab when opened directly from guest screen navigates to LoginScreen
      await tester.tap(find.text('ចូលគណនី').first);
      await tester.pumpAndSettle();
      expect(find.byType(LoginScreen), findsOneWidget);

      // Pop LoginScreen back to Account guest screen
      Navigator.pop(tester.element(find.byType(LoginScreen)));
      await tester.pumpAndSettle();

      // Switch to Cart tab (guest state)
      await tester.tap(find.byIcon(Icons.shopping_cart_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text('រក្សាទុកកន្ត្រក និងទូទាត់កាន់តែរហ័ស'), findsOneWidget);

      // Switch to Orders tab (guest state)
      await tester.tap(find.byIcon(Icons.receipt_long_outlined).last);
      await tester.pumpAndSettle();
      expect(find.text('តាមដានរាល់ការកម្ម៉ង់របស់អ្នកផ្ទាល់'), findsOneWidget);

      // Toggle language to English and verify English copy renders cleanly
      await tester.tap(find.text('ខ្មែរ').last);
      await tester.pumpAndSettle();
      expect(find.text('Track Every Order in Real Time'), findsOneWidget);
      expect(find.text('Create Free Account'), findsOneWidget);
      expect(find.text('Continue with Google'), findsOneWidget);
    },
  );
}
