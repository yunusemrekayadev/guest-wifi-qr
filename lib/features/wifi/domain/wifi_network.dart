import 'dart:convert';

enum WifiSecurity { personal, open }

class WifiNetwork {
  const WifiNetwork({
    required this.ssid,
    required this.security,
    this.password = '',
    this.hidden = false,
  });

  final String ssid;
  final WifiSecurity security;
  final String password;
  final bool hidden;

  static final _controlCharacters = RegExp(r'[\x00-\x1f\x7f-\x9f]');
  static final _hex = RegExp(r'^[a-fA-F0-9]+$');
  static final _escapedCharacters = RegExp(r'[\\;,":]');

  static bool validSsid(String value) {
    if (value.isEmpty || _controlCharacters.hasMatch(value)) return false;
    final bytes = utf8.encode(value);
    return bytes.length <= 32 && utf8.decode(bytes) == value;
  }

  static bool validPassword(String value) =>
      _rawKey(value) ||
      (value.length >= 8 &&
          value.length <= 63 &&
          value.codeUnits.every((unit) => unit >= 0x20 && unit <= 0x7e));

  bool get isValid =>
      validSsid(ssid) &&
      (security == WifiSecurity.open
          ? password.isEmpty
          : validPassword(password));

  bool sameDetails(WifiNetwork other) =>
      ssid == other.ssid &&
      security == other.security &&
      password == other.password &&
      hidden == other.hidden;

  String get qrPayload {
    final data = StringBuffer(
      'WIFI:T:${security == WifiSecurity.personal ? 'WPA' : 'nopass'};S:${_textField(ssid)};',
    );
    if (security == WifiSecurity.personal) {
      data.write('P:${_rawKey(password) ? password : _textField(password)};');
    }
    if (hidden) data.write('H:true;');
    return '$data;';
  }

  static bool _rawKey(String value) =>
      value.length == 64 && _hex.hasMatch(value);

  static String _textField(String value) {
    final escaped = value.replaceAllMapped(
      _escapedCharacters,
      (match) => '\\${match[0]}',
    );
    return _hex.hasMatch(value) ? '"$escaped"' : escaped;
  }
}
