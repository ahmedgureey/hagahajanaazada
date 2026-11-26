import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/localization/localization_config.dart';
import '../../core/theme/app_theme.dart';
import '../content_sync/application/content_sync_service.dart';
import '../content_sync/content_sync_scope.dart';

/// Settings block: offline availability, installed version, last update,
/// "check for updates", progress and result. Never blocks the guide.
class ContentUpdateSection extends StatefulWidget {
  const ContentUpdateSection({super.key});

  @override
  State<ContentUpdateSection> createState() => _ContentUpdateSectionState();
}

class _ContentUpdateSectionState extends State<ContentUpdateSection> {
  Future<DateTime?>? _lastSuccess;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _lastSuccess ??= ContentSyncScope.maybeOf(context)?.local?.lastSuccessfulSync();
  }

  void _refreshLast() {
    final next = ContentSyncScope.maybeOf(context)?.local?.lastSuccessfulSync();
    setState(() {
      _lastSuccess = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final scope = ContentSyncScope.maybeOf(context);
    final sync = scope?.sync;
    final versions = scope?.versions;
    final locale = Localizations.localeOf(context).toLanguageTag();

    Widget line(String text, {Key? key, Color? color}) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        text,
        key: key,
        style: textTheme.bodySmall?.copyWith(color: color),
      ),
    );

    return DecoratedBox(
      key: const ValueKey('content-updates'),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListenableBuilder(
          listenable: Listenable.merge([?sync, ?versions]),
          builder: (context, _) {
            final active = versions?.active;
            final state = sync?.state ?? const SyncState(SyncPhase.notConfigured);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sync, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.updatesTitle, style: textTheme.titleMedium)),
                  ],
                ),
                const SizedBox(height: 8),
                line(l10n.updatesOfflineReady, key: const ValueKey('updates-offline-ready')),
                if (active != null) ...[
                  line(
                    '${l10n.updatesInstalledVersion(active.version)} · '
                    '${active.source == 'remote' ? l10n.updatesSourceRemote : l10n.updatesSourceBundled}',
                    key: const ValueKey('updates-installed-version'),
                  ),
                  FutureBuilder<DateTime?>(
                    future: _lastSuccess,
                    builder: (context, snap) => line(
                      snap.data == null
                          ? l10n.updatesNever
                          : l10n.updatesLastSuccess(_formatDate(snap.data!, locale)),
                      key: const ValueKey('updates-last-success'),
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                _status(context, state),
                if (sync != null) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        key: const ValueKey('updates-check'),
                        onPressed: state.busy
                            ? null
                            : () async {
                                await sync.checkForUpdates();
                                if (mounted) _refreshLast();
                              },
                        icon: const Icon(Icons.refresh, size: 18),
                        label: Text(l10n.updatesCheck),
                      ),
                      if (state.phase == SyncPhase.updateAvailable)
                        FilledButton.icon(
                          key: const ValueKey('updates-download'),
                          onPressed: () async {
                            await sync.installPending();
                            if (mounted) _refreshLast();
                          },
                          icon: const Icon(Icons.download, size: 18),
                          label: Text(l10n.updatesDownload),
                        ),
                    ],
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _status(BuildContext context, SyncState state) {
    final l10n = context.l10n;
    final (String? text, Color color) = switch (state.phase) {
      SyncPhase.notConfigured => (l10n.updatesNotConfigured, AppColors.muted),
      SyncPhase.idle => (null, AppColors.muted),
      SyncPhase.checking => (l10n.updatesChecking, AppColors.muted),
      SyncPhase.upToDate => (l10n.updatesUpToDate, AppColors.primary),
      SyncPhase.updateAvailable => (
        l10n.updatesAvailable(state.remoteVersion ?? 0),
        AppColors.primary,
      ),
      SyncPhase.downloading => (l10n.updatesDownloading, AppColors.muted),
      SyncPhase.installing => (l10n.updatesInstalling, AppColors.muted),
      SyncPhase.success => (l10n.updatesSuccess(state.remoteVersion ?? 0), AppColors.primary),
      SyncPhase.offline => (l10n.updatesOffline, AppColors.draftFg),
      SyncPhase.failed => (
        state.failure == SyncFailure.storage ? l10n.updatesFailedStorage : l10n.updatesFailed,
        AppColors.draftFg,
      ),
    };
    if (text == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          text,
          key: ValueKey('updates-status-${state.phase.name}'),
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
        ),
        if (state.phase == SyncPhase.downloading) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(key: const ValueKey('updates-progress'), value: state.progress),
        ],
      ],
    );
  }
}

/// Numeric date and time. intl has no Somali date data, so Somali (and any
/// locale without data) uses the neutral numeric form instead of crashing.
String _formatDate(DateTime date, String locale) {
  final pattern = DateFormat('yyyy-MM-dd HH:mm', DateFormat.localeExists(locale) ? locale : 'en');
  return pattern.format(date.toLocal());
}
