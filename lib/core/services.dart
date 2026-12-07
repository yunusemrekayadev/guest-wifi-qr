import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../features/wifi/domain/network_repository.dart';
import 'preferences.dart';

const secureNetworkStorage = FlutterSecureStorage(
  iOptions: IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  ),
);

GetIt wifiServices(NetworkRepository repository, AppPreferences preferences) =>
    GetIt.asNewInstance()
      ..registerSingleton<NetworkRepository>(repository)
      ..registerSingleton<AppPreferences>(preferences);
