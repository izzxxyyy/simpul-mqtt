import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/messages/message_export.dart';
import 'package:mqtt_client_app/features/messages/message_repository.dart';

StoredMessage msg(
  String topic,
  List<int> payload, {
  int id = 1,
  int qos = 0,
  bool retain = false,
  bool outgoing = false,
  DateTime? time,
}) =>
    StoredMessage(
      id: id,
      connectionId: 1,
      topic: topic,
      payload: Uint8List.fromList(payload),
      qos: qos,
      retain: retain,
      outgoing: outgoing,
      time: time ?? DateTime.utc(2026, 11, 30, 9, 0, 0, 5),
    );

final at = DateTime.utc(2026, 11, 30, 10, 0, 0, 123);

String csv(List<StoredMessage> m) =>
    exportMessages(m, ExportFormat.csv, connectionName: 'c', exportedAt: at);

void main() {
  test('exportExtension', () {
    expect(exportExtension(ExportFormat.json), 'json');
    expect(exportExtension(ExportFormat.csv), 'csv');
  });

  group('json', () {
    test('structure, direction and encodings', () {
      final out = exportMessages(
        [
          msg('a/b', utf8.encode('héllo'), qos: 1, retain: true),
          msg('c', [0xFF, 0x00, 0xFE], outgoing: true, qos: 2),
        ],
        ExportFormat.json,
        connectionName: 'Broker',
        exportedAt: at,
      );
      expect(out, contains('\n  "connection": "Broker"'));
      final j = jsonDecode(out) as Map<String, dynamic>;
      expect(j['connection'], 'Broker');
      expect(j['exportedAt'], '2026-11-30T10:00:00.123Z');
      expect(j['count'], 2);
      final ms = j['messages'] as List;
      expect(ms[0], {
        'time': '2026-11-30T09:00:00.005Z',
        'direction': 'in',
        'topic': 'a/b',
        'qos': 1,
        'retain': true,
        'payloadEncoding': 'utf8',
        'payload': 'héllo',
      });
      expect(ms[1]['direction'], 'out');
      expect(ms[1]['payloadEncoding'], 'base64');
      expect(base64.decode(ms[1]['payload'] as String), [0xFF, 0x00, 0xFE]);
    });

    test('empty list and local times are normalised to UTC', () {
      final out = exportMessages([], ExportFormat.json, connectionName: 'x', exportedAt: at);
      expect((jsonDecode(out) as Map)['messages'], isEmpty);
      final local = msg('t', [65], time: DateTime.utc(2026, 1, 2, 3, 4, 5, 6).toLocal());
      final j = jsonDecode(exportMessages([local], ExportFormat.json, connectionName: 'x', exportedAt: at));
      expect(j['messages'][0]['time'], '2026-01-02T03:04:05.006Z');
    });

    test('does not apply formula guard', () {
      final j = jsonDecode(exportMessages([msg('=t', utf8.encode('=1'))], ExportFormat.json,
          connectionName: 'x', exportedAt: at));
      expect(j['messages'][0]['topic'], '=t');
      expect(j['messages'][0]['payload'], '=1');
    });
  });

  group('csv', () {
    test('BOM, header, CRLF after every row', () {
      final out = csv([msg('a', utf8.encode('x'), qos: 1, retain: true), msg('b', [], outgoing: true)]);
      expect(out.startsWith('﻿'), isTrue);
      expect(out.substring(1), 'time,direction,topic,qos,retain,payload_encoding,payload\r\n'
          '2026-11-30T09:00:00.005Z,in,a,1,true,utf8,x\r\n'
          '2026-11-30T09:00:00.005Z,out,b,0,false,utf8,\r\n');
    });

    test('quotes comma, quote, newline, CR and surrounding spaces', () {
      String field(String payload) {
        final out = csv([msg('t', utf8.encode(payload))]);
        final row = out.substring(out.indexOf('\r\n') + 2);
        return row.substring('2026-11-30T09:00:00.005Z,in,t,0,false,utf8,'.length, row.length - 2);
      }

      expect(field('a,b'), '"a,b"');
      expect(field('say "hi"'), '"say ""hi"""');
      expect(field('l1\nl2'), '"l1\nl2"');
      expect(field('l1\r\nl2'), '"l1\r\nl2"');
      expect(field(' lead'), '" lead"');
      expect(field('trail '), '"trail "');
      expect(field('plain'), 'plain');
    });

    test('base64 payload for binary', () {
      expect(csv([msg('t', [0xFF, 0xFE])]), contains(',base64,//4=\r\n'));
    });

    test('formula injection guard on topic and payload', () {
      for (final p in ['=1+1', '+1', '-1', '@x', '\tx', '\rx']) {
        final out = csv([msg('t', utf8.encode(p))]);
        expect(out, contains(",utf8,${p.contains('\r') ? '"' : ''}'$p"), reason: p);
      }
      expect(csv([msg('=cmd', utf8.encode('x'))]), contains(",in,'=cmd,"));
      expect(csv([msg('t', utf8.encode('a=b'))]), contains(',utf8,a=b\r\n'));
    });
  });
}
