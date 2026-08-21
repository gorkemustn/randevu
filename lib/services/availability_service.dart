import '../data/repositories/appointment_repository.dart';
import '../data/repositories/working_hours_repository.dart';
import '../models/app_time.dart';
import '../models/appointment.dart';
import '../models/day_exception.dart';
import '../models/day_template.dart';
import '../models/time_range.dart';
import '../utils/date_utils.dart';

/// O gün için, varsayılan haftalık şablon + o güne özel istisna birleştirilerek
/// elde edilen efektif çalışma aralığı ve bloklu saatler.
class EffectiveDayHours {
  final bool isOpen;
  final AppTime? openTime;
  final AppTime? closeTime;
  final List<TimeRange> blockedRanges;

  const EffectiveDayHours({
    required this.isOpen,
    this.openTime,
    this.closeTime,
    this.blockedRanges = const [],
  });
}

class AvailabilityService {
  AvailabilityService({
    WorkingHoursRepository? workingHoursRepository,
    AppointmentRepository? appointmentRepository,
  })  : _workingHoursRepository = workingHoursRepository ?? WorkingHoursRepository(),
        _appointmentRepository = appointmentRepository ?? AppointmentRepository();

  final WorkingHoursRepository _workingHoursRepository;
  final AppointmentRepository _appointmentRepository;

  Future<EffectiveDayHours> effectiveHoursFor(DateTime date) async {
    final weekly = await _workingHoursRepository.getWeeklyTemplate();
    final template = weekly[date.weekday];
    final exception =
        await _workingHoursRepository.getException(formatDateKey(date));
    return _combine(template, exception);
  }

  EffectiveDayHours _combine(DayTemplate? template, DayException? exception) {
    if (exception != null && exception.closedAllDay) {
      return const EffectiveDayHours(isOpen: false);
    }
    if (template == null || !template.isOpen) {
      return const EffectiveDayHours(isOpen: false);
    }

    final open = exception?.overrideOpenTime ?? template.openTime;
    final close = exception?.overrideCloseTime ?? template.closeTime;

    final blocked = <TimeRange>[
      if (template.breakStart != null && template.breakEnd != null)
        TimeRange(template.breakStart!, template.breakEnd!),
      ...?exception?.blockedRanges,
    ];

    return EffectiveDayHours(
      isOpen: true,
      openTime: open,
      closeTime: close,
      blockedRanges: blocked,
    );
  }

  /// Verilen tarih için başlangıç saati olarak seçilebilecek zamanları döner.
  /// Berber randevu süresini kendi tecrübesine göre ayarladığından (sohbet,
  /// plansız bakım vb. yüzünden gerçek süre değişebiliyor), hizmet süresi
  /// burada bir blok olarak kullanılmaz — sadece mesai saatleri, mola/gün
  /// istisnası blokları ve zaten dolu olan tam başlangıç dakikaları elenir.
  /// [slotGranularityMinutes] aday başlangıç saatlerinin adımıdır.
  Future<List<AppTime>> getAvailableSlots({
    required DateTime date,
    int slotGranularityMinutes = 5,
  }) async {
    final hours = await effectiveHoursFor(date);
    if (!hours.isOpen || hours.openTime == null || hours.closeTime == null) {
      return const [];
    }

    final appointments = await _appointmentRepository.getForDate(
      formatDateKey(date),
    );
    final takenStarts = <AppTime>{
      for (final appointment in appointments)
        if (appointment.status != AppointmentStatus.cancelled)
          appointment.startTime,
    };

    final slots = <AppTime>[];
    var candidate = hours.openTime!;
    while (candidate.isBefore(hours.closeTime!)) {
      final isBlocked =
          hours.blockedRanges.any((busy) => busy.containsInstant(candidate));
      if (!isBlocked && !takenStarts.contains(candidate)) {
        slots.add(candidate);
      }
      candidate = candidate.addMinutes(slotGranularityMinutes);
    }

    return slots;
  }

  Future<bool> isSlotAvailable({
    required DateTime date,
    required AppTime start,
    int? excludeAppointmentId,
  }) async {
    final hours = await effectiveHoursFor(date);
    if (!hours.isOpen || hours.openTime == null || hours.closeTime == null) {
      return false;
    }
    if (start.isBefore(hours.openTime!) || !start.isBefore(hours.closeTime!)) {
      return false;
    }
    if (hours.blockedRanges.any((busy) => busy.containsInstant(start))) {
      return false;
    }
    final appointments = await _appointmentRepository.getForDate(
      formatDateKey(date),
    );
    for (final appointment in appointments) {
      if (appointment.status == AppointmentStatus.cancelled) continue;
      if (appointment.id == excludeAppointmentId) continue;
      if (appointment.startTime == start) {
        return false;
      }
    }
    return true;
  }
}
