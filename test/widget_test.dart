import 'package:flutter_test/flutter_test.dart';
import 'package:randevu/models/app_time.dart';
import 'package:randevu/models/time_range.dart';

void main() {
  group('AppTime', () {
    test('formats hour and minute with leading zeros', () {
      expect(AppTime.hm(9, 5).format(), '09:05');
      expect(AppTime.hm(19, 0).format(), '19:00');
    });

    test('parses HH:mm strings', () {
      expect(AppTime.parse('13:45'), AppTime.hm(13, 45));
    });

    test('addMinutes shifts correctly across the hour boundary', () {
      expect(AppTime.hm(9, 50).addMinutes(20), AppTime.hm(10, 10));
    });

    test('compares chronologically', () {
      expect(AppTime.hm(9, 0).isBefore(AppTime.hm(9, 30)), isTrue);
      expect(AppTime.hm(9, 30).isAfter(AppTime.hm(9, 0)), isTrue);
    });
  });

  group('TimeRange', () {
    test('detects overlapping ranges', () {
      final a = TimeRange(AppTime.hm(9, 0), AppTime.hm(9, 30));
      final b = TimeRange(AppTime.hm(9, 20), AppTime.hm(10, 0));
      expect(a.overlaps(b), isTrue);
    });

    test('detects non-overlapping adjacent ranges', () {
      final a = TimeRange(AppTime.hm(9, 0), AppTime.hm(9, 30));
      final b = TimeRange(AppTime.hm(9, 30), AppTime.hm(10, 0));
      expect(a.overlaps(b), isFalse);
    });

    test('containsRange for a fully enclosed slot', () {
      final workingHours = TimeRange(AppTime.hm(9, 0), AppTime.hm(19, 0));
      final slot = TimeRange(AppTime.hm(10, 0), AppTime.hm(10, 20));
      expect(workingHours.containsRange(slot), isTrue);
    });
  });
}
