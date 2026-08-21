import 'app_time.dart';

enum AppointmentStatus { scheduled, started, cancelled }

AppointmentStatus _statusFromString(String value) =>
    AppointmentStatus.values.firstWhere((s) => s.name == value);

/// Randevu. [durationMinutes] ve [serviceName] oluşturma anında hizmetten
/// kopyalanır; hizmetin süresi/adı sonradan değişse bile geçmiş randevular
/// etkilenmez.
class Appointment {
  final int? id;
  final String phone;
  final String? customerName;
  final int serviceId;
  final String serviceName;
  final int durationMinutes;

  /// 'yyyy-MM-dd'
  final String date;
  final AppTime startTime;
  final AppointmentStatus status;
  final DateTime createdAt;
  final DateTime? startedAt;
  final int? notificationId;

  const Appointment({
    this.id,
    required this.phone,
    this.customerName,
    required this.serviceId,
    required this.serviceName,
    required this.durationMinutes,
    required this.date,
    required this.startTime,
    this.status = AppointmentStatus.scheduled,
    required this.createdAt,
    this.startedAt,
    this.notificationId,
  });

  AppTime get endTime => startTime.addMinutes(durationMinutes);

  Appointment copyWith({
    int? id,
    String? phone,
    String? customerName,
    int? serviceId,
    String? serviceName,
    int? durationMinutes,
    String? date,
    AppTime? startTime,
    AppointmentStatus? status,
    DateTime? createdAt,
    DateTime? startedAt,
    bool clearStartedAt = false,
    int? notificationId,
    bool clearNotificationId = false,
  }) {
    return Appointment(
      id: id ?? this.id,
      phone: phone ?? this.phone,
      customerName: customerName ?? this.customerName,
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      date: date ?? this.date,
      startTime: startTime ?? this.startTime,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      notificationId:
          clearNotificationId ? null : (notificationId ?? this.notificationId),
    );
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'phone': phone,
        'customer_name': customerName,
        'service_id': serviceId,
        'service_name': serviceName,
        'duration_minutes': durationMinutes,
        'date': date,
        'start_minutes': startTime.minutes,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
        'started_at': startedAt?.toIso8601String(),
        'notification_id': notificationId,
      };

  factory Appointment.fromMap(Map<String, dynamic> map) => Appointment(
        id: map['id'] as int?,
        phone: map['phone'] as String,
        customerName: map['customer_name'] as String?,
        serviceId: map['service_id'] as int,
        serviceName: map['service_name'] as String,
        durationMinutes: map['duration_minutes'] as int,
        date: map['date'] as String,
        startTime: AppTime(map['start_minutes'] as int),
        status: _statusFromString(map['status'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
        startedAt: map['started_at'] != null
            ? DateTime.parse(map['started_at'] as String)
            : null,
        notificationId: map['notification_id'] as int?,
      );
}
