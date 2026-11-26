import 'package:flutter/material.dart';

import '../../core/localization/locale_controller.dart';
import '../../core/localization/localization_config.dart';
import '../../core/preferences/user_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/directional_icons.dart';
import '../../core/widgets/status_badges.dart';
import '../content/content_scope.dart';
import '../content/data/content_repository.dart';
import '../content/domain/content_enums.dart';
import '../guide_module/presentation/widgets/guide_widgets.dart';
import 'arabic_supplication_card.dart';

/// Supplication library: verified funeral supplications from
/// `assets/content/content.json`, shown in the masculine or feminine form for
/// the selected deceased. Opens on the gender chosen last (Home) unless a
/// gender is passed in. Reachable from Home and from the guide.
class SupplicationsScreen extends StatefulWidget {
  const SupplicationsScreen({super.key, this.gender});

  /// Start with this gender; `null` = the gender chosen last (default male).
  final DeceasedGender? gender;

  @override
  State<SupplicationsScreen> createState() => _SupplicationsScreenState();
}

class _SupplicationsScreenState extends State<SupplicationsScreen> {
  Future<ContentLibrary>? _library;
  DeceasedGender? _gender;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _library ??= ContentScope.of(context).repository.load();
    _gender ??= widget.gender ?? UserPreferencesScope.of(context).lastGender ?? DeceasedGender.male;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final policy = ContentScope.of(context).policy;
    final language = LocaleScope.of(context).language;
    final prefs = UserPreferencesScope.of(context);
    final gender = _gender!;

    return Scaffold(
      appBar: AppBar(
        leading: const DirectionalBackButton(),
        title: Text(l10n.supplicationsPreviewTitle),
        actions: [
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
      ),
      body: SafeArea(
        child: FutureBuilder<ContentLibrary>(
          future: _library,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.all(24),
                child: ContentStateNotice(text: l10n.contentLoadError, icon: Icons.error_outline),
              );
            }
            if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
            final items = snapshot.data!.where(
              category: ContentCategory.supplication,
              gender: gender,
            );
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              itemCount: items.length + 2,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _GenderToggle(
                    gender: gender,
                    onChanged: (g) => setState(() => _gender = g),
                  );
                }
                if (index == items.length + 1) {
                  return items.any((i) => !i.verification.isApproved)
                      ? const DraftNotice()
                      : const SizedBox.shrink();
                }
                final item = items[index - 1];
                if (!policy.canShow(item)) {
                  return ContentStateNotice(
                    key: ValueKey('withheld-${item.id}'),
                    text: l10n.contentWithheld,
                  );
                }
                return Container(
                  key: ValueKey('dua-${item.id}'),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ArabicSupplicationCard(item: item, language: language, collapsible: true),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

/// Rag / Dumar switch for the library (changes masculine/feminine forms).
class _GenderToggle extends StatelessWidget {
  const _GenderToggle({required this.gender, required this.onChanged});

  final DeceasedGender gender;
  final ValueChanged<DeceasedGender> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedButton<DeceasedGender>(
      key: const ValueKey('library-gender'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: DeceasedGender.male,
          label: Text(l10n.genderMale, key: const ValueKey('library-gender-male')),
        ),
        ButtonSegment(
          value: DeceasedGender.female,
          label: Text(l10n.genderFemale, key: const ValueKey('library-gender-female')),
        ),
      ],
      selected: {gender},
      onSelectionChanged: (s) => onChanged(s.single),
    );
  }
}
