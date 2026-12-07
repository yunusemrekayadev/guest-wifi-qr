import 'package:flutter/material.dart';

import 'core/preferences.dart';
import 'core/services.dart';
import 'features/wifi/data/secure_network_repository.dart';
import 'wifi_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await AppPreferences.load();
  const repository = SecureNetworkRepository(secureNetworkStorage);
  runApp(WifiApp(services: wifiServices(repository, preferences)));
}
