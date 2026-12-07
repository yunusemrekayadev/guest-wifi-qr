import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guest_wifi_qr/features/wifi/data/secure_network_repository.dart';
import 'package:guest_wifi_qr/features/wifi/domain/network_repository.dart';
import 'package:guest_wifi_qr/features/wifi/domain/wifi_network.dart';

import 'support/fixtures.dart';

void main() {
  const storage = FlutterSecureStorage();
  const repository = SecureNetworkRepository(storage);

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'reloads a securely saved record and removes the single record on forget',
    () async {
      expect(
        (await repository.load() as NetworkSuccess<WifiNetwork?>).value,
        isNull,
      );
      expect(await repository.save(sampleNetwork), isA<NetworkSuccess<void>>());
      final values = await storage.readAll();
      expect(values.keys, [repository.key]);
      final reloaded = await repository.load() as NetworkSuccess<WifiNetwork?>;
      expect(reloaded.value?.sameDetails(sampleNetwork), isTrue);
      expect(await repository.forget(), isA<NetworkSuccess<void>>());
      expect(await storage.read(key: repository.key), isNull);
    },
  );

  test('an invalid replacement leaves the saved network intact', () async {
    await repository.save(sampleNetwork);
    const invalid = WifiNetwork(
      ssid: 'Other',
      security: WifiSecurity.personal,
      password: 'short',
    );
    final result = await repository.save(invalid) as NetworkFailure<void>;
    expect(result.issue, NetworkIssue.invalidNetwork);
    final reloaded = await repository.load() as NetworkSuccess<WifiNetwork?>;
    expect(reloaded.value?.sameDetails(sampleNetwork), isTrue);
  });

  test(
    'returns a typed issue for malformed JSON and unsupported schemas',
    () async {
      for (final value in [
        '{',
        '{"version":2}',
        '{"version":1,"ssid":"Guest","security":"wep","password":"anything","hidden":false}',
      ]) {
        await storage.write(key: repository.key, value: value);
        final result = await repository.load() as NetworkFailure<WifiNetwork?>;
        expect(result.issue, NetworkIssue.invalidRecord);
      }
      expect(await repository.forget(), isA<NetworkSuccess<void>>());
    },
  );
}
