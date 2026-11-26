import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Original vector art for the brand mark and the module cards / banners
/// (design v2). Inline strings, so they render offline with no asset I/O.
/// Decorative only: callers give the surrounding widget its semantics.
abstract final class ModuleArt {
  static const brandMark =
      '<svg viewBox="0 0 132 132" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M36 92 h60 v8 h-60 Z M42 92 V76 h48 V92 Z M40 77 C40 58 56 50 66 40 C76 50 92 58 92 77 Z" fill="#F7F1E6"/>'
      '<path d="M61 100 V90 a5 5 0 0 1 10 0 V100 Z M65.3 30 h1.4 v10 h-1.4 Z M70 22 a6 6 0 1 1 -6 -6 a4.6 4.6 0 1 0 6 6 Z" fill="#C4A46B"/>'
      '</svg>';

  static const washing =
      '<svg viewBox="0 0 70 56" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M10 34 h40 l-4 14 a6 6 0 0 1 -6 4 H20 a6 6 0 0 1 -6 -4 Z" fill="#9FB8B0"/>'
      '<ellipse cx="30" cy="34" rx="20" ry="4" fill="#C9DAD4"/>'
      '<path d="M50 14 v10 M50 14 q0 -6 -6 -6 h-4" fill="none" stroke="#23866D" stroke-width="4" stroke-linecap="round"/>'
      '<rect x="52" y="34" width="14" height="5" rx="2" fill="#E3CC9C"/><rect x="52" y="40" width="14" height="5" rx="2" fill="#C4A46B"/><rect x="52" y="46" width="14" height="5" rx="2" fill="#E3CC9C"/>'
      '</svg>';

  static const shrouding =
      '<svg viewBox="0 0 70 56" xmlns="http://www.w3.org/2000/svg">'
      '<rect x="12" y="38" width="46" height="10" rx="3" fill="#FFFFFF" stroke="#C9D3CE"/>'
      '<rect x="15" y="27" width="40" height="10" rx="3" fill="#FFFFFF" stroke="#C9D3CE"/>'
      '<rect x="18" y="16" width="34" height="10" rx="3" fill="#FFFFFF" stroke="#C9D3CE"/>'
      '<path d="M26 14 v36 M44 14 v36" stroke="#C4A46B" stroke-width="1.5" stroke-dasharray="2 2"/>'
      '</svg>';

  static const prayer =
      '<svg viewBox="0 0 70 56" xmlns="http://www.w3.org/2000/svg">'
      '<g fill="#23866D"><circle cx="20" cy="16" r="5"/><path d="M13 50 V30 a7 7 0 0 1 14 0 V50 Z"/></g>'
      '<g fill="#145C48"><circle cx="35" cy="14" r="5.5"/><path d="M27 50 V28 a8 8 0 0 1 16 0 V50 Z"/></g>'
      '<g fill="#23866D"><circle cx="50" cy="16" r="5"/><path d="M43 50 V30 a7 7 0 0 1 14 0 V50 Z"/></g>'
      '<rect x="8" y="50" width="54" height="3" rx="1.5" fill="#C4A46B"/>'
      '</svg>';

  static const duas =
      '<svg viewBox="0 0 70 56" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M33 50 C24 48 18 40 16 30 L14 18 a3 3 0 0 1 6 -1 l3 11 V12 a3 3 0 0 1 6 0 V30 Z" fill="#E3CC9C" stroke="#C4A46B"/>'
      '<path d="M37 50 C46 48 52 40 54 30 L56 18 a3 3 0 0 0 -6 -1 l-3 11 V12 a3 3 0 0 0 -6 0 V30 Z" fill="#E3CC9C" stroke="#C4A46B"/>'
      '</svg>';

  /// Wide banner art at the top of each module (arch + module items).
  static const washingBanner =
      '<svg viewBox="0 0 330 140" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M85 140 V70 Q85 18 165 6 Q245 18 245 70 V140" fill="#E3EEE9" stroke="#C4A46B" stroke-opacity=".5"/>'
      '<rect x="20" y="96" width="70" height="12" rx="4" fill="#E3CC9C"/><rect x="16" y="108" width="78" height="12" rx="4" fill="#C4A46B"/><rect x="20" y="120" width="70" height="12" rx="4" fill="#E3CC9C"/>'
      '<path d="M118 92 h96 l-10 38 a8 8 0 0 1 -8 6 h-60 a8 8 0 0 1 -8 -6 Z" fill="#9FB8B0"/><ellipse cx="166" cy="92" rx="48" ry="9" fill="#C9DAD4"/><ellipse cx="166" cy="92" rx="38" ry="5.5" fill="#B5CCC5"/>'
      '<path d="M110 20 v52 M110 20 q0 -12 -14 -12 h-8" fill="none" stroke="#23866D" stroke-width="8" stroke-linecap="round"/>'
      '<rect x="226" y="104" width="22" height="30" rx="6" fill="#23866D"/><rect x="231" y="96" width="12" height="9" rx="2" fill="#145C48"/>'
      '<rect x="256" y="98" width="58" height="11" rx="4" fill="#FFFFFF" stroke="#D7DFDB"/><rect x="252" y="110" width="64" height="11" rx="4" fill="#FFFFFF" stroke="#D7DFDB"/><rect x="256" y="122" width="58" height="11" rx="4" fill="#FFFFFF" stroke="#D7DFDB"/>'
      '</svg>';

  static const shroudingBanner =
      '<svg viewBox="0 0 330 140" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M85 140 V70 Q85 18 165 6 Q245 18 245 70 V140" fill="#EDE7DA" stroke="#C4A46B" stroke-opacity=".5"/>'
      '<rect x="70" y="112" width="190" height="20" rx="6" fill="#FFFFFF" stroke="#D7DFDB"/>'
      '<rect x="82" y="94" width="166" height="20" rx="6" fill="#FFFFFF" stroke="#D7DFDB"/>'
      '<rect x="94" y="76" width="142" height="20" rx="6" fill="#FFFFFF" stroke="#D7DFDB"/>'
      '<path d="M120 70 v66 M165 70 v66 M210 70 v66" stroke="#C4A46B" stroke-width="2" stroke-dasharray="3 3"/>'
      '<rect x="24" y="104" width="30" height="28" rx="8" fill="#E3CC9C"/><path d="M30 104 q9 -12 18 0" fill="none" stroke="#C4A46B" stroke-width="3"/>'
      '</svg>';

  static const prayerBanner =
      '<svg viewBox="0 0 330 140" xmlns="http://www.w3.org/2000/svg">'
      '<path d="M85 140 V70 Q85 18 165 6 Q245 18 245 70 V140" fill="#E3EEE9" stroke="#C4A46B" stroke-opacity=".5"/>'
      '<g fill="#23866D"><circle cx="110" cy="62" r="11"/><path d="M94 136 V96 a16 16 0 0 1 32 0 V136 Z"/></g>'
      '<g fill="#145C48"><circle cx="165" cy="56" r="12"/><path d="M147 136 V92 a18 18 0 0 1 36 0 V136 Z"/></g>'
      '<g fill="#23866D"><circle cx="220" cy="62" r="11"/><path d="M204 136 V96 a16 16 0 0 1 32 0 V136 Z"/></g>'
      '<rect x="70" y="134" width="190" height="6" rx="3" fill="#C4A46B"/>'
      '</svg>';
}

/// Renders one of the [ModuleArt] strings, excluded from semantics.
class ModuleArtView extends StatelessWidget {
  const ModuleArtView(this.svg, {super.key, this.width, this.height});

  final String svg;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SvgPicture.string(svg, width: width, height: height, fit: BoxFit.contain),
  );
}
