import 'package:flutter/foundation.dart';

import '../../content/domain/content_enums.dart';
import '../../content/domain/content_item.dart';
import '../data/guide_progress_store.dart';
import '../domain/guide_module_content.dart';

/// State of one guide (one module, one gender): current step, completion,
/// and local persistence so the user can resume later.
class GuideController extends ChangeNotifier {
  GuideController({
    required this.module,
    required this.gender,
    required List<ContentItem> steps,
    required GuideProgressStore store,
  }) : assert(steps.isNotEmpty, 'A guide needs at least one step'),
       steps = List.unmodifiable(steps),
       _store = store; // ignore: prefer_initializing_formals

  final GuideModuleKind module;
  final DeceasedGender gender;
  final List<ContentItem> steps;
  final GuideProgressStore _store;

  int _index = 0;
  bool _completed = false;
  bool _started = false;

  int get index => _index;
  int get total => steps.length;
  ContentItem get current => steps[_index];
  bool get isFirst => _index == 0;
  bool get isLast => _index == steps.length - 1;
  bool get completed => _completed;

  /// The user has opened the guide before and not finished it.
  bool get canResume => _started && !_completed;

  /// Number shown to users (1-based position in this guide).
  int get stepNumber => _index + 1;

  /// Loads saved progress. Prefers the saved step ID, so a reordered or
  /// extended guide still resumes on the same instruction; otherwise clamps
  /// the saved index into range.
  Future<void> restore() async {
    final saved = await _store.readProgress(module, gender);
    if (saved == null) return;
    final byId = saved.stepId == null ? -1 : steps.indexWhere((s) => s.id == saved.stepId);
    _index = byId >= 0 ? byId : saved.stepIndex.clamp(0, steps.length - 1);
    _completed = saved.completed;
    _started = true;
    notifyListeners();
  }

  /// Called when the step screen opens: records that the guide is underway.
  Future<void> begin() async {
    if (_completed) return;
    _started = true;
    notifyListeners();
    await _save();
  }

  Future<void> goTo(int index) async {
    _index = index.clamp(0, steps.length - 1);
    _started = true;
    notifyListeners();
    await _save();
  }

  Future<void> next() => isLast ? complete() : goTo(_index + 1);

  Future<void> previous() => goTo(_index - 1);

  Future<void> complete() async {
    _completed = true;
    _started = true;
    notifyListeners();
    await _save();
  }

  /// Forget all progress for this guide and go back to step 1.
  Future<void> restart() async {
    _index = 0;
    _completed = false;
    _started = false;
    notifyListeners();
    await _store.clearProgress(module, gender);
  }

  Future<void> _save() => _store.writeProgress(
    module,
    gender,
    GuideProgress(stepIndex: _index, completed: _completed, stepId: current.id),
  );
}

/// Interactive materials checklist, saved per module and gender.
class ChecklistController extends ChangeNotifier {
  ChecklistController({
    required this.module,
    required this.gender,
    required List<EquipmentItem> equipment,
    required GuideProgressStore store,
  }) : equipment = List.unmodifiable(equipment),
       _store = store; // ignore: prefer_initializing_formals

  final GuideModuleKind module;
  final DeceasedGender gender;

  /// Only the materials that apply to [gender].
  final List<EquipmentItem> equipment;
  final GuideProgressStore _store;
  Set<String> _checked = {};

  Future<void> restore() async {
    final known = equipment.map((e) => e.id).toSet();
    // Ignore IDs of materials that no longer exist in the content.
    _checked = (await _store.readChecklist(module, gender)).intersection(known);
    notifyListeners();
  }

  bool isChecked(String id) => _checked.contains(id);

  int get checkedCount => _checked.length;
  int get total => equipment.length;

  /// Every required material is ready.
  bool get requiredReady => equipment
      .where((e) => e.classification == EquipmentClass.required)
      .every((e) => _checked.contains(e.id));

  List<EquipmentItem> byClass(EquipmentClass c) =>
      equipment.where((e) => e.classification == c).toList();

  List<EquipmentItem> get clothPieces =>
      equipment.where((e) => e.kind == MaterialKind.cloth).toList();

  Future<void> toggle(String id) async {
    _checked.contains(id) ? _checked.remove(id) : _checked.add(id);
    notifyListeners();
    await _store.writeChecklist(module, gender, _checked);
  }

  Future<void> reset() async {
    _checked = {};
    notifyListeners();
    await _store.writeChecklist(module, gender, _checked);
  }
}
