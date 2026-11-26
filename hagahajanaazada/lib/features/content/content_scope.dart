import 'package:flutter/widgets.dart';

import 'data/content_repository.dart';
import 'domain/content_localizer.dart';

/// Provides the content repository and visibility policy to the widget tree.
class ContentScope extends InheritedWidget {
  const ContentScope({
    super.key,
    required this.repository,
    required this.policy,
    required super.child,
  });

  final ContentRepository repository;
  final ContentVisibilityPolicy policy;

  static ContentScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ContentScope>();
    assert(scope != null, 'No ContentScope above this widget.');
    return scope!;
  }

  @override
  bool updateShouldNotify(ContentScope oldWidget) =>
      repository != oldWidget.repository || policy != oldWidget.policy;
}
