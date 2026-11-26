import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../content/domain/content_enums.dart';
import '../domain/guide_module_content.dart';

/// Where the user is in a guide. Stored per module and per gender.
@immutable
class GuideProgress {
  const GuideProgress({required this.stepIndex, this.completed = false, this.stepId});

  /// Zero-based position in the guide.
  final int stepIndex;
  final bool completed;

  /// ID of the step at [stepIndex] when saved — lets the app resume on the
  /// same step even if content is later reordered or extended.
  final String? stepId;

  Map<String, Object?> toJson() => {'step': stepIndex, 'completed': completed, 'stepId': stepId};

  static GuideProgress? fromJson(Object? json) {
    if (json is! Map) return null;
    final step = json['step'];
    if (step is! int || step < 0) return null;
    return GuideProgress(
      stepIndex: step,
      completed: json['completed'] == true,
      stepId: json['stepId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GuideProgress &&
      other.stepIndex == stepIndex &&
      other.completed == completed &&
      other.stepId == stepId;

  @override
  int get hashCode => Object.hash(stepIndex, completed, stepId);
}

/// Local storage for guide progress and material checklists, separate per
/// module and per gender. No account, no network.
abstract interface class GuideProgressStore {
  Future<GuideProgress?> readProgress(GuideModuleKind module, DeceasedGender gender);
  Future<void> writeProgress(GuideModuleKind module, DeceasedGender gender, GuideProgress progress);
  Future<void> clearProgress(GuideModuleKind module, DeceasedGender gender);

  Future<Set<String>> readChecklist(GuideModuleKind module, DeceasedGender gender);
  Future<void> writeChecklist(GuideModuleKind module, DeceasedGender gender, Set<String> ids);
}

class SharedPreferencesGuideStore implements GuideProgressStore {
  SharedPreferencesGuideStore({Future<SharedPreferences>? preferences})
    : _prefs = preferences ?? SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefs;

  /// e.g. `washing.progress.v1.male` (unchanged from the washing phase, so
  /// existing users keep their progress).
  static String progressKey(GuideModuleKind m, DeceasedGender g) => '${m.key}.progress.v1.${g.key}';
  static String checklistKey(GuideModuleKind m, DeceasedGender g) =>
      '${m.key}.checklist.v1.${g.key}';

  @override
  Future<GuideProgress?> readProgress(GuideModuleKind m, DeceasedGender g) async {
    final raw = (await _prefs).getString(progressKey(m, g));
    if (raw == null) return null;
    try {
      return GuideProgress.fromJson(jsonDecode(raw));
    } on FormatException {
      return null; // Corrupted value: start over rather than crash.
    }
  }

  @override
  Future<void> writeProgress(GuideModuleKind m, DeceasedGender g, GuideProgress p) async =>
      (await _prefs).setString(progressKey(m, g), jsonEncode(p.toJson()));

  @override
  Future<void> clearProgress(GuideModuleKind m, DeceasedGender g) async =>
      (await _prefs).remove(progressKey(m, g));

  @override
  Future<Set<String>> readChecklist(GuideModuleKind m, DeceasedGender g) async =>
      ((await _prefs).getStringList(checklistKey(m, g)) ?? const []).toSet();

  @override
  Future<void> writeChecklist(GuideModuleKind m, DeceasedGender g, Set<String> ids) async =>
      (await _prefs).setStringList(checklistKey(m, g), ids.toList()..sort());
}

class InMemoryGuideStore implements GuideProgressStore {
  final Map<(GuideModuleKind, DeceasedGender), GuideProgress> progress = {};
  final Map<(GuideModuleKind, DeceasedGender), Set<String>> checklists = {};

  @override
  Future<GuideProgress?> readProgress(GuideModuleKind m, DeceasedGender g) async =>
      progress[(m, g)];

  @override
  Future<void> writeProgress(GuideModuleKind m, DeceasedGender g, GuideProgress p) async =>
      progress[(m, g)] = p;

  @override
  Future<void> clearProgress(GuideModuleKind m, DeceasedGender g) async => progress.remove((m, g));

  @override
  Future<Set<String>> readChecklist(GuideModuleKind m, DeceasedGender g) async => {
    ...?checklists[(m, g)],
  };

  @override
  Future<void> writeChecklist(GuideModuleKind m, DeceasedGender g, Set<String> ids) async =>
      checklists[(m, g)] = {...ids};
}
