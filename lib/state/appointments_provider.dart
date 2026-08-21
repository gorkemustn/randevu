import 'package:flutter/foundation.dart';

import '../data/repositories/appointment_repository.dart';
import '../data/repositories/customer_repository.dart';
import '../models/app_time.dart';
import '../models/appointment.dart';
import '../models/customer.dart';
import '../services/availability_service.dart';
import '../services/notification_service.dart';
import '../utils/date_utils.dart';

class AppointmentsProvider extends ChangeNotifier {
  AppointmentsProvider({
    AppointmentRepository? appointmentRepository,
    CustomerRepository? customerRepository,
    AvailabilityService? availabilityService,
    NotificationService? notificationService,
  })  : _appointmentRepository = appointmentRepository ?? AppointmentRepository(),
        _customerRepository = customerRepository ?? CustomerRepository(),
        _availabilityService = availabilityService ?? AvailabilityService(),
        _notificationService = notificationService ?? NotificationService.instance;

  final AppointmentRepository _appointmentRepository;
  final CustomerRepository _customerRepository;
  final AvailabilityService _availabilityService;
  final NotificationService _notificationService;

  /// Ana Ekran'da sağa/sola kaydırılan müşteri kuyruğu — kronolojik sırada,
  /// henüz başlamamış/iptal edilmemiş randevular.
  List<Appointment> queue = [];

  /// Sağ üst özet widget'ının okuduğu, her işlemden sonra tazelenen sayaç.
  int todayCount = 0;

  /// Az önce "Start" ile başlatılan randevu — 4 saniyelik Geri Al penceresi
  /// için tutulur. Randevu iptali değildir, sadece yanlış basmayı telafi eder.
  Appointment? lastStarted;

  bool isLoading = false;

  List<Appointment> selectedDateAppointments = [];
  DateTime? selectedDate;

  Future<void> refreshQueue() async {
    final now = DateTime.now();
    final today = dateOnly(now);
    final results = await Future.wait([
      _appointmentRepository.getUpcomingScheduled(now),
      _appointmentRepository.countBetween(
        formatDateKey(today),
        formatDateKey(today),
      ),
    ]);
    queue = results[0] as List<Appointment>;
    todayCount = results[1] as int;
    notifyListeners();
  }

  Future<void> loadForDate(DateTime date) async {
    isLoading = true;
    selectedDate = date;
    notifyListeners();
    selectedDateAppointments =
        await _appointmentRepository.getForDate(formatDateKey(date));
    isLoading = false;
    notifyListeners();
  }

  Future<void> _refreshSelectedDateIfLoaded(String date) async {
    if (selectedDate != null && formatDateKey(selectedDate!) == date) {
      selectedDateAppointments = await _appointmentRepository.getForDate(date);
      notifyListeners();
    }
  }

  Future<Appointment> createAppointment({
    required String phone,
    String? name,
    required int serviceId,
    required String serviceName,
    required int durationMinutes,
    required DateTime date,
    required AppTime startTime,
  }) async {
    await _customerRepository.upsert(Customer(phone: phone, name: name));

    var appointment = Appointment(
      phone: phone,
      customerName: name,
      serviceId: serviceId,
      serviceName: serviceName,
      durationMinutes: durationMinutes,
      date: formatDateKey(date),
      startTime: startTime,
      createdAt: DateTime.now(),
    );
    appointment = await _appointmentRepository.create(appointment);

    await _notificationService.scheduleAppointmentReminder(
      appointmentId: appointment.id!,
      date: date,
      startTime: startTime,
      customerLabel: name?.isNotEmpty == true ? name! : phone,
    );
    appointment = appointment.copyWith(notificationId: appointment.id);
    await _appointmentRepository.update(appointment);

    await refreshQueue();
    await _refreshSelectedDateIfLoaded(appointment.date);
    return appointment;
  }

  Future<void> startAppointment(Appointment appointment) async {
    final updated = appointment.copyWith(
      status: AppointmentStatus.started,
      startedAt: DateTime.now(),
    );
    await _appointmentRepository.update(updated);
    lastStarted = updated;
    await refreshQueue();
    await _refreshSelectedDateIfLoaded(updated.date);
  }

  /// 4 saniyelik pencere içinde "Geri Al" — Start'ı geri alır, randevu iptal
  /// edilmez, yeniden bekleme sırasına döner.
  Future<void> undoLastStart() async {
    final started = lastStarted;
    if (started == null) return;
    final reverted = started.copyWith(
      status: AppointmentStatus.scheduled,
      clearStartedAt: true,
    );
    await _appointmentRepository.update(reverted);
    lastStarted = null;
    await refreshQueue();
    await _refreshSelectedDateIfLoaded(reverted.date);
  }

  void clearLastStarted() {
    lastStarted = null;
    notifyListeners();
  }

  Future<void> cancelAppointment(Appointment appointment) async {
    final cancelled = appointment.copyWith(status: AppointmentStatus.cancelled);
    await _appointmentRepository.update(cancelled);
    if (appointment.notificationId != null) {
      await _notificationService.cancelReminder(appointment.notificationId!);
    }
    if (lastStarted?.id == appointment.id) {
      lastStarted = null;
    }
    await refreshQueue();
    await _refreshSelectedDateIfLoaded(cancelled.date);
  }

  Future<List<AppTime>> availableSlotsFor({required DateTime date}) {
    return _availabilityService.getAvailableSlots(date: date);
  }

  Future<int> countBetween(DateTime start, DateTime end) {
    return _appointmentRepository.countBetween(
      formatDateKey(start),
      formatDateKey(end),
    );
  }
}
