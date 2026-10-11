import 'package:flutter/material.dart';

import '../ornament/ornaments.dart';
import '../theme/app_icons.dart';
import '../theme/app_theme.dart';
import 'buttons.dart';

/// The app's top bar: a display-font title on the paper background, an
/// optional back button (mirrored in RTL) and trailing actions. Flat; a
/// hairline appears only once content scrolls under it.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backLabel,
    this.actions = const [],
    this.ornament = false,
  });

  final String title;
  final String? subtitle;

  /// Shows a back button when set.
  final VoidCallback? onBack;

  /// TalkBack label for the back button (localized by the caller).
  final String? backLabel;
  final List<Widget> actions;

  /// A faint rosette at the end of the bar, for top-level screens.
  final bool ornament;

  @override
  Size get preferredSize => Size.fromHeight(subtitle == null ? 64 : 80);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = context.text;
    return AppBar(
      toolbarHeight: preferredSize.height,
      automaticallyImplyLeading: false,
      backgroundColor: c.background,
      titleSpacing: onBack == null ? AppSpace.gutter : 0,
      leading:
          onBack == null
              ? null
              : IconButtonRound(
                icon: AppIcons.back,
                semanticLabel: backLabel ?? 'Back',
                onPressed: onBack,
              ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: t.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: t.caption.copyWith(color: c.inkMuted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
        ],
      ),
      flexibleSpace:
          ornament
              ? const Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: AppSpace.s8),
                  child: Ornament(size: 88, opacity: OrnamentOpacity.strong),
                ),
              )
              : null,
      actions: [...actions, const SizedBox(width: AppSpace.s8)],
      shape: Border(bottom: BorderSide(color: c.hairline.withValues(alpha: 0))),
      notificationPredicate: (n) => n.depth == 0,
    );
  }
}

/// Screen shell: paper background, [TopBar], 20 dp gutters, optional bottom
/// navigation and one bottom action.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.topBar,
    required this.body,
    this.bottomAction,
    this.bottomNavigation,
    this.padded = true,
  });

  final PreferredSizeWidget? topBar;
  final Widget body;

  /// The screen's single primary action, pinned above the system bar.
  final Widget? bottomAction;
  final Widget? bottomNavigation;

  /// Applies the side gutter to [body].
  final bool padded;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.background,
      appBar: topBar,
      body: SafeArea(
        top: topBar == null,
        bottom: bottomAction == null && bottomNavigation == null,
        child: padded ? Padding(padding: AppSpace.screen, child: body) : body,
      ),
      bottomNavigationBar:
          bottomNavigation ??
          (bottomAction == null
              ? null
              : DecoratedBox(
                decoration: BoxDecoration(
                  color: c.background,
                  border: Border(top: BorderSide(color: c.hairline)),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.gutter,
                      AppSpace.s12,
                      AppSpace.gutter,
                      AppSpace.s12,
                    ),
                    child: bottomAction,
                  ),
                ),
              )),
    );
  }
}
