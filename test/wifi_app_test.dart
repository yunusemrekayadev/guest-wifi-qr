import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:guest_wifi_qr/features/wifi/domain/network_repository.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'support/fixtures.dart';

Future<void> tap(WidgetTester tester, String label, {bool last = false}) async {
  final match = find.text(label);
  final target = last ? match.last : match;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Finder field(int index) => find.byType(TextFormField).at(index);

Future<void> enterSample(
  WidgetTester tester, {
  String ssid = 'Studio Guest',
}) async {
  await tester.enterText(field(0), ssid);
  await tester.enterText(field(1), sampleNetwork.password);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'validates protected fields, builds a QR, and hides stale codes',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 620));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = MemoryNetworkRepository();
      await tester.pumpWidget(testApp(repository));
      await tester.pumpAndSettle();
      await tap(tester, 'Generate QR code');
      expect(find.textContaining('1–32 UTF-8 bytes'), findsOneWidget);
      expect(find.textContaining('8–63 printable ASCII'), findsOneWidget);
      expect(find.byType(QrImageView), findsNothing);

      await enterSample(tester);
      await tester.ensureVisible(field(1));
      await tester.pumpAndSettle();
      final password = find.byType(EditableText).at(1);
      expect(tester.widget<EditableText>(password).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(password).obscureText, isFalse);
      await tester.tap(find.byTooltip('Hide password'));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(password).obscureText, isTrue);
      await tester.tap(find.byTooltip('Show password'));
      await tap(tester, 'Generate QR code');
      expect(tester.widget<EditableText>(password).obscureText, isTrue);
      expect(
        tester.widget<QrImageView>(find.byType(QrImageView)).semanticsLabel,
        'Wi-Fi QR code for Studio Guest',
      );
      expect(repository.current, isNull);

      await tester.ensureVisible(field(0));
      await tester.enterText(field(0), 'Changed Guest');
      await tester.pumpAndSettle();
      expect(find.byType(QrImageView), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('open network mode removes an entered password from the draft', (
    tester,
  ) async {
    await tester.pumpWidget(testApp(MemoryNetworkRepository()));
    await tester.pumpAndSettle();
    await enterSample(tester);
    await tap(tester, 'WPA / WPA2 Personal');
    await tap(tester, 'Open network', last: true);
    expect(find.byType(TextFormField), findsOneWidget);
    await tap(tester, 'Hidden network');
    await tap(tester, 'Generate QR code');
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('Open network'), findsOneWidget);
    await tap(tester, 'Hide QR code');
    expect(find.byType(QrImageView), findsNothing);
  });

  testWidgets(
    'requires an explicit save and confirms replacing a saved network',
    (tester) async {
      final repository = MemoryNetworkRepository()..current = sampleNetwork;
      await tester.pumpWidget(testApp(repository));
      await tester.pumpAndSettle();
      await enterSample(tester, ssid: 'New Guest');
      await tap(tester, 'Generate QR code');
      await tap(tester, 'Save on this device');
      expect(
        find.text('Replace the Wi-Fi details already saved on this device?'),
        findsOneWidget,
      );
      await tap(tester, 'Cancel');
      expect(repository.current?.ssid, 'Studio Guest');
      await tap(tester, 'Save on this device');
      await tap(tester, 'Replace');
      expect(repository.current?.ssid, 'New Guest');
      expect(find.text('Saved on this device'), findsOneWidget);
    },
  );

  testWidgets('reports a storage failure and can retry the operation', (
    tester,
  ) async {
    final repository = MemoryNetworkRepository()
      ..loadIssue = NetworkIssue.storage;
    await tester.pumpWidget(testApp(repository));
    await tester.pumpAndSettle();
    expect(
      find.text('Secure storage could not complete the operation.'),
      findsOneWidget,
    );
    repository.loadIssue = null;
    await tap(tester, 'Try again');
    await enterSample(tester);
    await tap(tester, 'Generate QR code');
    repository.failSave = true;
    await tap(tester, 'Save on this device');
    expect(
      find.text('Secure storage could not complete the operation.'),
      findsOneWidget,
    );
    expect(repository.current, isNull);
    repository.failSave = false;
    await tap(tester, 'Save on this device');
    expect(find.text('Saved on this device'), findsOneWidget);
  });

  testWidgets(
    'selects both languages and explicit dark and light appearances',
    (tester) async {
      await tester.pumpWidget(testApp(MemoryNetworkRepository()));
      await tester.pumpAndSettle();
      await tap(tester, 'Settings');
      await tap(tester, 'Dark');
      await tap(tester, 'Türkçe');
      final settingsTitle = find.text('Ayarlar');
      expect(settingsTitle, findsOneWidget);
      expect(
        Theme.of(tester.element(settingsTitle)).brightness,
        Brightness.dark,
      );
      await tap(tester, 'English');
      await tap(tester, 'Light');
      expect(
        Theme.of(tester.element(find.text('Appearance'))).brightness,
        Brightness.light,
      );
    },
  );
}
