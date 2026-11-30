import 'dart:convert';

import '../subscriptions/subscription_validator.dart';

/// Whether [topic] (a concrete topic name) matches [filter] (may contain + and #), per MQTT 3.1.1 §4.7.
bool topicMatches(String filter, String topic) {
  // Filters starting with a wildcard never match $-topics.
  if (topic.startsWith(r'$') && (filter.startsWith('+') || filter.startsWith('#'))) {
    return false;
  }
  final f = filter.split('/');
  final t = topic.split('/');
  for (var i = 0; i < f.length; i++) {
    final level = f[i];
    if (level == '#') return true;
    if (i >= t.length) return false;
    if (level != '+' && level != t[i]) return false;
  }
  return f.length == t.length;
}

/// Validates a topic to PUBLISH to: required, no wildcards (+ or # anywhere), no NUL, at most 65535 UTF-8 bytes.
/// Returns null when valid. Reuses TopicError from subscription_validator.dart (import it; do not redefine).
TopicError? validatePublishTopic(String topic) {
  if (topic.isEmpty) return TopicError.required;
  if (topic.contains('+') || topic.contains('#')) return TopicError.wildcard;
  if (topic.contains('\u0000')) return TopicError.invalidChar;
  if (utf8.encode(topic).length > 65535) return TopicError.tooLong;
  return null;
}

/// The literal part of [filter] before its first wildcard level, for a cheap SQL `LIKE prefix%` pre-filter.
/// 'a/b/+/c' -> 'a/b/', 'a/#' -> 'a/', '#' -> '', '+/x' -> '', 'a/b' (no wildcard) -> 'a/b'.
String filterPrefix(String filter) {
  final plus = filter.indexOf('+');
  final hash = filter.indexOf('#');
  final idx = plus < 0 ? hash : (hash < 0 ? plus : (plus < hash ? plus : hash));
  return idx < 0 ? filter : filter.substring(0, idx);
}
