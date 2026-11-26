import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../content/domain/content_enums.dart';

/// Where the user is in a washing guide. Stored per gender, on the device.
@immutable
class WashingProgress {
  const WashingProgress({required this.stepIndex, this.completed = false, this.stepId});

  static const WashingProgress start = WashingProgress(stepIndex: 0);

  /// Zero-based position in the guide.
  final int stepIndex;
  final bool completed;

  /// ID of the step at [stepIndex] when saved — lets the app resume on the
  /// same step even if content is later reordered or extended.
  final String? stepId;

  Map<String, Object?> toJson() => {'step': stepIndex, 'completed': completed, 'stepId': stepId};

  static WashingProgress? fromJson(Object? json) {
    if (json is! Map) return null;
    final step = json['step'];
    if (step is! int || step < 0) return null;
    return WashingProgress(
      stepIndex: step,
      completed: json['completed'] == true,
      stepId: json['stepId'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is WashingProgress &&
      other.stepIndex == stepIndex &&
      other.completed == completed &&
      other.stepId == stepId;

  @override
  int get hashCode => Object.hash(stepIndex, completed, stepId);
}

/// Local storage for guide progress and the equipment checklist.
/// No account, no network.
abstract interface class WashingProgressStore {
  Future<WashingProgress?> readProgress(DeceasedGender gender);
  Future<void> writeProgress(DeceasedGender gender, WashingProgress progress);
  Future<void> clearProgress(DeceasedGender gender);

  Future<Set<String>> readChecklist(DeceasedGender gender);
  Future<void> writeChecklist(DeceasedGender gender, Set<String> checkedIds);
}

class SharedPreferencesWashingStore implements WashingProgressStore {
  SharedPreferencesWashingStore({Future<SharedPreferences>? preferences})
    : _prefs = preferences ?? SharedPreferences.getInstance();

  final Future<SharedPreferences> _prefs;

  static String progressKey(DeceasedGender g) => 'washing.progress.v1.${g.key}';
  static String checklistKey(DeceasedGender g) => 'washing.checklist.v1.${g.key}';

  @override
  Future<WashingProgress?> readProgress(DeceasedGender gender) async {
    final raw = (await _prefs).getString(progressKey(gender));
    if (raw == null) return null;
    try {
      return WashingProgress.fromJson(jsonDecode(raw));
    } on FormatException {
      return null; // Corrupted value: start over rather than crash.
    }
  }

  @override
  Future<void> writeProgress(DeceasedGender gender, WashingProgress progress) async =>
      (await _prefs).setString(progressKey(gender), jsonEncode(progress.toJson()));

  @override
  Future<void> clearProgress(DeceasedGender gender) async =>
      (await _prefs).remove(progressKey(gender));

  @override
  Future<Set<String>> readChecklist(DeceasedGender gender) async =>
      ((await _prefs).getStringList(checklistKey(gender)) ?? const []).toSet();

  @override
  Future<void> writeChecklist(DeceasedGender gender, Set<String> checkedIds) async =>
      (await _prefs).setStringList(checklistKey(gender), checkedIds.toList()..sort());
}

class InMemoryWashingStore implements WashingProgressStore {
  final Map<DeceasedGender, WashingProgress> progress = {};
  final Map<DeceasedGender, Set<String>> checklists = {};

  @override
  Future<WashingProgress?> readProgress(DeceasedGender gender) async => progress[gender];

  @override
  Future<void> writeProgress(DeceasedGender gender, WashingProgress value) async =>
      progress[gender] = value;

  @override
  Future<void> clearProgress(DeceasedGender gender) async => progress.remove(gender);

  @override
  Future<Set<String>> readChecklist(DeceasedGender gender) async => {...?checklists[gender]};

  @override
  Future<void> writeChecklist(DeceasedGender gender, Set<String> ids) async =>
      checklists[gender] = {...ids};
}
