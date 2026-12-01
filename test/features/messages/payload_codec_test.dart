import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/messages/payload_codec.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';

Uint8List b(List<int> v) => Uint8List.fromList(v);
Uint8List u(String s) => Uint8List.fromList(utf8.encode(s));

void main() {
  group('encodePayload', () {
    test('auto, text and json are UTF-8 unchanged', () {
      for (final f in [PayloadFormat.auto, PayloadFormat.text, PayloadFormat.json]) {
        expect(encodePayload('hé {', f), utf8.encode('hé {'), reason: '$f');
      }
      expect(encodePayload('{"a":   1}', PayloadFormat.json), utf8.encode('{"a":   1}'));
      expect(encodePayload('', PayloadFormat.text), isEmpty);
    });

    test('hex accepts spaces, 0x, upper and lower case', () {
      expect(encodePayload('48 65 6c', PayloadFormat.hex), [0x48, 0x65, 0x6c]);
      expect(encodePayload('48656C', PayloadFormat.hex), [0x48, 0x65, 0x6c]);
      expect(encodePayload('0x48 0x65', PayloadFormat.hex), [0x48, 0x65]);
      expect(encodePayload(' 0X4a\n\tFf ', PayloadFormat.hex), [0x4a, 0xff]);
      expect(encodePayload('', PayloadFormat.hex), isEmpty);
    });

    test('hex rejects odd digit counts and non-hex characters', () {
      expect(
        () => encodePayload('486', PayloadFormat.hex),
        throwsA(isA<PayloadEncodeException>().having((e) => e.message, 'message', 'Hex must have an even number of digits')),
      );
      expect(() => encodePayload('4 86', PayloadFormat.hex), throwsA(isA<PayloadEncodeException>()));
      expect(() => encodePayload('zz', PayloadFormat.hex), throwsA(isA<PayloadEncodeException>()));
      expect(() => encodePayload('48 6g', PayloadFormat.hex), throwsA(isA<PayloadEncodeException>()));
    });

    test('base64 standard, URL-safe, unpadded and whitespace', () {
      expect(encodePayload('SGVsbG8=', PayloadFormat.base64), utf8.encode('Hello'));
      expect(encodePayload('SGVsbG8', PayloadFormat.base64), utf8.encode('Hello'));
      expect(encodePayload('SGVs\n bG8=', PayloadFormat.base64), utf8.encode('Hello'));
      expect(encodePayload('+/8=', PayloadFormat.base64), [0xfb, 0xff]);
      expect(encodePayload('-_8=', PayloadFormat.base64), [0xfb, 0xff]);
      expect(encodePayload('-_8', PayloadFormat.base64), [0xfb, 0xff]);
      expect(encodePayload('', PayloadFormat.base64), isEmpty);
    });

    test('base64 rejects invalid input', () {
      for (final s in ['@@@@', 'SGVsbG8!', 'A', 'SGV=bG8', 'ab=c']) {
        expect(() => encodePayload(s, PayloadFormat.base64), throwsA(isA<PayloadEncodeException>()), reason: s);
      }
    });

    test('exception toString', () {
      expect(const PayloadEncodeException('x').toString(), 'PayloadEncodeException: x');
    });
  });

  group('isValidJson', () {
    test('accepts any JSON value', () {
      for (final s in ['{}', '[1]', '3', '"x"', 'null', 'true', ' {"a": 1} ']) {
        expect(isValidJson(s), isTrue, reason: s);
      }
    });
    test('rejects non-JSON', () {
      for (final s in ['', 'abc', '{a:1}', '{"a":1', "'x'"]) {
        expect(isValidJson(s), isFalse, reason: s);
      }
    });
  });

  group('formatPayload auto', () {
    test('JSON object and array are pretty-printed', () {
      final r = formatPayload(u('{"a":1,"b":[2]}'), PayloadFormat.auto);
      expect(r.shownAs, PayloadFormat.json);
      expect(r.text, '{\n  "a": 1,\n  "b": [\n    2\n  ]\n}');
      expect(formatPayload(u('[1,2]'), PayloadFormat.auto).shownAs, PayloadFormat.json);
    });

    test('plain number, string and text stay text', () {
      for (final s in ['3', '"x"', 'hello', 'a\tb\r\nc', 'héllo 😀']) {
        final r = formatPayload(u(s), PayloadFormat.auto);
        expect(r.shownAs, PayloadFormat.text, reason: s);
        expect(r.text, s);
      }
    });

    test('binary falls back to hex', () {
      final r = formatPayload(b([0x00, 0xff]), PayloadFormat.auto);
      expect(r.shownAs, PayloadFormat.hex);
      expect(r.text, '00 ff');
      expect(formatPayload(b([0x41, 0x01]), PayloadFormat.auto).shownAs, PayloadFormat.hex);
      expect(formatPayload(b([0xc3]), PayloadFormat.auto).shownAs, PayloadFormat.hex);
    });

    test('empty payload is empty text', () {
      final r = formatPayload(Uint8List(0), PayloadFormat.auto);
      expect(r.text, '');
      expect(r.shownAs, PayloadFormat.text);
    });
  });

  group('formatPayload explicit formats', () {
    test('text replaces malformed bytes', () {
      final r = formatPayload(b([0x41, 0xff, 0x42]), PayloadFormat.text);
      expect(r.text, 'A�B');
      expect(r.shownAs, PayloadFormat.text);
    });

    test('json pretty-prints any value, otherwise falls back to text', () {
      final r = formatPayload(u('{"a":1}'), PayloadFormat.json);
      expect(r.text, '{\n  "a": 1\n}');
      expect(r.shownAs, PayloadFormat.json);
      expect(formatPayload(u('3'), PayloadFormat.json).shownAs, PayloadFormat.json);
      final bad = formatPayload(u('not json'), PayloadFormat.json);
      expect(bad.text, 'not json');
      expect(bad.shownAs, PayloadFormat.text);
      expect(formatPayload(Uint8List(0), PayloadFormat.json).shownAs, PayloadFormat.text);
    });

    test('hex is lowercase, space separated', () {
      final r = formatPayload(b([0x48, 0x65, 0x6c, 0x0a, 0xff]), PayloadFormat.hex);
      expect(r.text, '48 65 6c 0a ff');
      expect(r.shownAs, PayloadFormat.hex);
      expect(formatPayload(Uint8List(0), PayloadFormat.hex).text, '');
    });

    test('base64 is padded standard', () {
      final r = formatPayload(u('Hello'), PayloadFormat.base64);
      expect(r.text, 'SGVsbG8=');
      expect(r.shownAs, PayloadFormat.base64);
      expect(formatPayload(b([0xfb, 0xff]), PayloadFormat.base64).text, '+/8=');
    });
  });

  group('formatPayload truncation', () {
    test('payload at the limit is not truncated', () {
      expect(formatPayload(u('abcd'), PayloadFormat.text, maxBytes: 4).text, 'abcd');
    });

    test('text is cut with an ellipsis marker', () {
      final r = formatPayload(u('abcdef'), PayloadFormat.text, maxBytes: 4);
      expect(r.text, 'abcd\n…');
      expect(r.shownAs, PayloadFormat.text);
    });

    test('2-byte character straddling the cut is dropped, not mangled', () {
      // 'aé' + 'b': a=1, é=2,3, b=4. Cut at 2 splits é.
      final r = formatPayload(u('aéb'), PayloadFormat.text, maxBytes: 2);
      expect(r.text, 'a\n…');
      expect(r.text.contains('�'), isFalse);
      // Cut right after é keeps it.
      expect(formatPayload(u('aéb'), PayloadFormat.text, maxBytes: 3).text, 'aé\n…');
    });

    test('emoji straddling the cut at every offset', () {
      final bytes = u('a😀b'); // a, 4 emoji bytes, b
      for (final cut in [2, 3, 4]) {
        final r = formatPayload(bytes, PayloadFormat.text, maxBytes: cut);
        expect(r.text, 'a\n…', reason: 'cut=$cut');
      }
      expect(formatPayload(bytes, PayloadFormat.text, maxBytes: 5).text, 'a😀\n…');
    });

    test('auto keeps a truncated UTF-8 prefix as text, never pretty JSON', () {
      final r = formatPayload(u('{"name":"é"}'), PayloadFormat.auto, maxBytes: 10);
      expect(r.shownAs, PayloadFormat.text);
      expect(r.text, '{"name":"\n…');
      final whole = formatPayload(u('[1,2,3]'), PayloadFormat.auto, maxBytes: 5);
      expect(whole.shownAs, PayloadFormat.text);
      expect(whole.text, '[1,2,\n…');
    });

    test('auto with a split multi-byte char still shows text', () {
      final r = formatPayload(u('aaé'), PayloadFormat.auto, maxBytes: 3);
      expect(r.shownAs, PayloadFormat.text);
      expect(r.text, 'aa\n…');
    });

    test('auto truncated binary shows hex of the first maxBytes', () {
      final r = formatPayload(b([0x00, 0x01, 0x02, 0x03]), PayloadFormat.auto, maxBytes: 2);
      expect(r.shownAs, PayloadFormat.hex);
      expect(r.text, '00 01\n…');
    });

    test('json truncated is shown as text', () {
      final r = formatPayload(u('{"a":1}'), PayloadFormat.json, maxBytes: 4);
      expect(r.shownAs, PayloadFormat.text);
      expect(r.text, '{"a"\n…');
    });

    test('hex and base64 truncate to maxBytes', () {
      expect(formatPayload(b([1, 2, 3]), PayloadFormat.hex, maxBytes: 2).text, '01 02\n…');
      expect(formatPayload(b([1, 2, 3]), PayloadFormat.base64, maxBytes: 2).text, 'AQI=\n…');
    });

    test('default limit is 65536 bytes', () {
      final big = Uint8List(65537)..fillRange(0, 65537, 0x61);
      final r = formatPayload(big, PayloadFormat.text);
      expect(r.text.length, 65536 + 2);
      expect(r.text.endsWith('\n…'), isTrue);
      expect(formatPayload(Uint8List.sublistView(big, 0, 65536), PayloadFormat.text).text.length, 65536);
    });
  });

  test('pretty: false keeps JSON as received', () {
    final r = formatPayload(utf8.encode(' {"a":1,"b":[2]} '), PayloadFormat.auto, pretty: false);
    expect(r.shownAs, PayloadFormat.json);
    expect(r.text, '{"a":1,"b":[2]}');
  });
}
