import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_config.dart';
import 'package:mqtt_client_app/features/subscriptions/subscription_validator.dart';

void main() {
  group('validateTopicFilter', () {
    test('accepts plain topics and well-placed wildcards', () {
      for (final t in ['a', 'a/b/c', '#', '+', 'a/+/c', 'a/#', '+/+/#', '/leading', 'trailing/', r'$SYS/#']) {
        expect(validateTopicFilter(t), isNull, reason: t);
      }
    });

    test('rejects misplaced wildcards', () {
      for (final t in ['a/#/c', 'a#', 'a/b#', 'a+', 'a/+b/c', '#/a', '++']) {
        expect(validateTopicFilter(t), TopicError.wildcard, reason: t);
      }
    });

    test('rejects empty, NUL and over-long topics', () {
      expect(validateTopicFilter(''), TopicError.required);
      expect(validateTopicFilter('a\u0000b'), TopicError.invalidChar);
      expect(validateTopicFilter('x' * 65536), TopicError.tooLong);
    });
  });

  test('duplicates within a connection are refused, case-sensitively', () {
    expect(validateSubscriptionTopic('a/b', existingTopics: ['a/b']), TopicError.duplicate);
    expect(validateSubscriptionTopic('A/b', existingTopics: ['a/b']), isNull);
  });

  test('next colour skips used ones, then cycles', () {
    expect(nextSubscriptionColor([]), subscriptionPalette[0]);
    expect(nextSubscriptionColor([subscriptionPalette[0]]), subscriptionPalette[1]);
    expect(nextSubscriptionColor(subscriptionPalette), subscriptionPalette[0]);
  });
}
