import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/content/domain/content_enums.dart';

/// Small device-local preferences shared across modules:
/// * the reading size for Arabic sacred text and translations,
/// * the gender the user last chose (so supplications open on the right
///   masculine/feminine form).
abstract interface class UserPreferencesStore {
  Future<int?> readScaleIndex();
  Future<void> writeScaleIndex(int index);
  Future<DeceasedGender?> readLastGender();
  Future<void> writeLastGender(DeceasedGender gender);
}

class SharedPreferencesUserStore implements UserPreferencesStore {
  SharedPreferencesUserStore({Future<SharedPreferences>? preferences})
    : _prefs = preferences ?? SharedPreferences.getInstance();

  static const scaleKey = 'reading.scale.v1';
  static const genderKey = 'guide.lastGender.v1';

  final Future<SharedPreferences> _prefs;

  @override
  Future<int?> readScaleIndex() async => (await _prefs).getInt(scaleKey);

  @override
  Future<void> writeScaleIndex(int index) async => (await _prefs).setInt(scaleKey, index);

  @override
  Future<DeceasedGender?> readLastGender() async {
    final key = (await _prefs).getString(genderKey);
    return DeceasedGender.values.where((g) => g.key == key).firstOrNull;
  }

  @override
  Future<void> writeLastGender(DeceasedGender gender) async =>
      (await _prefs).setString(genderKey, gender.key);
}

class InMemoryUserStore implements UserPreferencesStore {
  InMemoryUserStore({this.scaleIndex, this.lastGender});

  int? scaleIndex;
  DeceasedGender? lastGender;

  @override
  Future<int?> readScaleIndex() async => scaleIndex;

  @override
  Future<void> writeScaleIndex(int index) async => scaleIndex = index;

  @override
  Future<DeceasedGender?> readLastGender() async => lastGender;

  @override
  Future<void> writeLastGender(DeceasedGender gender) async => lastGender = gender;
}

class UserPreferencesController extends ChangeNotifier {
  UserPreferencesController._(this._store, this._scaleIndex, this._lastGender);

  /// Reading sizes for sacred text, smallest to largest.
  static const List<double> scales = [0.9, 1.0, 1.15, 1.3, 1.5];
  static const int defaultScaleIndex = 1;

  static Future<UserPreferencesController> load(UserPreferencesStore store) async {
    int? scale;
    DeceasedGender? gender;
    try {
      scale = await store.readScaleIndex();
      gender = await store.readLastGender();
    } catch (error) {
      debugPrint('UserPreferences: could not read: $error');
    }
    final valid = scale != null && scale >= 0 && scale < scales.length;
    return UserPreferencesController._(store, valid ? scale : defaultScaleIndex, gender);
  }

  final UserPreferencesStore _store;
  int _scaleIndex;
  DeceasedGender? _lastGender;

  int get scaleIndex => _scaleIndex;
  double get scale => scales[_scaleIndex];
  bool get canEnlarge => _scaleIndex < scales.length - 1;
  bool get canShrink => _scaleIndex > 0;

  /// The gender chosen most recently on Home, or `null` if never chosen.
  DeceasedGender? get lastGender => _lastGender;

  Future<void> enlarge() => _setScale(_scaleIndex + 1);
  Future<void> shrink() => _setScale(_scaleIndex - 1);

  Future<void> _setScale(int index) async {
    if (index < 0 || index >= scales.length || index == _scaleIndex) return;
    _scaleIndex = index;
    notifyListeners();
    await _guard(() => _store.writeScaleIndex(index));
  }

  Future<void> setLastGender(DeceasedGender gender) async {
    if (_lastGender == gender) return;
    _lastGender = gender;
    notifyListeners();
    await _guard(() => _store.writeLastGender(gender));
  }

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } catch (error) {
      debugPrint('UserPreferences: could not save: $error');
    }
  }
}

class UserPreferencesScope extends InheritedNotifier<UserPreferencesController> {
  const UserPreferencesScope({
    super.key,
    required UserPreferencesController controller,
    required super.child,
  }) : super(notifier: controller);

  static UserPreferencesController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<UserPreferencesScope>();
    assert(scope != null, 'No UserPreferencesScope above this widget.');
    return scope!.notifier!;
  }
}
