import 'dart:convert';
import 'dart:typed_data';

import '../subscriptions/subscription_config.dart';

class PayloadEncodeException implements Exception {
  const PayloadEncodeException(this.message);
  final String message;
  @override
  String toString() => 'PayloadEncodeException: $message';
}

/// Turns what the user typed in the publish box into bytes.
/// auto, text, json -> UTF-8 of [input] unchanged (json is NOT reformatted or validated here).
/// hex -> parse hex digits; whitespace ignored; optional '0x' per token.
/// base64 -> standard or URL-safe, whitespace ignored, missing padding tolerated.
Uint8List encodePayload(String input, PayloadFormat format) {
  switch (format) {
    case PayloadFormat.auto:
    case PayloadFormat.text:
    case PayloadFormat.json:
      return Uint8List.fromList(utf8.encode(input));
    case PayloadFormat.hex:
      return _decodeHex(input);
    case PayloadFormat.base64:
      return _decodeBase64(input);
  }
}

final _whitespace = RegExp(r'\s+');

int _hexValue(int c) {
  if (c >= 0x30 && c <= 0x39) return c - 0x30;
  if (c >= 0x61 && c <= 0x66) return c - 0x61 + 10;
  if (c >= 0x41 && c <= 0x46) return c - 0x41 + 10;
  return -1;
}

Uint8List _decodeHex(String input) {
  final digits = <int>[];
  for (final token in input.trim().split(_whitespace)) {
    var t = token;
    if (t.startsWith('0x') || t.startsWith('0X')) t = t.substring(2);
    for (final c in t.codeUnits) {
      final v = _hexValue(c);
      if (v < 0) throw const PayloadEncodeException('Hex contains non-hex characters');
      digits.add(v);
    }
  }
  if (digits.length.isOdd) throw const PayloadEncodeException('Hex must have an even number of digits');
  final out = Uint8List(digits.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = (digits[2 * i] << 4) | digits[2 * i + 1];
  }
  return out;
}

Uint8List _decodeBase64(String input) {
  var s = input.replaceAll(_whitespace, '').replaceAll('-', '+').replaceAll('_', '/');
  var end = s.length;
  while (end > 0 && s.codeUnitAt(end - 1) == 0x3d) {
    end--;
  }
  s = s.substring(0, end);
  if (!RegExp(r'^[A-Za-z0-9+/]*$').hasMatch(s) || s.length % 4 == 1) {
    throw const PayloadEncodeException('Invalid base64');
  }
  s = s.padRight((s.length + 3) ~/ 4 * 4, '=');
  try {
    return base64.decode(s);
  } on FormatException {
    throw const PayloadEncodeException('Invalid base64');
  }
}

/// True when [input] parses as JSON (any JSON value, including "3" or "\"x\"").
bool isValidJson(String input) {
  try {
    jsonDecode(input);
    return true;
  } on FormatException {
    return false;
  }
}

/// How a payload is shown in the message list.
class DisplayedPayload {
  const DisplayedPayload(this.text, this.shownAs);
  final String text;
  final PayloadFormat shownAs; // never PayloadFormat.auto
}

const _truncationSuffix = '\n…';
const _prettyJson = JsonEncoder.withIndent('  ');

/// Strict UTF-8 decode; null when malformed or containing control chars other than \t \n \r.
String? _cleanText(Uint8List bytes) {
  final String s;
  try {
    s = utf8.decode(bytes);
  } on FormatException {
    return null;
  }
  for (final r in s.runes) {
    if (r < 0x20 && r != 0x09 && r != 0x0a && r != 0x0d) return null;
  }
  return s;
}

/// Renders [bytes] for display using [format]; payloads over [maxBytes] are cut and get a trailing '\n…'.
/// With [pretty] false, JSON is shown as received instead of indented.
DisplayedPayload formatPayload(Uint8List bytes, PayloadFormat format, {int maxBytes = 65536, bool pretty = true}) {
  final truncated = bytes.length > maxBytes;
  final head = truncated ? Uint8List.sublistView(bytes, 0, maxBytes) : bytes;
  final tail = truncated ? _truncationSuffix : '';

  // Prefix ending on a UTF-8 character boundary of the original payload.
  Uint8List textHead() {
    if (!truncated) return bytes;
    var c = maxBytes;
    while (c > 0 && c > maxBytes - 4 && (bytes[c] & 0xC0) == 0x80) {
      c--;
    }
    return Uint8List.sublistView(bytes, 0, c);
  }

  DisplayedPayload hex() =>
      DisplayedPayload(head.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ') + tail, PayloadFormat.hex);

  switch (format) {
    case PayloadFormat.hex:
      return hex();
    case PayloadFormat.base64:
      return DisplayedPayload(base64.encode(head) + tail, PayloadFormat.base64);
    case PayloadFormat.text:
      return DisplayedPayload(utf8.decode(textHead(), allowMalformed: true) + tail, PayloadFormat.text);
    case PayloadFormat.json:
      final text = utf8.decode(textHead(), allowMalformed: true);
      if (!truncated) {
        try {
          final v = jsonDecode(text);
          return DisplayedPayload(pretty ? _prettyJson.convert(v) : text.trim(), PayloadFormat.json);
        } on FormatException {
          // fall through to text
        }
      }
      return DisplayedPayload(text + tail, PayloadFormat.text);
    case PayloadFormat.auto:
      if (bytes.isEmpty) return const DisplayedPayload('', PayloadFormat.text);
      final text = _cleanText(textHead());
      if (text == null) return hex();
      if (!truncated) {
        try {
          final v = jsonDecode(text);
          if (v is Map || v is List) {
            return DisplayedPayload(pretty ? _prettyJson.convert(v) : text.trim(), PayloadFormat.json);
          }
        } on FormatException {
          // plain text
        }
      }
      return DisplayedPayload(text + tail, PayloadFormat.text);
  }
}
