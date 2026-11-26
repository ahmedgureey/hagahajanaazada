import 'package:flutter/material.dart';

import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/localization_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../../../core/widgets/status_badges.dart';
import '../../content/content_scope.dart';
import '../../content/domain/content_enums.dart';
import '../application/washing_controllers.dart';
import '../domain/washing_module.dart';
import '../washing_scope.dart';
import 'equipment_screen.dart';
import 'preparation_screen.dart';
import 'washing_step_screen.dart';
import 'widgets/guide_widgets.dart';

/// Entry point of the washing module for one gender: equipment,
/// preparation and the step-by-step guide, with resume / restart.
class WashingOverviewScreen extends StatefulWidget {
  const WashingOverviewScreen({super.key, required this.gender});

  final DeceasedGender gender;

  @override
  State<WashingOverviewScreen> createState() => _WashingOverviewScreenState();
}

class _WashingOverviewScreenState extends State<WashingOverviewScreen> {
  Future<_Loaded>? _loaded;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loaded ??= _load();
  }

  Future<_Loaded> _load() async {
    final scope = WashingScope.of(context);
    final policy = ContentScope.of(context).policy;
    final module = await scope.repository.load();
    final availability = GuideAvailability.of(module, widget.gender, policy);
    final checklist = EquipmentChecklistController(
      gender: widget.gender,
      equipment: module.equipment,
      store: scope.store,
    );
    await checklist.restore();
    WashingGuideController? guide;
    if (availability case GuideAvailable(:final steps)) {
      guide = WashingGuideController(gender: widget.gender, steps: steps, store: scope.store);
      await guide.restore();
    }
    return _Loaded(module, availability, checklist, guide);
  }

  @override
  void dispose() {
    _loaded?.then((l) {
      l.checklist.dispose();
      l.guide?.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final male = widget.gender == DeceasedGender.male;
    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: Text(male ? l10n.washingTitleMale : l10n.washingTitleFemale),
      ),
      body: SafeArea(
        child: FutureBuilder<_Loaded>(
          future: _loaded,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: ContentStateNotice(text: l10n.contentLoadError, icon: Icons.error_outline),
              );
            }
            if (!snapshot.hasData) return const SizedBox.shrink();
            return _OverviewBody(gender: widget.gender, loaded: snapshot.data!);
          },
        ),
      ),
    );
  }
}

class _Loaded {
  _Loaded(this.module, this.availability, this.checklist, this.guide);
  final WashingModule module;
  final GuideAvailability availability;
  final EquipmentChecklistController checklist;
  final WashingGuideController? guide;
}

class _OverviewBody extends StatelessWidget {
  const _OverviewBody({required this.gender, required this.loaded});

  final DeceasedGender gender;
  final _Loaded loaded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final module = loaded.module;
    final policy = ContentScope.of(context).policy;
    final prep = module.preparationFor(gender);
    final isDraft = switch (loaded.availability) {
      GuideAvailable(:final isDraft) => isDraft,
      _ => !module.productionReady,
    };
    LocaleScope.of(context); // rebuild on language change

    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
      children: [
        Text(l10n.washingIntro, style: textTheme.bodyLarge?.copyWith(color: AppColors.muted)),
        const SizedBox(height: 16),
        if (isDraft)
          DraftNotice(key: const ValueKey('washing-draft-banner'), text: l10n.draftGuideBanner),
        if (module.errors.isNotEmpty) ...[
          const SizedBox(height: 12),
          ContentStateNotice(
            key: const ValueKey('washing-invalid-content'),
            text: l10n.contentPartiallyInvalid,
            icon: Icons.report_gmailerrorred_outlined,
          ),
        ],
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: loaded.checklist,
          builder: (context, _) => _EntryCard(
            key: const ValueKey('open-equipment'),
            number: 1,
            icon: Icons.inventory_2_outlined,
            title: l10n.equipmentTitle,
            subtitle: l10n.equipmentReady(loaded.checklist.checkedCount, loaded.checklist.total),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => EquipmentScreen(controller: loaded.checklist),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        _EntryCard(
          key: const ValueKey('open-preparation'),
          number: 2,
          icon: Icons.checklist_rtl,
          title: l10n.preparationTitle,
          subtitle: l10n.preparationCount(prep.length),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => PreparationScreen(gender: gender, items: prep, policy: policy),
            ),
          ),
        ),
        const SizedBox(height: 12),
        switch (loaded.availability) {
          GuideAvailable(:final isDraft) => _GuideCard(controller: loaded.guide!, isDraft: isDraft),
          GuideWithheld() => ContentStateNotice(
            key: const ValueKey('guide-withheld'),
            text: l10n.guideWithheld,
          ),
          GuideEmpty() => ContentStateNotice(
            key: const ValueKey('guide-empty'),
            text: l10n.guideEmpty,
          ),
        },
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    super.key,
    required this.number,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int number;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryTint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: textTheme.titleMedium),
                      Text(subtitle, style: textTheme.bodySmall),
                    ],
                  ),
                ),
                const Icon(DirectionalIcons.forward, color: AppColors.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.controller, required this.isDraft});

  final WashingGuideController controller;
  final bool isDraft;

  Future<void> _open(BuildContext context) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => WashingStepScreen(controller: controller, isDraft: isDraft),
    ),
  );

  Future<void> _confirmRestart(BuildContext context) async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.restartConfirmTitle),
        content: Text(l10n.restartConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            key: const ValueKey('restart-confirm'),
            style: FilledButton.styleFrom(minimumSize: const Size(88, 48)),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.restartAction),
          ),
        ],
      ),
    );
    if (ok == true) await controller.restart();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final primaryLabel = c.completed
            ? l10n.reviewAgain
            : c.canResume
            ? l10n.resumeGuide(c.stepNumber)
            : l10n.startGuide;
        return Container(
          key: const ValueKey('guide-card'),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFDCE7E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.water_drop_outlined, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.stepGuideTitle, style: textTheme.titleMedium)),
                  if (c.completed)
                    Container(
                      key: const ValueKey('guide-completed-badge'),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.guideCompletedBadge,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(l10n.stepCount(c.total), style: textTheme.bodySmall),
              if (c.canResume) ...[
                const SizedBox(height: 12),
                StepProgressBar(current: c.index, total: c.total, label: l10n.progress),
                const SizedBox(height: 6),
                Text(
                  l10n.stepProgress(c.stepNumber, c.total),
                  key: const ValueKey('guide-progress-text'),
                  style: textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 14),
              FilledButton(
                key: const ValueKey('guide-primary'),
                onPressed: () async {
                  if (c.completed) await c.restart();
                  if (context.mounted) await _open(context);
                },
                child: Text(primaryLabel),
              ),
              if (c.canResume || c.completed)
                TextButton(
                  key: const ValueKey('guide-restart'),
                  style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                  onPressed: () => _confirmRestart(context),
                  child: Text(l10n.restartGuide),
                ),
            ],
          ),
        );
      },
    );
  }
}
