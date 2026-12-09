import 'package:flutter/material.dart';
import 'core/app_keys.dart';
import 'core/app_theme.dart';
import 'screens/admin/admin_shell.dart';
import 'screens/main_navigation.dart';
import 'screens/welcome_screen.dart';
import 'state/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState()..init();
  runApp(MartSystemKhApp(appState: appState));
}

class MartSystemKhApp extends StatelessWidget {
  final AppState appState;

  const MartSystemKhApp({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: appState,
      child: MaterialApp(
        title: 'Ecommerce App',
        scaffoldMessengerKey: rootScaffoldMessengerKey,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(),
        home: const RoleRootRouter(),
      ),
    );
  }
}

class RoleRootRouter extends StatelessWidget {
  const RoleRootRouter({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final Widget child;
    if (state.isInitializing) {
      child = const AppSplashScreen(key: ValueKey('splash_screen'));
    } else if (!state.hasSeenWelcome) {
      child = const WelcomeScreen(key: ValueKey('welcome_screen'));
    } else if (state.isBackofficeMode) {
      child = const AdminShell(key: ValueKey('admin_shell'));
    } else {
      child = const MainNavigation(key: ValueKey('customer_shell'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: child,
    );
  }
}
