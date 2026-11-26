import 'package:flutter/widgets.dart';

import 'data/washing_progress_store.dart';
import 'data/washing_repository.dart';

/// Provides the washing content repository and local progress store.
class WashingScope extends InheritedWidget {
  const WashingScope({
    super.key,
    required this.repository,
    required this.store,
    required super.child,
  });

  final WashingRepository repository;
  final WashingProgressStore store;

  static WashingScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<WashingScope>();
    assert(scope != null, 'No WashingScope above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(WashingScope oldWidget) =>
      repository != oldWidget.repository || store != oldWidget.store;
}

/// Later modules. The washing completion screen links to shrouding only
/// once it exists.
abstract final class ModuleAvailability {
  static const bool shrouding = false;
}
