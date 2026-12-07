import 'package:flutter/foundation.dart';

import '../domain/network_repository.dart';
import '../domain/wifi_network.dart';

class WifiController extends ChangeNotifier {
  WifiController(this.repository);
  final NetworkRepository repository;

  WifiNetwork? saved;
  WifiNetwork? visible;
  NetworkIssue? loadIssue;
  bool busy = false;
  bool _disposed = false;

  Future<void> load() async {
    if (busy) return;
    busy = true;
    _notify();
    switch (await repository.load()) {
      case NetworkSuccess(:final value):
        saved = value;
        loadIssue = null;
      case NetworkFailure(:final issue):
        loadIssue = issue;
    }
    busy = false;
    _notify();
  }

  bool showQr(WifiNetwork network) {
    if (!network.isValid) return false;
    visible = network;
    _notify();
    return true;
  }

  void hideQr() {
    if (visible == null) return;
    visible = null;
    _notify();
  }

  Future<NetworkResult<void>> save(WifiNetwork network) async {
    if (busy) return const NetworkFailure(NetworkIssue.storage);
    busy = true;
    _notify();
    final result = await repository.save(network);
    if (result is NetworkSuccess<void>) {
      saved = network;
      loadIssue = null;
    }
    busy = false;
    _notify();
    return result;
  }

  Future<NetworkResult<void>> forget() async {
    if (busy) return const NetworkFailure(NetworkIssue.storage);
    busy = true;
    _notify();
    final result = await repository.forget();
    if (result is NetworkSuccess<void>) {
      saved = null;
      loadIssue = null;
      visible = null;
    }
    busy = false;
    _notify();
    return result;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
