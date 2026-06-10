import 'package:flutter/material.dart';
import 'package:ecommerce_web/core/theme/app_theme.dart';
import 'package:ecommerce_web/state/app_state.dart';
import 'package:ecommerce_web/state/app_state_provider.dart';
import 'package:ecommerce_web/features/auth/models/user_role.dart';
import 'package:ecommerce_web/features/customer_portal/views/customer_shell.dart';
import 'package:ecommerce_web/features/dashboard/views/dashboard_shell.dart';
import 'package:ecommerce_web/core/widgets/loading_overlay.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      notifier: AppState(),
      child: MaterialApp(
        title: 'Indigo Market E-Commerce',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AppRootShell(),
      ),
    );
  }
}

/// The root layout widget that listens to global state changes, switches shells based on roles,
/// and applies global overlays (like glassmorphism loading).
class AppRootShell extends StatelessWidget {
  const AppRootShell({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);

    // Switch portals depending on active user role
    Widget activeShell;
    switch (appState.currentRole) {
      case UserRole.seller:
        activeShell = const DashboardShell();
        break;
      case UserRole.customer:
      default:
        activeShell = const CustomerShell();
        break;
    }

    // Wrap the active shell in a global loading overlay
    return LoadingOverlay(
      isLoading: appState.isLoading,
      message: appState.loadingMessage,
      child: activeShell,
    );
  }
}
