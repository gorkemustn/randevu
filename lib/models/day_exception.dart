import 'dart:convert';

import 'app_time.dart';
import 'time_range.dart';

/// Belirli bir tarihe özel, varsayılan haftalık şablonun üzerine geçen
/// tek günlük istisna. Ertesi gün otomatik olarak şablona döner (bu satır
/// DB'de kalıcı değildir, sadece o [date] için var olur).
class DayException {
  final int? id;

  /// 'yyyy-MM-dd'
  final String date;
  final bool closedAllDay;
  final AppTime? overrideOpenTime;
  final AppTime? overrideCloseTime;
  final List<TimeRange> blockedRanges;

  const DayException({
    this.id,
    required this.date,
    this.closedAllDay = false,
    this.overrideOpenTime,
    this.overrideCloseTime,
    this.blockedRanges = const [],
  });

  DayException copyWith({
    bool? closedAllDay,
    AppTime? overrideOpenTime,
    AppTime? overrideCloseTime,
    List<TimeRange>? blockedRanges,
  }) {
    return DayException(
      id: id,
      date: date,
      closedAllDay: closedAllDay ?? this.closedAllDay,
      overrideOpenTime: overrideOpenTime ?? this.overrideOpenTime,
      overrideCloseTime: overrideCloseTime ?? this.overrideCloseTime,
      blockedRanges: blockedRanges ?? this.blockedRanges,
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'date': date,
        'closed_all_day': closedAllDay ? 1 : 0,
        'override_open_minutes': overrideOpenTime?.minutes,
        'override_close_minutes': overrideCloseTime?.minutes,
        'blocked_ranges_json':
            jsonEncode(blockedRanges.map((r) => r.toMap()).toList()),
      };

  factory DayException.fromMap(Map<String, dynamic> map) => DayException(
        id: map['id'] as int?,
        date: map['date'] as String,
        closedAllDay: (map['closed_all_day'] as int) == 1,
        overrideOpenTime: map['override_open_minutes'] != null
            ? AppTime(map['override_open_minutes'] as int)
            : null,
        overrideCloseTime: map['override_close_minutes'] != null
            ? AppTime(map['override_close_minutes'] as int)
            : null,
        blockedRanges: (jsonDecode(map['blocked_ranges_json'] as String) as List)
            .map((e) => TimeRange.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
}
