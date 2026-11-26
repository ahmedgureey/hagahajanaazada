import 'package:flutter/widgets.dart';

import 'data/guide_module_repository.dart';
import 'data/guide_progress_store.dart';
import 'domain/guide_module_content.dart';

/// Provides each module's content repository and the shared local
/// progress store.
class GuideModulesScope extends InheritedWidget {
  const GuideModulesScope({
    super.key,
    required this.repositories,
    required this.store,
    required super.child,
  });

  final Map<GuideModuleKind, GuideModuleRepository> repositories;
  final GuideProgressStore store;

  static GuideModulesScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<GuideModulesScope>();
    assert(scope != null, 'No GuideModulesScope above this widget.');
    return scope!;
  }

  GuideModuleRepository repository(GuideModuleKind kind) =>
      repositories[kind] ?? (throw StateError('No repository registered for ${kind.key}'));

  @override
  bool updateShouldNotify(GuideModulesScope oldWidget) =>
      repositories != oldWidget.repositories || store != oldWidget.store;
}

/// Which modules exist in this build. A completion screen links to the next
/// module only once it is available.
abstract final class ModuleAvailability {
  static const bool shrouding = true;
  static const bool prayer = true;
}
