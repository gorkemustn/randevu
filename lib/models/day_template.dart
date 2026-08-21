import 'app_time.dart';

/// Bir haftanın tek bir günü için varsayılan mesai şablonu.
/// [weekday]: DateTime.weekday ile aynı (Pazartesi=1 ... Pazar=7).
class DayTemplate {
  final int weekday;
  final bool isOpen;
  final AppTime openTime;
  final AppTime closeTime;
  final AppTime? breakStart;
  final AppTime? breakEnd;

  const DayTemplate({
    required this.weekday,
    required this.isOpen,
    required this.openTime,
    required this.closeTime,
    this.breakStart,
    this.breakEnd,
  });

  DayTemplate copyWith({
    bool? isOpen,
    AppTime? openTime,
    AppTime? closeTime,
    AppTime? breakStart,
    AppTime? breakEnd,
    bool clearBreak = false,
  }) {
    return DayTemplate(
      weekday: weekday,
      isOpen: isOpen ?? this.isOpen,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      breakStart: clearBreak ? null : (breakStart ?? this.breakStart),
      breakEnd: clearBreak ? null : (breakEnd ?? this.breakEnd),
    );
  }

  Map<String, dynamic> toMap() => {
        'weekday': weekday,
        'is_open': isOpen ? 1 : 0,
        'open_minutes': openTime.minutes,
        'close_minutes': closeTime.minutes,
        'break_start_minutes': breakStart?.minutes,
        'break_end_minutes': breakEnd?.minutes,
      };

  factory DayTemplate.fromMap(Map<String, dynamic> map) => DayTemplate(
        weekday: map['weekday'] as int,
        isOpen: (map['is_open'] as int) == 1,
        openTime: AppTime(map['open_minutes'] as int),
        closeTime: AppTime(map['close_minutes'] as int),
        breakStart: map['break_start_minutes'] != null
            ? AppTime(map['break_start_minutes'] as int)
            : null,
        breakEnd: map['break_end_minutes'] != null
            ? AppTime(map['break_end_minutes'] as int)
            : null,
      );

  static DayTemplate defaultFor(int weekday) {
    final isSunday = weekday == DateTime.sunday;
    return DayTemplate(
      weekday: weekday,
      isOpen: !isSunday,
      openTime: AppTime.hm(9, 0),
      closeTime: AppTime.hm(19, 0),
      breakStart: AppTime.hm(13, 0),
      breakEnd: AppTime.hm(14, 0),
    );
  }
}
