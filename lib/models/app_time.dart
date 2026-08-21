/// Gün içi bir saati dakika çözünürlüğünde temsil eder (00:00'dan itibaren dakika).
/// DB'de ve karşılaştırmalarda int olarak tutmak, DateTime/TimeOfDay ayrıştırma
/// karmaşasından kaçınmak için tercih edildi.
class AppTime implements Comparable<AppTime> {
  final int minutes;

  const AppTime(this.minutes);

  factory AppTime.hm(int hour, int minute) => AppTime(hour * 60 + minute);

  factory AppTime.parse(String hhmm) {
    final parts = hhmm.split(':');
    return AppTime.hm(int.parse(parts[0]), int.parse(parts[1]));
  }

  int get hour => minutes ~/ 60;
  int get minute => minutes % 60;

  AppTime addMinutes(int delta) => AppTime(minutes + delta);

  bool isBefore(AppTime other) => minutes < other.minutes;
  bool isAfter(AppTime other) => minutes > other.minutes;
  bool isBeforeOrEqual(AppTime other) => minutes <= other.minutes;
  bool isAfterOrEqual(AppTime other) => minutes >= other.minutes;

  String format() =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  @override
  int compareTo(AppTime other) => minutes.compareTo(other.minutes);

  @override
  bool operator ==(Object other) => other is AppTime && other.minutes == minutes;

  @override
  int get hashCode => minutes.hashCode;

  @override
  String toString() => format();
}
