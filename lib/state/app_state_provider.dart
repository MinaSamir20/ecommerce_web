import 'package:flutter/material.dart';
import 'package:ecommerce_web/state/app_state.dart';

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  /// Access the AppState notifier. If [listen] is true, the widget will rebuild
  /// whenever AppState notifies its listeners.
  static AppState of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
      assert(provider != null, 'No AppStateProvider found in context');
      return provider!.notifier!;
    } else {
      final element = context.getElementForInheritedWidgetOfExactType<AppStateProvider>();
      assert(element != null, 'No AppStateProvider found in context');
      final provider = element!.widget as AppStateProvider;
      return provider.notifier!;
    }
  }
}
