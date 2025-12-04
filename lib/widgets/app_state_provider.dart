import 'package:flutter/material.dart';
import '../models/app_state.dart';

/// InheritedNotifier to provide AppState
class AppStateProvider extends InheritedNotifier {
  AppStateProvider({Key? key, required Widget child})
      : super(key: key, notifier: AppState.instance, child: child);

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    return provider!.notifier as AppState;
  }
}
