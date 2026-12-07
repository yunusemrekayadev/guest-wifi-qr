import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
  ) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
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
        !await _confirm(s.savedNetwork, s.confirmReplace, s.replace)) {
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
    if (!await _confirm(s.forget, s.confirmForget, s.remove) || !mounted) {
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
    final theme = Theme.of(context);
    final controller = context.watch<WifiController>();
    return WifiPage(
      title: s.appTitle,
      actions: [
        TextButton(
          onPressed: () => context.push('/settings'),
          child: Text(s.settings),
        ),
        const SizedBox(width: 8),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            s.intro,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final input = _networkForm(controller);
              final preview = _qrPanel(controller);
              if (constraints.maxWidth >= 780) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: input),
                    const SizedBox(width: 16),
                    Expanded(child: preview),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [input, const SizedBox(height: 16), preview],
              );
            },
          ),
          const SizedBox(height: 16),
          _savedPanel(controller),
        ],
      ),
    );
  }

  Widget _networkForm(WifiController controller) {
    final s = context.strings;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(19),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                s.networkDetails,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _ssid,
                enabled: !controller.busy,
                autocorrect: false,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: s.ssid),
                validator: (value) =>
                    WifiNetwork.validSsid(value ?? '') ? null : s.invalidSsid,
                onChanged: (_) => _hideQr(),
              ),
              const SizedBox(height: 16),
              InputDecorator(
                decoration: InputDecoration(labelText: s.security),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<WifiSecurity>(
                    isExpanded: true,
                    isDense: true,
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
              if (_security == WifiSecurity.personal) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  enabled: !controller.busy,
                  autocorrect: false,
                  enableSuggestions: false,
                  obscureText: !_passwordShown,
                  decoration: InputDecoration(
                    labelText: s.password,
                    suffixIcon: IconButton(
                      tooltip: _passwordShown ? s.hidePassword : s.showPassword,
                      icon: Icon(
                        _passwordShown
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () =>
                          setState(() => _passwordShown = !_passwordShown),
                    ),
                  ),
                  validator: (value) => WifiNetwork.validPassword(value ?? '')
                      ? null
                      : s.invalidPassword,
                  onChanged: (_) => _hideQr(),
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.hidden),
                value: _hidden,
                onChanged: controller.busy
                    ? null
                    : (checked) {
                        setState(() => _hidden = checked);
                        _hideQr();
                      },
              ),
              const SizedBox(height: 7),
              FilledButton.icon(
                onPressed: controller.busy ? null : _generate,
                icon: const Icon(Icons.qr_code_2),
                label: Text(s.generate),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _qrPanel(WifiController controller) {
    final s = context.strings;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final network = controller.visible;
    final saved = controller.saved;
    final alreadySaved =
        network != null && saved != null && network.sameDetails(saved);
    return Card(
      key: _preview,
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.preview,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              network == null ? s.previewEmpty : s.previewHelp,
              style: TextStyle(color: colors.onPrimaryContainer),
            ),
            if (network != null) ...[
              const SizedBox(height: 14),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: QrImageView(
                    data: network.qrPayload,
                    version: QrVersions.auto,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                    backgroundColor: Colors.white,
                    size: 260,
                    padding: const EdgeInsets.all(34),
                    semanticsLabel: s.qrAccessibility(network.ssid),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    icon: Icon(alreadySaved ? Icons.check : Icons.lock_outline),
                    onPressed:
                        controller.busy ||
                            alreadySaved ||
                            controller.loadIssue != null
                        ? null
                        : () => _save(network),
                    label: Text(alreadySaved ? s.savedOnDevice : s.secureSave),
                  ),
                  TextButton(
                    onPressed: controller.hideQr,
                    child: Text(s.hideQr),
                  ),
                ],
              ),
              if (_saveIssue case final issue?)
                Semantics(
                  liveRegion: true,
                  child: Text(networkIssueText(s, issue)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _savedPanel(WifiController controller) {
    final s = context.strings;
    final saved = controller.saved;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(19),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.savedNetwork, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            if (controller.busy) const LinearProgressIndicator(),
            if (controller.loadIssue case final issue?) ...[
              Text(networkIssueText(s, issue)),
              TextButton(
                onPressed: controller.busy ? null : controller.load,
                child: Text(s.retry),
              ),
              if (issue == NetworkIssue.invalidRecord)
                TextButton(
                  onPressed: controller.busy ? null : _forget,
                  child: Text(s.forget),
                ),
            ] else if (saved != null) ...[
              Text(saved.ssid),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: controller.busy ? null : () => _restore(saved),
                    child: Text(s.loadSaved),
                  ),
                  TextButton(
                    onPressed: controller.busy ? null : _forget,
                    child: Text(s.forget),
                  ),
                ],
              ),
            ] else
              Semantics(
                liveRegion: _forgot,
                child: Text(_forgot ? s.forgotten : s.nothingSaved),
              ),
            if (_forgetIssue case final issue?)
              Semantics(
                liveRegion: true,
                child: Text(networkIssueText(s, issue)),
              ),
          ],
        ),
      ),
    );
  }
}
