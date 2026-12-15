import 'package:flutter_test/flutter_test.dart';

import 'package:campus_connect/utils/registration_utils.dart';

void main() {
  final now = DateTime(2026, 12, 15, 14, 30);

  bool upcoming(DateTime? eventDate, {String status = 'registered'}) =>
      isUpcomingRegistration(status: status, eventDate: eventDate, now: now);

  test('future event is upcoming', () {
    expect(upcoming(DateTime(2026, 12, 20)), isTrue);
  });

  test('event stays upcoming for the whole of its day', () {
    expect(upcoming(DateTime(2026, 12, 15)), isTrue);
  });

  test('past event is completed', () {
    expect(upcoming(DateTime(2026, 12, 14, 23, 59)), isFalse);
  });

  test('attended event is completed', () {
    expect(upcoming(DateTime(2026, 12, 15), status: 'attended'), isFalse);
  });

  test('event that is no longer published is completed', () {
    expect(upcoming(null), isFalse);
  });
}
