import 'dart:convert';

import 'message_repository.dart';

enum ExportFormat { json, csv }

/// File extension without dot: 'json' or 'csv'.
String exportExtension(ExportFormat format) => switch (format) {
      ExportFormat.json => 'json',
      ExportFormat.csv => 'csv',
    };

/// Serializes [messages] (oldest first, as given) for a history export.
///
/// CSV only: text fields (topic and UTF-8 payloads) that start with `=`, `+`,
/// `-`, `@`, TAB or CR are prefixed with a single quote (`'`) so spreadsheet
/// apps don't evaluate them as formulas. JSON output is never altered this
/// way. Base64 payloads are left untouched so they stay decodable.
String exportMessages(
  List<StoredMessage> messages,
  ExportFormat format, {
  required String connectionName,
  DateTime? exportedAt,
}) {
  final at = exportedAt ?? DateTime.now();
  return switch (format) {
    ExportFormat.json => _toJson(messages, connectionName, at),
    ExportFormat.csv => _toCsv(messages),
  };
}

String _iso(DateTime t) =>
    DateTime.fromMillisecondsSinceEpoch(t.millisecondsSinceEpoch, isUtc: true)
        .toIso8601String();

/// (encoding, text) for a payload: strict UTF-8 else base64.
(String, String) _encodePayload(List<int> bytes) {
  try {
    return ('utf8', const Utf8Decoder(allowMalformed: false).convert(bytes));
  } on FormatException {
    return ('base64', base64.encode(bytes));
  }
}

String _toJson(List<StoredMessage> messages, String name, DateTime at) {
  final list = <Map<String, Object?>>[];
  for (final m in messages) {
    final (enc, text) = _encodePayload(m.payload);
    list.add({
      'time': _iso(m.time),
      'direction': m.outgoing ? 'out' : 'in',
      'topic': m.topic,
      'qos': m.qos,
      'retain': m.retain,
      'payloadEncoding': enc,
      'payload': text,
    });
  }
  return const JsonEncoder.withIndent('  ').convert({
    'connection': name,
    'exportedAt': _iso(at),
    'count': messages.length,
    'messages': list,
  });
}

const _bom = '﻿';

String _toCsv(List<StoredMessage> messages) {
  final b = StringBuffer(_bom)
    ..write('time,direction,topic,qos,retain,payload_encoding,payload\r\n');
  for (final m in messages) {
    final (enc, text) = _encodePayload(m.payload);
    b
      ..write([
        _iso(m.time),
        m.outgoing ? 'out' : 'in',
        _csvField(_defuse(m.topic)),
        m.qos.toString(),
        m.retain ? 'true' : 'false',
        enc,
        _csvField(enc == 'utf8' ? _defuse(text) : text),
      ].join(','))
      ..write('\r\n');
  }
  return b.toString();
}

String _defuse(String s) {
  if (s.isEmpty) return s;
  const risky = {'=', '+', '-', '@', '\t', '\r'};
  return risky.contains(s[0]) ? "'$s" : s;
}

String _csvField(String s) {
  final needs = s.contains(',') ||
      s.contains('"') ||
      s.contains('\r') ||
      s.contains('\n') ||
      s.startsWith(' ') ||
      s.endsWith(' ');
  return needs ? '"${s.replaceAll('"', '""')}"' : s;
}
