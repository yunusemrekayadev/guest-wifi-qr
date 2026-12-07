import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guest_wifi_qr/core/services.dart';
import 'package:guest_wifi_qr/features/wifi/data/secure_network_repository.dart';
import 'package:guest_wifi_qr/main.dart' as app;
import 'package:integration_test/integration_test.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../test/support/fixtures.dart';

Future<void> waitFor(WidgetTester tester, Finder target) async {
  final timeout = Stopwatch()..start();
  while (target.evaluate().isEmpty &&
      timeout.elapsed < const Duration(seconds: 12)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String label) async {
  final target = find.text(label);
  await tester.ensureVisible(target);
  await waitFor(tester, target.hitTestable());
  await tester.tap(target.hitTestable());
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'opens the installed app with platform preferences and secure storage',
    (tester) async {
      await app.main();
      await waitFor(tester, find.text('Network details'));
      expect(find.text('Guest Wi-Fi QR'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('generates, securely reloads, and forgets a guest network', (
    tester,
  ) async {
    final suffix = DateTime.now().microsecondsSinceEpoch;
    final key = 'integration_guest_$suffix';
    final repository = SecureNetworkRepository(secureNetworkStorage, key: key);
    addTearDown(() => secureNetworkStorage.delete(key: key));
    await tester.pumpWidget(testApp(repository));
    await waitFor(tester, find.text('Generate QR code'));
    await tester.enterText(
      find.byType(TextFormField).at(0),
      sampleNetwork.ssid,
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      sampleNetwork.password,
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tap(tester, 'Generate QR code');
    expect(
      tester.widget<QrImageView>(find.byType(QrImageView)).semanticsLabel,
      'Wi-Fi QR code for Studio Guest',
    );
    expect(await secureNetworkStorage.read(key: key), isNull);
    await tap(tester, 'Save on this device');
    await waitFor(tester, find.text('Saved on this device'));
    expect(await secureNetworkStorage.read(key: key), isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(
      testApp(SecureNetworkRepository(secureNetworkStorage, key: key)),
    );
    await waitFor(tester, find.text('Use saved network'));
    expect(find.byType(QrImageView), findsNothing);
    await tap(tester, 'Use saved network');
    final passwordField = tester.widget<EditableText>(
      find.byType(EditableText).at(1),
    );
    expect(passwordField.obscureText, isTrue);
    expect(passwordField.controller.text, sampleNetwork.password);
    await tap(tester, 'Forget saved network');
    await tap(tester, 'Forget');
    await waitFor(tester, find.text('Saved network removed'));
    expect(await secureNetworkStorage.read(key: key), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
