import 'dart:convert';

enum TopicError { required, wildcard, invalidChar, tooLong, duplicate }

/// MQTT topic filter rules: `+` fills a whole level, `#` fills the last
/// level, no NUL, at most 65535 bytes.
TopicError? validateTopicFilter(String topic) {
  if (topic.isEmpty) return TopicError.required;
  if (topic.contains('\u0000')) return TopicError.invalidChar;
  if (utf8.encode(topic).length > 65535) return TopicError.tooLong;
  final levels = topic.split('/');
  for (var i = 0; i < levels.length; i++) {
    final level = levels[i];
    if (level.contains('#') && (level != '#' || i != levels.length - 1)) {
      return TopicError.wildcard;
    }
    if (level.contains('+') && level != '+') return TopicError.wildcard;
  }
  return null;
}

/// [validateTopicFilter] plus: no two subscriptions of one connection share
/// a topic (topics are case-sensitive).
TopicError? validateSubscriptionTopic(String topic, {required Iterable<String> existingTopics}) {
  final error = validateTopicFilter(topic);
  if (error != null) return error;
  if (existingTopics.contains(topic)) return TopicError.duplicate;
  return null;
}
