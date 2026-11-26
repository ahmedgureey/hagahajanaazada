import 'package:flutter/material.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/localization/app_language.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/module_art.dart';

/// Shows the splash screen immediately (first frame), loads saved
/// preferences in the background, then hands over to the app. There is no
/// artificial delay: the splash stays only as long as loading takes.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key, required this.load, required this.builder});

  final Future<Object> Function() load;
  final Widget Function(Object loaded) builder;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<Object> _future = widget.load();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Object>(
      future: _future,
      builder: (context, snapshot) => snapshot.hasData
          ? widget.builder(snapshot.data!)
          : MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.forLanguage(AppLanguage.defaultLanguage),
              home: const SplashScreen(),
            ),
    );
  }
}

/// Deep-green splash with the brand mark and the app name in Somali and
/// Arabic (design v2). The language is not known yet, so both are shown;
/// both come from the ARB files.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final so = lookupAppLocalizations(const Locale('so'));
    final ar = lookupAppLocalizations(const Locale('ar'));
    return Scaffold(
      key: const ValueKey('splash'),
      backgroundColor: AppColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
                border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
              ),
              child: const ModuleArtView(ModuleArt.brandMark),
            ),
            const SizedBox(height: 22),
            Text(
              so.appName,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              ar.appName,
              textDirection: TextDirection.rtl,
              style: const TextStyle(
                fontFamily: AppFonts.sacred,
                fontFamilyFallback: AppFonts.sacredFallback,
                fontSize: 22,
                color: Color(0xFFE3CC9C),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
