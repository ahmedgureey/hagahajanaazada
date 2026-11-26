import 'package:flutter/material.dart';

import '../localization/localization_config.dart';

/// Icons that point "forward" or "back". All of them have
/// `matchTextDirection: true`, so Flutter mirrors them automatically in
/// right-to-left (Arabic) layouts. Use these instead of picking
/// left/right arrows by hand. Non-directional icons must never be mirrored.
abstract final class DirectionalIcons {
  static const IconData forward = Icons.chevron_right;
  static const IconData back = Icons.arrow_back;
  static const IconData next = Icons.arrow_forward;

  static const List<IconData> all = [forward, back, next];
}

/// A "go back" button that mirrors in RTL and has a localized tooltip.
class DirectionalBackButton extends StatelessWidget {
  const DirectionalBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(DirectionalIcons.back),
      // App string, not MaterialLocalizations: Somali has no built-in strings.
      tooltip: context.l10n.back,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: onPressed ?? () => Navigator.maybePop(context),
    );
  }
}
