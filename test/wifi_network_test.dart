import 'package:flutter_test/flutter_test.dart';
import 'package:guest_wifi_qr/features/wifi/domain/wifi_network.dart';

void main() {
  test('escapes every delimiter in WPA credentials and includes a hidden flag', () {
    const network = WifiNetwork(
      ssid: r'Studio; A:\, "Guest"',
      password: r'abc;def\z:"x,y',
      security: WifiSecurity.personal,
      hidden: true,
    );
    expect(network.isValid, isTrue);
    expect(
      network.qrPayload,
      r'WIFI:T:WPA;S:Studio\; A\:\\\, \"Guest\";P:abc\;def\\z\:\"x\,y;H:true;;',
    );
  });

  test('open networks omit the password and preserve spaces in the SSID', () {
    const network = WifiNetwork(
      ssid: ' Café Guest ',
      security: WifiSecurity.open,
    );
    expect(network.qrPayload, 'WIFI:T:nopass;S: Café Guest ;;');
    expect(
      const WifiNetwork(
        ssid: 'Guest',
        security: WifiSecurity.open,
        password: 'ignored',
      ).isValid,
      isFalse,
    );
  });

  test('distinguishes hex-looking text from a raw 64-digit pre-shared key', () {
    const text = WifiNetwork(
      ssid: 'ABCD',
      password: '01234567',
      security: WifiSecurity.personal,
    );
    final key = 'f1' * 32;
    final raw = WifiNetwork(
      ssid: 'ABCD',
      password: key,
      security: WifiSecurity.personal,
    );
    expect(text.qrPayload, 'WIFI:T:WPA;S:"ABCD";P:"01234567";;');
    expect(raw.isValid, isTrue);
    expect(raw.qrPayload, 'WIFI:T:WPA;S:"ABCD";P:$key;;');
  });

  test('checks SSID byte length and excludes unusable control characters', () {
    expect(WifiNetwork.validSsid(''), isFalse);
    expect(WifiNetwork.validSsid('x' * 32), isTrue);
    expect(WifiNetwork.validSsid('é' * 16), isTrue);
    expect(WifiNetwork.validSsid('é' * 17), isFalse);
    expect(WifiNetwork.validSsid('new\nline'), isFalse);
    expect(WifiNetwork.validSsid(String.fromCharCode(0xd800)), isFalse);
  });

  test('validates WPA length, ASCII range, and exact raw key format', () {
    expect(WifiNetwork.validPassword('a' * 7), isFalse);
    expect(WifiNetwork.validPassword(' aaaaab '), isTrue);
    expect(WifiNetwork.validPassword('x' * 63), isTrue);
    expect(WifiNetwork.validPassword('x' * 64), isFalse);
    expect(WifiNetwork.validPassword('a' * 65), isFalse);
    expect(WifiNetwork.validPassword('a' * 64), isTrue);
    expect(WifiNetwork.validPassword('pässword'), isFalse);
    expect(WifiNetwork.validPassword('password\n'), isFalse);
  });
}
