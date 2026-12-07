import 'package:flutter/material.dart';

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

class WifiPage extends StatelessWidget {
  const WifiPage({
    required this.title,
    required this.child,
    this.actions,
    super.key,
  });
  final String title;
  final Widget child;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: actions),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [child],
          ),
        ),
      ),
    ),
  );
}
