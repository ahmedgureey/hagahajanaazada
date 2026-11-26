import 'package:flutter/material.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/localization/locale_controller.dart';
import '../../../core/localization/localization_config.dart';
import '../../../core/preferences/user_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/directional_icons.dart';
import '../../../core/widgets/guide_cards.dart';
import '../../../core/widgets/module_art.dart';
import '../../../core/widgets/status_badges.dart';
import '../../content/content_scope.dart';
import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../../content/domain/content_localizer.dart';
import '../application/guide_controllers.dart';
import '../domain/guide_module_content.dart';
import '../guide_module_scope.dart';
import 'guide_module_ui.dart';
import 'widgets/equipment_checklist.dart';
import 'widgets/guide_components.dart';
import 'widgets/guide_widgets.dart';

/// One module (washing, shrouding, prayer) for one gender, readable two ways
/// from the SAME content items:
/// * **Quick reference** — expandable sections: materials (checklist),
///   preparation, arrangement (prayer), every step, important precautions,
///   completion. Any step can be opened directly.
/// * **Step by step** — one step at a time with Previous / Next, progress,
///   jump-to-step and a way back to the list.
/// Switching modes keeps the current step (the [GuideController] index).
class GuideModuleScreen extends StatefulWidget {
  const GuideModuleScreen({super.key, required this.ui, required this.gender});

  final GuideModuleUi ui;
  final DeceasedGender gender;

  @override
  State<GuideModuleScreen> createState() => _GuideModuleScreenState();
}

class _GuideModuleScreenState extends State<GuideModuleScreen> {
  Future<_Loaded>? _loaded;

  /// Chosen inside the module (Rag | Dumar); starts on the route's gender.
  late DeceasedGender _gender = widget.gender;
  GuideMode _mode = GuideMode.quickReference;
  bool _showCompletion = false;
  final Set<String> _openSections = {'steps'};
  final Set<String> _openCards = {};
  final Map<String, GlobalKey> _cardKeys = {};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loaded ??= _load();
  }

  Future<_Loaded> _load() async {
    final scope = GuideModulesScope.of(context);
    final policy = ContentScope.of(context).policy;
    final prefs = UserPreferencesScope.of(context);
    // Remember the gender so supplications open on the right form later.
    WidgetsBinding.instance.addPostFrameCallback((_) => prefs.setLastGender(_gender));
    final kind = widget.ui.kind;
    final module = await scope.repository(kind).load();
    final availability = GuideAvailability.of(module, _gender, policy);
    final checklist = ChecklistController(
      module: kind,
      gender: _gender,
      equipment: module.equipmentFor(_gender),
      store: scope.store,
    );
    await checklist.restore();
    GuideController? guide;
    if (availability case GuideAvailable(:final steps)) {
      guide = GuideController(module: kind, gender: _gender, steps: steps, store: scope.store);
      await guide.restore();
    }
    return _Loaded(module, availability, checklist, guide);
  }

  @override
  void dispose() {
    _disposeLoaded(_loaded);
    super.dispose();
  }

  void _disposeLoaded(Future<_Loaded>? loaded) => loaded?.then((l) {
    l.checklist.dispose();
    l.guide?.dispose();
  });

  /// Switching gender reloads the guide for the other gender (instructions,
  /// Arabic pronouns, materials). Open sections stay open.
  void _switchGender(DeceasedGender g) {
    if (g == _gender) return;
    final old = _loaded;
    setState(() {
      _gender = g;
      _mode = GuideMode.quickReference;
      _showCompletion = false;
      _openCards.clear();
      _loaded = _load();
    });
    _disposeLoaded(old);
  }

  // ---- mode switching (keeps the current step) ----

  void _toSteps(GuideController guide, {int? at}) {
    if (at != null) guide.goTo(at);
    setState(() {
      _mode = GuideMode.stepByStep;
      _showCompletion = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => guide.begin());
  }

  void _toQuick(GuideController? guide) {
    setState(() {
      _mode = GuideMode.quickReference;
      _showCompletion = false;
      if (guide != null) {
        _openSections.add('steps');
        _openCards.add('step-card-${guide.current.id}');
      }
    });
    if (guide == null) return;
    // Bring the current step into view in the list.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _cardKeys['step-card-${guide.current.id}']?.currentContext;
      if (ctx != null) Scrollable.ensureVisible(ctx, duration: Duration.zero, alignment: 0.1);
    });
  }

  void _toggleSection(String key) => setState(
    () => _openSections.contains(key) ? _openSections.remove(key) : _openSections.add(key),
  );

  void _toggleCard(String key) =>
      setState(() => _openCards.contains(key) ? _openCards.remove(key) : _openCards.add(key));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = UserPreferencesScope.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(widget.ui.title(l10n, _gender), key: const ValueKey('module-title')),
        ),
        actions: [
          if (widget.ui.showTextSizeControls) ...[
            IconButton(
              key: const ValueKey('text-smaller'),
              tooltip: l10n.textSmaller,
              icon: const Icon(Icons.text_decrease),
              onPressed: prefs.canShrink ? prefs.shrink : null,
            ),
            IconButton(
              key: const ValueKey('text-larger'),
              tooltip: l10n.textLarger,
              icon: const Icon(Icons.text_increase),
              onPressed: prefs.canEnlarge ? prefs.enlarge : null,
            ),
          ],
        ],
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
            final loaded = snapshot.data!;
            final guide = loaded.guide;
            if (_mode == GuideMode.stepByStep && guide != null) {
              return ListenableBuilder(
                listenable: guide,
                builder: (context, _) => _showCompletion
                    ? _CompletionView(
                        ui: widget.ui,
                        controller: guide,
                        isDraft: loaded.isDraft,
                        onReview: () async {
                          await guide.restart();
                          _toSteps(guide);
                        },
                        onBackToList: () => _toQuick(guide),
                      )
                    : _StepByStepView(
                        ui: widget.ui,
                        controller: guide,
                        isDraft: loaded.isDraft,
                        header: _modeSwitcher(guide),
                        onBackToList: () => _toQuick(guide),
                        onFinished: () => setState(() => _showCompletion = true),
                      ),
              );
            }
            return _quickReference(context, loaded);
          },
        ),
      ),
    );
  }

  Widget _modeSwitcher(GuideController? guide) => GuideModeSwitcher(
    mode: _mode,
    onChanged: (m) {
      if (guide == null) return;
      m == GuideMode.stepByStep ? _toSteps(guide) : _toQuick(guide);
    },
  );

  // ---- Quick reference ----

  Widget _quickReference(BuildContext context, _Loaded loaded) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final language = LocaleScope.of(context).language;
    final policy = ContentScope.of(context).policy;
    final ui = widget.ui;
    final module = loaded.module;
    final guide = loaded.guide;
    final prep = module.preparationFor(_gender);
    final arrangement = module.arrangementFor(_gender);
    final shown = [...prep, ...arrangement, ...?guide?.steps].where(policy.canShow);
    final withPrecautions = shown.where((i) => i.precautions.has(language)).toList();

    Widget itemCards(List<ContentItem> items, String prefix) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          policy.canShow(item)
              ? GuideStepCard(
                  cardKey: '$prefix-${item.id}',
                  item: item,
                  language: language,
                  expanded: _openCards.contains('$prefix-${item.id}'),
                  onToggle: () => _toggleCard('$prefix-${item.id}'),
                )
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: ContentStateNotice(
                    key: ValueKey('$prefix-withheld-${item.id}'),
                    text: l10n.contentWithheld,
                  ),
                ),
      ],
    );

    return ListView(
      key: const ValueKey('quick-reference-list'),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        if (ui.banner != null) ...[
          Container(
            height: 140,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              borderRadius: BorderRadius.circular(20),
            ),
            clipBehavior: Clip.antiAlias,
            child: ModuleArtView(ui.banner!, height: 132),
          ),
          const SizedBox(height: 14),
        ],
        GenderSegmentedControl(gender: _gender, onChanged: _switchGender),
        const SizedBox(height: 14),
        Text(ui.intro(l10n), style: textTheme.bodyLarge?.copyWith(color: AppColors.muted)),
        const SizedBox(height: 12),
        if (loaded.isDraft)
          DraftNotice(key: const ValueKey('module-draft-banner'), text: l10n.draftGuideBanner),
        if (module.errors.isNotEmpty) ...[
          const SizedBox(height: 10),
          ContentStateNotice(
            key: const ValueKey('module-invalid-content'),
            text: l10n.contentPartiallyInvalid,
            icon: Icons.report_gmailerrorred_outlined,
          ),
        ],
        const SizedBox(height: 12),
        if (guide != null) ...[
          _modeSwitcher(guide),
          const SizedBox(height: 12),
          _ProgressCard(
            ui: ui,
            controller: guide,
            onOpen: () async {
              if (guide.completed) await guide.restart();
              _toSteps(guide);
            },
          ),
        ] else
          switch (loaded.availability) {
            GuideWithheld() => ContentStateNotice(
              key: const ValueKey('guide-withheld'),
              text: l10n.guideWithheld,
            ),
            _ => ContentStateNotice(key: const ValueKey('guide-empty'), text: l10n.guideEmpty),
          },
        if (loaded.checklist.total > 0) ...[
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: loaded.checklist,
            builder: (context, _) => ExpandableGuideSection(
              sectionKey: 'materials',
              title: ui.materialsTitle(l10n),
              subtitle: l10n.equipmentReady(loaded.checklist.checkedCount, loaded.checklist.total),
              icon: Icons.inventory_2_outlined,
              expanded: _openSections.contains('materials'),
              onToggle: () => _toggleSection('materials'),
              children: [
                EquipmentChecklist(
                  controller: loaded.checklist,
                  language: language,
                  note: ui.materialsNote(l10n),
                  policy: policy,
                  showClothSummary: ui.showClothSummary,
                ),
              ],
            ),
          ),
        ],
        if (prep.isNotEmpty) ...[
          const SizedBox(height: 12),
          ExpandableGuideSection(
            sectionKey: 'preparation',
            title: ui.preparationTitle(l10n),
            subtitle: l10n.preparationCount(prep.length),
            icon: Icons.checklist_rtl,
            expanded: _openSections.contains('preparation'),
            onToggle: () => _toggleSection('preparation'),
            children: [itemCards(prep, 'prep')],
          ),
        ],
        if (arrangement.isNotEmpty && ui.arrangementTitle != null) ...[
          const SizedBox(height: 12),
          ExpandableGuideSection(
            sectionKey: 'arrangement',
            title: ui.arrangementTitle!(l10n),
            subtitle: l10n.preparationCount(arrangement.length),
            icon: Icons.grid_view_rounded,
            expanded: _openSections.contains('arrangement'),
            onToggle: () => _toggleSection('arrangement'),
            children: [itemCards(arrangement, 'prep')],
          ),
        ],
        if (guide != null) ...[
          const SizedBox(height: 12),
          ListenableBuilder(
            listenable: guide,
            builder: (context, _) => ExpandableGuideSection(
              sectionKey: 'steps',
              title: ui.stepGuideTitle(l10n),
              subtitle: l10n.stepCount(guide.total),
              icon: ui.stepIcon,
              expanded: _openSections.contains('steps'),
              onToggle: () => _toggleSection('steps'),
              children: [
                Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    TextButton(
                      key: const ValueKey('expand-all'),
                      onPressed: () => setState(
                        () => _openCards.addAll(guide.steps.map((s) => 'step-card-${s.id}')),
                      ),
                      child: Text(l10n.expandAll),
                    ),
                    TextButton(
                      key: const ValueKey('collapse-all'),
                      onPressed: () =>
                          setState(() => _openCards.removeWhere((k) => k.startsWith('step-card-'))),
                      child: Text(l10n.collapseAll),
                    ),
                  ],
                ),
                for (var i = 0; i < guide.steps.length; i++)
                  KeyedSubtree(
                    key: _cardKeys.putIfAbsent('step-card-${guide.steps[i].id}', GlobalKey.new),
                    child: GuideStepCard(
                      cardKey: 'step-card-${guide.steps[i].id}',
                      item: guide.steps[i],
                      language: language,
                      number: i + 1,
                      isCurrent: guide.canResume && guide.index == i,
                      expanded: _openCards.contains('step-card-${guide.steps[i].id}'),
                      onToggle: () => _toggleCard('step-card-${guide.steps[i].id}'),
                      onOpenStepByStep: () => _toSteps(guide, at: i),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (withPrecautions.isNotEmpty) ...[
          const SizedBox(height: 12),
          ExpandableGuideSection(
            sectionKey: 'precautions',
            title: l10n.precautionsLabel,
            subtitle: l10n.preparationCount(withPrecautions.length),
            icon: Icons.warning_amber_rounded,
            expanded: _openSections.contains('precautions'),
            onToggle: () => _toggleSection('precautions'),
            children: [
              for (final item in withPrecautions)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: PrecautionNotice(
                    key: ValueKey('precaution-${item.id}'),
                    title: item.title.of(language) ?? l10n.precautionsLabel,
                    text: item.precautions.of(language)!,
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        ExpandableGuideSection(
          sectionKey: 'completion',
          title: l10n.completionSection,
          icon: Icons.flag_outlined,
          expanded: _openSections.contains('completion'),
          onToggle: () => _toggleSection('completion'),
          children: [
            const SizedBox(height: 4),
            Text(ui.completionBody(l10n), style: textTheme.bodyMedium),
            const SizedBox(height: 12),
            _NextModuleButton(
              ui: ui,
              gender: _gender,
              buttonKey: 'quick-next-module',
              noticeKey: 'quick-next-module-coming-soon',
            ),
          ],
        ),
      ],
    );
  }
}

class _Loaded {
  _Loaded(this.module, this.availability, this.checklist, this.guide);
  final GuideModuleContent module;
  final GuideAvailability availability;
  final ChecklistController checklist;
  final GuideController? guide;

  bool get isDraft => switch (availability) {
    GuideAvailable(:final isDraft) => isDraft,
    _ => !module.productionReady,
  };
}

/// Start / Resume at step N / Review again, plus Restart.
class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.ui, required this.controller, required this.onOpen});

  final GuideModuleUi ui;
  final GuideController controller;
  final VoidCallback onOpen;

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
    if (ok != true) return;
    await controller.restart();
    // The card gets shorter; keep it (and the Start button) in view.
    if (context.mounted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          Scrollable.ensureVisible(context, duration: Duration.zero);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final label = c.completed
            ? l10n.reviewAgain
            : c.canResume
            ? l10n.resumeGuide(c.stepNumber)
            : l10n.startGuide;
        return Container(
          key: const ValueKey('guide-card'),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFDCE7E2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (c.completed || c.canResume)
                Row(
                  children: [
                    Expanded(
                      child: c.canResume
                          ? Text(
                              l10n.stepProgress(c.stepNumber, c.total),
                              key: const ValueKey('guide-progress-text'),
                              style: textTheme.bodySmall,
                            )
                          : const SizedBox.shrink(),
                    ),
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
              if (c.canResume) ...[
                const SizedBox(height: 8),
                GuideProgressIndicator(current: c.index, total: c.total, label: l10n.progress),
              ],
              if (c.completed || c.canResume) const SizedBox(height: 10),
              FilledButton(
                key: const ValueKey('guide-primary'),
                onPressed: onOpen,
                child: Text(label),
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

/// One step at a time.
class _StepByStepView extends StatelessWidget {
  const _StepByStepView({
    required this.ui,
    required this.controller,
    required this.isDraft,
    required this.header,
    required this.onBackToList,
    required this.onFinished,
  });

  final GuideModuleUi ui;
  final GuideController controller;
  final bool isDraft;
  final Widget header;
  final VoidCallback onBackToList;
  final VoidCallback onFinished;

  Future<void> _jump(BuildContext context, AppLanguage language) async {
    final l10n = context.l10n;
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(l10n.jumpToStep, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (var i = 0; i < controller.total; i++)
              ListTile(
                key: ValueKey('jump-$i'),
                minVerticalPadding: 12,
                selected: i == controller.index,
                leading: CircleAvatar(radius: 16, child: Text('${i + 1}')),
                title: Text(
                  controller.steps[i].title.of(language) ??
                      l10n.stepProgress(i + 1, controller.total),
                ),
                onTap: () => Navigator.pop(context, i),
              ),
          ],
        ),
      ),
    );
    if (picked != null) await controller.goTo(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final language = LocaleScope.of(context).language;
    final c = controller;
    final step = c.current;
    final title = switch (ContentLocalizer(language).title(step)) {
      AvailableText(:final text) => text,
      _ => l10n.stepProgress(c.stepNumber, c.total),
    };
    final notice = ui.stepNotice;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            // New key per step: each step opens scrolled to the top.
            key: ValueKey('step-scroll-${step.id}'),
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(padding: const EdgeInsets.only(bottom: 4), child: header),
                Padding(
                  padding: EdgeInsets.zero,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        key: const ValueKey('step-list'),
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                        onPressed: onBackToList,
                        icon: const Icon(Icons.view_agenda_outlined, size: 18),
                        label: Text(l10n.backToList),
                      ),
                      Text(
                        c.gender == DeceasedGender.male ? l10n.genderMale : l10n.genderFemale,
                        key: const ValueKey('step-gender'),
                        style: textTheme.bodySmall,
                      ),
                      TextButton(
                        key: const ValueKey('step-jump'),
                        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                        onPressed: () => _jump(context, language),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                l10n.stepProgress(c.stepNumber, c.total),
                                key: const ValueKey('step-counter'),
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GuideProgressIndicator(
                    current: c.index,
                    total: c.total,
                    label: l10n.progress,
                  ),
                ),
                if (notice != null) ...[
                  ContentStateNotice(
                    key: const ValueKey('step-notice'),
                    text: notice(l10n),
                    icon: Icons.school_outlined,
                  ),
                  const SizedBox(height: 14),
                ],
                EducationalIllustration(
                  asset: step.illustrationAsset,
                  isDraft: !step.verification.isApproved,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${c.stepNumber}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        key: const ValueKey('step-title'),
                        style: textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                GuideItemBody(item: step, language: language),
                if (isDraft) ...[
                  const SizedBox(height: 16),
                  DraftNotice(text: l10n.draftGuideBanner),
                ],
              ],
            ),
          ),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: StepNavigation(
            isFirst: c.isFirst,
            isLast: c.isLast,
            onPrevious: c.previous,
            onNext: () async {
              final wasLast = c.isLast;
              await c.next();
              if (wasLast) onFinished();
            },
          ),
        ),
      ],
    );
  }
}

/// Shown after the last step in step-by-step mode.
class _CompletionView extends StatelessWidget {
  const _CompletionView({
    required this.ui,
    required this.controller,
    required this.isDraft,
    required this.onReview,
    required this.onBackToList,
  });

  final GuideModuleUi ui;
  final GuideController controller;
  final bool isDraft;
  final VoidCallback onReview;
  final VoidCallback onBackToList;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      children: [
        const Center(
          child: CircleAvatar(
            radius: 40,
            backgroundColor: AppColors.primaryTint,
            child: Icon(Icons.check_rounded, size: 44, color: AppColors.primary),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          ui.completionTitle(l10n),
          key: const ValueKey('completion-title'),
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 10),
        Text(
          ui.completionBody(l10n),
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
        ),
        if (isDraft) ...[const SizedBox(height: 20), DraftNotice(text: l10n.draftGuideBanner)],
        const SizedBox(height: 28),
        _NextModuleButton(
          ui: ui,
          gender: controller.gender,
          buttonKey: 'continue-next-module',
          noticeKey: 'next-module-coming-soon',
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          key: const ValueKey('completion-review'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: onReview,
          child: Text(l10n.reviewAgain),
        ),
        TextButton(
          key: const ValueKey('completion-overview'),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(52)),
          onPressed: onBackToList,
          child: Text(l10n.backToOverview),
        ),
      ],
    );
  }
}

/// Next module for the same gender, Return to Home (last module), or a
/// disabled button with a notice when the next module does not exist yet.
class _NextModuleButton extends StatelessWidget {
  const _NextModuleButton({
    required this.ui,
    required this.gender,
    required this.buttonKey,
    required this.noticeKey,
  });

  final GuideModuleUi ui;
  final DeceasedGender gender;
  final String buttonKey;
  final String noticeKey;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final next = ui.nextModule;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton(
          key: ValueKey(buttonKey),
          onPressed: ui.returnHomeOnComplete
              ? () => Navigator.of(context).popUntil((route) => route.isFirst)
              : next == null
              ? null
              : () =>
                    Navigator.of(context)
                        .pushReplacement(MaterialPageRoute<void>(builder: (_) => next(gender))),
          child: Text(ui.nextModuleLabel(l10n)),
        ),
        if (next == null && !ui.returnHomeOnComplete)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              ui.nextModuleComingSoon(l10n),
              key: ValueKey(noticeKey),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }
}
