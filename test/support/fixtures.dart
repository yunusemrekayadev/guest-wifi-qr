import 'package:flutter/material.dart';
import 'package:guest_wifi_qr/core/preferences.dart';
import 'package:guest_wifi_qr/core/services.dart';
import 'package:guest_wifi_qr/features/wifi/domain/network_repository.dart';
import 'package:guest_wifi_qr/features/wifi/domain/wifi_network.dart';
import 'package:guest_wifi_qr/wifi_app.dart';

const sampleNetwork = WifiNetwork(
  ssid: 'Studio Guest',
  security: WifiSecurity.personal,
  password: 'demo-guest-2026',
);

Widget testApp(NetworkRepository repository) =>
    WifiApp(services: wifiServices(repository, AppPreferences(null)));

class MemoryNetworkRepository implements NetworkRepository {
  WifiNetwork? current;
  NetworkIssue? loadIssue;
  bool failSave = false;

  @override
  Future<NetworkResult<WifiNetwork?>> load() async =>
      loadIssue == null ? NetworkSuccess(current) : NetworkFailure(loadIssue!);

  @override
  Future<NetworkResult<void>> save(WifiNetwork network) async {
    if (failSave) return const NetworkFailure(NetworkIssue.storage);
    current = network;
    return const NetworkSuccess(null);
  }

  @override
  Future<NetworkResult<void>> forget() async {
    current = null;
    loadIssue = null;
    return const NetworkSuccess(null);
  }
}
