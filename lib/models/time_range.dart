import 'app_time.dart';

class TimeRange {
  final AppTime start;
  final AppTime end;

  const TimeRange(this.start, this.end);

  bool overlaps(TimeRange other) =>
      start.isBefore(other.end) && other.start.isBefore(end);

  bool containsRange(TimeRange other) =>
      start.isBeforeOrEqual(other.start) && end.isAfterOrEqual(other.end);

  bool containsInstant(AppTime t) =>
      start.isBeforeOrEqual(t) && t.isBefore(end);

  Map<String, dynamic> toMap() => {
        'start': start.minutes,
        'end': end.minutes,
      };

  factory TimeRange.fromMap(Map<String, dynamic> map) => TimeRange(
        AppTime(map['start'] as int),
        AppTime(map['end'] as int),
      );
}
