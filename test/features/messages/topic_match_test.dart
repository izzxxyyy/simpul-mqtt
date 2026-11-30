import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/messages/topic_match.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_validator.dart';

void main() {
  group('topicMatches', () {
    test('exact levels, case-sensitive', () {
      expect(topicMatches('a/b', 'a/b'), isTrue);
      expect(topicMatches('a/b', 'a/c'), isFalse);
      expect(topicMatches('a/b', 'A/b'), isFalse);
      expect(topicMatches('a/b', 'a'), isFalse);
      expect(topicMatches('a', 'a/b'), isFalse);
    });

    test('+ matches exactly one level, including an empty one', () {
      expect(topicMatches('a/+/c', 'a/b/c'), isTrue);
      expect(topicMatches('a/+/c', 'a//c'), isTrue);
      expect(topicMatches('a/+/c', 'a/b/x/c'), isFalse);
      expect(topicMatches('a/+', 'a/b/c'), isFalse);
      expect(topicMatches('a/+', 'a'), isFalse);
      expect(topicMatches('+', 'a'), isTrue);
      expect(topicMatches('+', 'a/b'), isFalse);
      expect(topicMatches('+/+', '/'), isTrue);
    });

    test('# matches the parent and any number of children', () {
      expect(topicMatches('a/#', 'a'), isTrue);
      expect(topicMatches('a/#', 'a/'), isTrue);
      expect(topicMatches('a/#', 'a/b'), isTrue);
      expect(topicMatches('a/#', 'a/b/c'), isTrue);
      expect(topicMatches('a/#', 'b/c'), isFalse);
      expect(topicMatches('a/#', 'ab'), isFalse);
      expect(topicMatches('#', 'a/b/c'), isTrue);
      expect(topicMatches('a/+/#', 'a/b'), isTrue);
      expect(topicMatches('a/+/#', 'a'), isFalse);
    });

    test('empty levels are real levels', () {
      expect(topicMatches('a//b', 'a//b'), isTrue);
      expect(topicMatches('a//b', 'a/b'), isFalse);
      expect(topicMatches('/a', '/a'), isTrue);
      expect(topicMatches('/a', 'a'), isFalse);
      expect(topicMatches('+/a', '/a'), isTrue);
      expect(topicMatches('#', '/a'), isTrue);
      expect(topicMatches('a/', 'a/'), isTrue);
      expect(topicMatches('a/', 'a'), isFalse);
    });

    test(r'leading wildcards never match $-topics', () {
      expect(topicMatches('#', r'$SYS/x'), isFalse);
      expect(topicMatches('+/x', r'$SYS/x'), isFalse);
      expect(topicMatches('+', r'$SYS'), isFalse);
      expect(topicMatches(r'$SYS/#', r'$SYS/x'), isTrue);
      expect(topicMatches(r'$SYS/#', r'$SYS'), isTrue);
      expect(topicMatches(r'$SYS/+', r'$SYS/x'), isTrue);
      expect(topicMatches(r'$SYS/x', r'$SYS/x'), isTrue);
      expect(topicMatches('a/#', r'a/$b'), isTrue);
      expect(topicMatches('a/+', r'a/$b'), isTrue);
    });
  });

  group('validatePublishTopic', () {
    test('accepts plain topics', () {
      for (final t in ['a', 'a/b/c', '/leading', 'trailing/', r'$SYS/x']) {
        expect(validatePublishTopic(t), isNull, reason: t);
      }
    });

    test('rejects empty, wildcards and NUL', () {
      expect(validatePublishTopic(''), TopicError.required);
      for (final t in ['a/+', '#', 'a/#', 'a+b', 'x#']) {
        expect(validatePublishTopic(t), TopicError.wildcard, reason: t);
      }
      expect(validatePublishTopic('a\u0000b'), TopicError.invalidChar);
    });

    test('limits UTF-8 length to 65535 bytes', () {
      expect(validatePublishTopic('a' * 65535), isNull);
      expect(validatePublishTopic('a' * 65536), TopicError.tooLong);
      // 'é' is 2 bytes: 32768 chars = 65536 bytes.
      expect(validatePublishTopic('é' * 32768), TopicError.tooLong);
      expect(validatePublishTopic('é' * 32767), isNull);
    });
  });

  group('filterPrefix', () {
    test('returns the literal part before the first wildcard level', () {
      expect(filterPrefix('a/b/+/c'), 'a/b/');
      expect(filterPrefix('a/#'), 'a/');
      expect(filterPrefix('#'), '');
      expect(filterPrefix('+/x'), '');
      expect(filterPrefix('a/b'), 'a/b');
      expect(filterPrefix('a/+/#'), 'a/');
      expect(filterPrefix(r'$SYS/#'), r'$SYS/');
    });
  });
}
