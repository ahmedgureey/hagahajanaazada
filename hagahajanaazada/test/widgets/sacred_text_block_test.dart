import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hagahajanaazada/core/localization/app_language.dart';
import 'package:hagahajanaazada/core/widgets/directional_icons.dart';
import 'package:hagahajanaazada/core/widgets/sacred_text_block.dart';

import '../helpers/test_app.dart';

const _dua =
    'اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ، وَعَافِهِ وَاعْفُ عَنْهُ، وَأَكْرِمْ نُزُلَهُ، وَوَسِّعْ مُدْخَلَهُ';
const _somali = 'Allow u dambi dhaaf oo u naxariiso, caafimaad sii oo cafis u fal.';
const _english = 'O Allah, forgive him and have mercy on him, keep him safe and pardon him.';

final _arabic = find.byKey(const ValueKey('sacred-arabic-text'));
final _translation = find.byKey(const ValueKey('sacred-translation-text'));

void main() {
  for (final (language, translation) in [
    (AppLanguage.somali, _somali),
    (AppLanguage.english, _english),
  ]) {
    testWidgets('mixed Arabic + ${language.name}: Arabic stays RTL, translation follows the app', (
      tester,
    ) async {
      await tester.pumpWidget(
        localizedHost(
          const SacredTextBlock(arabic: _dua, translation: _somali),
          language: language,
        ),
      );
      await tester.pumpWidget(
        localizedHost(
          SacredTextBlock(arabic: _dua, translation: translation),
          language: language,
        ),
      );

      expect(directionAt(tester, _arabic), TextDirection.rtl);
      expect(tester.widget<Text>(_arabic).textDirection, TextDirection.rtl);
      expect(directionAt(tester, _translation), TextDirection.ltr);
      // Translation is shown below the original.
      expect(tester.getTopLeft(_translation).dy, greaterThan(tester.getBottomLeft(_arabic).dy));
    });
  }

  testWidgets('Arabic text is rendered exactly, with all diacritics', (tester) async {
    await tester.pumpWidget(localizedHost(const SacredTextBlock(arabic: _dua)));
    final text = tester.widget<Text>(_arabic);
    expect(text.data, _dua);
    expect(text.data!.runes.length, _dua.runes.length);
    expect(text.maxLines, isNull, reason: 'sacred text must never be truncated');
    expect(text.overflow, isNot(TextOverflow.ellipsis));
    expect(text.style!.height, greaterThanOrEqualTo(2.0), reason: 'room for stacked tashkīl');
  });

  testWidgets('font size follows the scale setting', (tester) async {
    await tester.pumpWidget(localizedHost(const SacredTextBlock(arabic: _dua, scale: 1.5)));
    expect(tester.widget<Text>(_arabic).style!.fontSize, SacredTextBlock.baseArabicSize * 1.5);
  });

  testWidgets('long texts wrap without overflow on a small phone at 200% text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      localizedHost(
        SacredTextBlock(
          arabic: List.filled(6, _dua).join('، '),
          translation: List.filled(8, _somali).join(' '),
          translationLabel: 'Macnaha',
          scale: 1.5,
        ),
        language: AppLanguage.somali,
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('missing translation shows the notice instead of any text', (tester) async {
    await tester.pumpWidget(
      localizedHost(
        const SacredTextBlock(arabic: _dua, missingTranslationNotice: 'Not available yet'),
      ),
    );
    expect(find.byKey(const ValueKey('sacred-translation-missing')), findsOneWidget);
    expect(_translation, findsNothing);
  });

  test('directional icons mirror automatically in RTL', () {
    for (final icon in DirectionalIcons.all) {
      expect(icon.matchTextDirection, isTrue);
    }
  });
}
