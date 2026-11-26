import 'package:flutter/widgets.dart';

import 'application/content_sync_service.dart';
import 'application/content_version_manager.dart';
import 'data/local_data_source.dart';

/// Gives Settings access to the installed version and the update engine.
/// All fields are null on platforms without the local database (web
/// preview) — the app then runs on the bundled content alone.
class ContentSyncScope extends InheritedWidget {
  const ContentSyncScope({super.key, this.sync, this.versions, this.local, required super.child});

  final ContentSyncService? sync;
  final ContentVersionManager? versions;
  final LocalDataSource? local;

  static ContentSyncScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ContentSyncScope>();

  @override
  bool updateShouldNotify(ContentSyncScope old) =>
      sync != old.sync || versions != old.versions || local != old.local;
}
