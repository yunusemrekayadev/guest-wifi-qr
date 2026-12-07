import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/theme.dart';

import '../domain/network_repository.dart';
import '../domain/wifi_network.dart';
import 'wifi_controller.dart';
import 'wifi_widgets.dart';

class WifiHome extends StatefulWidget {
  const WifiHome({super.key});

  @override
  State<WifiHome> createState() => _WifiHomeState();
}

class _WifiHomeState extends State<WifiHome> {
  final _form = GlobalKey<FormState>();
  final _preview = GlobalKey();
  final _ssid = TextEditingController();
  final _password = TextEditingController();
  WifiSecurity _security = WifiSecurity.personal;
  bool _hidden = false;
  bool _passwordShown = false;
  bool _forgot = false;
  NetworkIssue? _saveIssue;
  NetworkIssue? _forgetIssue;

  WifiNetwork get _draft => WifiNetwork(
    ssid: _ssid.text,
    password: _security == WifiSecurity.personal ? _password.text : '',
    security: _security,
    hidden: _hidden,
  );

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  void _hideQr() => context.read<WifiController>().hideQr();

  void _generate() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (_saveIssue != null || _passwordShown) {
      setState(() {
        _saveIssue = null;
        _passwordShown = false;
      });
    }
    if (!context.read<WifiController>().showQr(_draft)) return;
    if (MediaQuery.sizeOf(context).width < 820) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_preview.currentContext case final previewContext?) {
          Scrollable.ensureVisible(
            previewContext,
            alignment: 0,
            duration: const Duration(milliseconds: 240),
          );
        }
      });
    }
  }

  void _restore(WifiNetwork network) {
    _form.currentState?.reset();
    setState(() {
      _ssid.text = network.ssid;
      _password.text = network.password;
      _security = network.security;
      _hidden = network.hidden;
      _passwordShown = false;
    });
    _hideQr();
  }

  Future<bool> _confirm(
    String title,
    String description,
    String action,
    IconData icon,
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: Icon(icon),
          title: Text(title),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(context.strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _save(WifiNetwork network) async {
    final controller = context.read<WifiController>();
    final s = context.strings;
    if (controller.saved != null &&
        !await _confirm(
          s.savedNetwork,
          s.confirmReplace,
          s.replace,
          Icons.swap_horiz_rounded,
        )) {
      return;
    }
    if (!mounted || !identical(controller.visible, network)) return;
    final result = await controller.save(network);
    if (!mounted) return;
    setState(() {
      _saveIssue = result is NetworkFailure<void> ? result.issue : null;
      if (result is NetworkSuccess<void>) {
        _forgot = false;
        _forgetIssue = null;
      }
    });
  }

  Future<void> _forget() async {
    FocusScope.of(context).unfocus();
    final controller = context.read<WifiController>();
    final saved = controller.saved;
    final s = context.strings;
    if (!await _confirm(
          s.forget,
          s.confirmForget,
          s.remove,
          Icons.delete_outline_rounded,
        ) ||
        !mounted) {
      return;
    }
    final result = await controller.forget();
    if (!mounted) return;
    setState(() {
      _forgot = result is NetworkSuccess<void>;
      _forgetIssue = result is NetworkFailure<void> ? result.issue : null;
      if (_forgot && saved != null && _draft.sameDetails(saved)) {
        _form.currentState?.reset();
        _ssid.clear();
        _password.clear();
        _security = WifiSecurity.personal;
        _hidden = false;
        _passwordShown = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final controller = context.watch<WifiController>();
    return WifiPage(
      title: s.appTitle,
      showLogo: true,
      actions: [
        TextButton.icon(
          onPressed: () => context.push('/settings'),
          icon: const Icon(Icons.tune_rounded, size: 20),
          label: Text(s.settings),
        ),
        const SizedBox(width: 12),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroBanner(
            headline: s.intro,
            badges: [
              (Icons.cloud_off_rounded, s.badgeOffline),
              (Icons.shield_outlined, s.badgePrivate),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, constraints) {
              final input = _networkForm(controller);
              final preview = _qrPanel(controller);
              if (constraints.maxWidth >= 780) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: input),
                    const SizedBox(width: 20),
                    Expanded(child: preview),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [input, const SizedBox(height: 20), preview],
              );
            },
          ),
          const SizedBox(height: 20),
          _savedPanel(controller),
        ],
      ),
    );
  }

  Widget _networkForm(WifiController controller) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SectionCard(
      title: s.networkDetails,
      subtitle: s.networkDetailsHelp,
      icon: Icons.router_outlined,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _ssid,
              enabled: !controller.busy,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.ssid,
                prefixIcon: const Icon(Icons.wifi_rounded),
              ),
              validator: (value) =>
                  WifiNetwork.validSsid(value ?? '') ? null : s.invalidSsid,
              onChanged: (_) => _hideQr(),
            ),
            const SizedBox(height: 14),
            InputDecorator(
              decoration: InputDecoration(
                labelText: s.security,
                prefixIcon: Icon(
                  _security == WifiSecurity.personal
                      ? Icons.lock_outline_rounded
                      : Icons.lock_open_rounded,
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<WifiSecurity>(
                  isExpanded: true,
                  isDense: true,
                  borderRadius: BorderRadius.circular(16),
                  icon: const Icon(Icons.expand_more_rounded),
                  value: _security,
                  items: [
                    DropdownMenuItem(
                      value: WifiSecurity.personal,
                      child: Text(s.protectedNetwork),
                    ),
                    DropdownMenuItem(
                      value: WifiSecurity.open,
                      child: Text(s.openNetwork),
                    ),
                  ],
                  onChanged: controller.busy
                      ? null
                      : (value) {
                          if (value == null || _security == value) return;
                          setState(() {
                            _security = value;
                            _passwordShown = false;
                            if (value == WifiSecurity.open) _password.clear();
                          });
                          _hideQr();
                        },
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _security == WifiSecurity.personal
                  ? Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: TextFormField(
                        controller: _password,
                        enabled: !controller.busy,
                        autocorrect: false,
                        enableSuggestions: false,
                        obscureText: !_passwordShown,
                        decoration: InputDecoration(
                          labelText: s.password,
                          prefixIcon: const Icon(Icons.key_rounded),
                          suffixIcon: IconButton(
                            tooltip: _passwordShown
                                ? s.hidePassword
                                : s.showPassword,
                            icon: Icon(
                              _passwordShown
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                            onPressed: () => setState(
                              () => _passwordShown = !_passwordShown,
                            ),
                          ),
                        ),
                        validator: (value) =>
                            WifiNetwork.validPassword(value ?? '')
                            ? null
                            : s.invalidPassword,
                        onChanged: (_) => _hideQr(),
                      ),
                    )
                  : const SizedBox(width: double.infinity),
            ),
            const SizedBox(height: 14),
            Material(
              color: colors.surfaceContainer.withValues(alpha: 0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: colors.outlineVariant),
              ),
              clipBehavior: Clip.antiAlias,
              child: SwitchListTile(
                contentPadding: const EdgeInsets.fromLTRB(12, 2, 10, 2),
                secondary: Icon(
                  Icons.visibility_off_outlined,
                  color: colors.onSurfaceVariant,
                ),
                title: Text(s.hidden),
                subtitle: Text(s.hiddenHelp),
                value: _hidden,
                onChanged: controller.busy
                    ? null
                    : (checked) {
                        setState(() => _hidden = checked);
                        _hideQr();
                      },
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: controller.busy ? null : _generate,
              icon: const Icon(Icons.qr_code_2_rounded),
              label: Text(s.generate),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qrPanel(WifiController controller) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = WifiPalette.of(context);
    final network = controller.visible;
    final saved = controller.saved;
    final alreadySaved =
        network != null && saved != null && network.sameDetails(saved);
    return KeyedSubtree(
      key: _preview,
      child: SectionCard(
        title: s.preview,
        subtitle: network == null ? s.previewEmpty : s.previewHelp,
        icon: Icons.qr_code_2_rounded,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOutCubic,
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: ScaleTransition(
              scale: Tween(begin: 0.97, end: 1.0).animate(animation),
              child: child,
            ),
          ),
          child: network == null
              ? _qrPlaceholder(colors)
              : Column(
                  key: ValueKey(network),
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _qrTicket(network),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        if (alreadySaved)
                          FilledButton.tonalIcon(
                            style: FilledButton.styleFrom(
                              disabledBackgroundColor: palette.successContainer,
                              disabledForegroundColor: palette.success,
                            ),
                            icon: const Icon(Icons.verified_rounded),
                            onPressed: null,
                            label: Text(s.savedOnDevice),
                          )
                        else
                          FilledButton.tonalIcon(
                            icon: const Icon(Icons.lock_outline_rounded),
                            onPressed:
                                controller.busy || controller.loadIssue != null
                                ? null
                                : () => _save(network),
                            label: Text(s.secureSave),
                          ),
                        TextButton.icon(
                          onPressed: controller.hideQr,
                          icon: const Icon(Icons.close_rounded, size: 20),
                          label: Text(s.hideQr),
                        ),
                      ],
                    ),
                    if (_saveIssue case final issue?) ...[
                      const SizedBox(height: 12),
                      StatusBanner(
                        message: networkIssueText(s, issue),
                        tone: BannerTone.danger,
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }

  Widget _qrPlaceholder(ColorScheme colors) => Container(
    key: const ValueKey('empty'),
    height: 220,
    decoration: BoxDecoration(
      color: colors.surfaceContainer.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: colors.outlineVariant, width: 1.5),
    ),
    child: Center(
      child: ExcludeSemantics(
        child: Icon(
          Icons.qr_code_scanner_rounded,
          size: 88,
          color: colors.onSurfaceVariant.withValues(alpha: 0.35),
        ),
      ),
    ),
  );

  Widget _qrTicket(WifiNetwork network) {
    final s = context.strings;
    final theme = Theme.of(context);
    const ink = Color(0xff0f172a);
    const muted = Color(0xff64748b);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xffe2e8f0)),
            boxShadow: [
              BoxShadow(
                color: WifiBrand.blue.withValues(alpha: 0.18),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LayoutBuilder(
                  builder: (context, constraints) => QrImageView(
                    data: network.qrPayload,
                    version: QrVersions.auto,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: ink,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: ink,
                    ),
                    size: constraints.maxWidth.clamp(160, 260).toDouble(),
                    padding: const EdgeInsets.all(14),
                    semanticsLabel: s.qrAccessibility(network.ssid),
                  ),
                ),
                const SizedBox(height: 6),
                const Divider(color: Color(0xffe2e8f0)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: WifiBrand.gradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.wifi_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.scanToJoin,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: muted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            network.ssid,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ExcludeSemantics(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (network.hidden)
                            const Padding(
                              padding: EdgeInsets.only(left: 6),
                              child: Icon(
                                Icons.visibility_off_outlined,
                                size: 18,
                                color: muted,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Icon(
                              network.security == WifiSecurity.personal
                                  ? Icons.lock_rounded
                                  : Icons.lock_open_rounded,
                              size: 18,
                              color: muted,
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
        ),
      ),
    );
  }

  Widget _savedPanel(WifiController controller) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final palette = WifiPalette.of(context);
    final saved = controller.saved;
    final dangerStyle = TextButton.styleFrom(foregroundColor: palette.danger);
    return SectionCard(
      title: s.savedNetwork,
      subtitle: s.savedNetworkHelp,
      icon: Icons.bookmark_outline_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (controller.busy) ...[
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
          ],
          if (controller.loadIssue case final issue?) ...[
            StatusBanner(
              message: networkIssueText(s, issue),
              tone: BannerTone.danger,
              announce: false,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: controller.busy ? null : controller.load,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: Text(s.retry),
                ),
                if (issue == NetworkIssue.invalidRecord)
                  TextButton.icon(
                    style: dangerStyle,
                    onPressed: controller.busy ? null : _forget,
                    icon: const Icon(Icons.delete_outline_rounded, size: 20),
                    label: Text(s.forget),
                  ),
              ],
            ),
          ] else if (saved != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.surfaceContainer.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Row(
                children: [
                  IconBadge(
                    icon: Icons.wifi_rounded,
                    size: 40,
                    background: palette.successContainer,
                    color: palette.success,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      saved.ssid,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  ExcludeSemantics(
                    child: Icon(
                      saved.security == WifiSecurity.personal
                          ? Icons.lock_rounded
                          : Icons.lock_open_rounded,
                      size: 18,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  onPressed: controller.busy ? null : () => _restore(saved),
                  icon: const Icon(Icons.download_rounded, size: 20),
                  label: Text(s.loadSaved),
                ),
                TextButton.icon(
                  style: dangerStyle,
                  onPressed: controller.busy ? null : _forget,
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  label: Text(s.forget),
                ),
              ],
            ),
          ] else
            StatusBanner(
              message: _forgot ? s.forgotten : s.nothingSaved,
              tone: _forgot ? BannerTone.success : BannerTone.info,
              announce: _forgot,
            ),
          if (_forgetIssue case final issue?) ...[
            const SizedBox(height: 12),
            StatusBanner(
              message: networkIssueText(s, issue),
              tone: BannerTone.danger,
            ),
          ],
        ],
      ),
    );
  }
}
