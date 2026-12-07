import 'package:flutter/material.dart';

import '../../../core/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/network_repository.dart';

extension LocalizedWifi on BuildContext {
  AppLocalizations get strings => AppLocalizations.of(this)!;
}

String networkIssueText(AppLocalizations strings, NetworkIssue issue) =>
    switch (issue) {
      NetworkIssue.invalidNetwork => strings.invalidNetwork,
      NetworkIssue.invalidRecord => strings.invalidSaved,
      NetworkIssue.storage => strings.storageError,
    };

/// The page frame: a flat app bar and a centered, width-limited scroll view.
class WifiPage extends StatelessWidget {
  const WifiPage({
    required this.title,
    required this.child,
    this.actions,
    this.showLogo = false,
    super.key,
  });
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showLogo;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      titleSpacing: showLogo ? 20 : null,
      title: Row(
        children: [
          if (showLogo) ...[
            const WifiLogo(size: 34),
            const SizedBox(width: 12),
          ],
          Flexible(child: Text(title, overflow: TextOverflow.ellipsis)),
        ],
      ),
      actions: actions,
    ),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [child],
          ),
        ),
      ),
    ),
  );
}

/// The app mark: a Wi-Fi symbol on the brand gradient.
class WifiLogo extends StatelessWidget {
  const WifiLogo({this.size = 40, super.key});
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: WifiBrand.gradient,
        borderRadius: BorderRadius.circular(size * 0.32),
        boxShadow: [
          BoxShadow(
            color: WifiBrand.blue.withValues(alpha: 0.32),
            blurRadius: size * 0.4,
            offset: Offset(0, size * 0.12),
          ),
        ],
      ),
      child: Icon(Icons.wifi_rounded, color: Colors.white, size: size * 0.58),
    ),
  );
}

/// The gradient banner at the top of the home screen.
class HeroBanner extends StatelessWidget {
  const HeroBanner({required this.headline, required this.badges, super.key});
  final String headline;
  final List<(IconData, String)> badges;

  @override
  Widget build(BuildContext context) {
    final palette = WifiPalette.of(context);
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -28,
            bottom: -36,
            child: ExcludeSemantics(
              child: Icon(
                Icons.wifi_rounded,
                size: 180,
                color: palette.onHero.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: palette.onHero,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (icon, label) in badges)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.onHero.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(
                            color: palette.onHero.withValues(alpha: 0.22),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(icon, size: 16, color: palette.onHero),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                label,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: palette.onHero,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A rounded square with a tinted background, used as a leading icon.
class IconBadge extends StatelessWidget {
  const IconBadge({
    required this.icon,
    this.color,
    this.background,
    this.size = 44,
    super.key,
  });

  final IconData icon;
  final Color? color;
  final Color? background;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? colors.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        icon,
        size: size * 0.52,
        color: color ?? colors.onPrimaryContainer,
      ),
    );
  }
}

/// A card with an icon, a title and an optional subtitle above its content.
class SectionCard extends StatelessWidget {
  const SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconBadge(icon: icon, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: theme.textTheme.titleMedium),
                      if (subtitle case final help?) ...[
                        const SizedBox(height: 2),
                        Text(
                          help,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

enum BannerTone { info, success, danger }

/// An inline message with a tinted background, announced to screen readers.
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    required this.message,
    this.tone = BannerTone.info,
    this.announce = true,
    super.key,
  });

  final String message;
  final BannerTone tone;
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final palette = WifiPalette.of(context);
    final (foreground, background, icon) = switch (tone) {
      BannerTone.info => (
        colors.onSurfaceVariant,
        colors.surfaceContainer,
        Icons.info_outline_rounded,
      ),
      BannerTone.success => (
        palette.success,
        palette.successContainer,
        Icons.check_circle_outline_rounded,
      ),
      BannerTone.danger => (
        palette.danger,
        palette.dangerContainer,
        Icons.error_outline_rounded,
      ),
    };
    return Semantics(
      liveRegion: announce,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
