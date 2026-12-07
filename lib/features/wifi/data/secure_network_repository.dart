import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/network_repository.dart';
import '../domain/wifi_network.dart';

class SecureNetworkRepository implements NetworkRepository {
  const SecureNetworkRepository(this.storage, {this.key = 'guest_network_v1'});

  final FlutterSecureStorage storage;
  final String key;

  @override
  Future<NetworkResult<WifiNetwork?>> load() => _guard(() async {
    final raw = await storage.read(key: key);
    if (raw == null) return null;
    try {
      if (jsonDecode(raw) case {
        'version': 1,
        'ssid': final String ssid,
        'password': final String password,
        'security': final String mode,
        'hidden': final bool hidden,
      }) {
        final security = WifiSecurity.values
            .where((entry) => entry.name == mode)
            .firstOrNull;
        if (security != null) {
          final network = WifiNetwork(
            ssid: ssid,
            security: security,
            password: password,
            hidden: hidden,
          );
          if (network.isValid) return network;
        }
      }
    } on FormatException {
      throw const NetworkStoreException(NetworkIssue.invalidRecord);
    }
    throw const NetworkStoreException(NetworkIssue.invalidRecord);
  });

  @override
  Future<NetworkResult<void>> save(WifiNetwork network) => _guard(() async {
    if (!network.isValid) {
      throw const NetworkStoreException(NetworkIssue.invalidNetwork);
    }
    await storage.write(
      key: key,
      value: jsonEncode({
        'version': 1,
        'ssid': network.ssid,
        'password': network.password,
        'security': network.security.name,
        'hidden': network.hidden,
      }),
    );
  });

  @override
  Future<NetworkResult<void>> forget() =>
      _guard(() => storage.delete(key: key));

  Future<NetworkResult<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return NetworkSuccess(await action());
    } on NetworkStoreException catch (error) {
      return NetworkFailure(error.issue);
    } on Exception {
      return const NetworkFailure(NetworkIssue.storage);
    }
  }
}
