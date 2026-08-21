import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_time.dart';
import '../../models/service.dart';
import '../../services/availability_service.dart';
import '../../state/appointments_provider.dart';
import '../../state/services_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_label.dart';
import 'widgets/day_selector.dart';
import 'widgets/phone_name_step.dart';
import 'widgets/service_selector.dart';
import 'widgets/time_selector.dart';
import 'widgets/week_selector.dart';

enum _Step { week, day, service, time, contact }

class NewAppointmentScreen extends StatefulWidget {
  const NewAppointmentScreen({super.key, this.initialDate});

  final DateTime? initialDate;

  @override
  State<NewAppointmentScreen> createState() => _NewAppointmentScreenState();
}

class _NewAppointmentScreenState extends State<NewAppointmentScreen> {
  static const _maxDaysAhead = 30;
  final _availabilityService = AvailabilityService();

  late final DateTime _today = dateOnly(DateTime.now());
  late final DateTime _maxDate = _today.add(const Duration(days: _maxDaysAhead));
  late final List<WeekOption> _weekOptions =
      buildWeekOptions(_today, _maxDate);

  _Step _step = _Step.week;
  WeekOption? _selectedWeek;
  DateTime? _selectedDay;
  Service? _selectedService;
  AppTime? _selectedTime;
  String _phone = '';
  String? _name;

  Map<String, bool> _openMap = {};
  bool _loadingOpenMap = false;

  List<AppTime> _slots = [];
  bool _loadingSlots = false;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      final target = dateOnly(widget.initialDate!);
      _selectedWeek = _weekOptions.firstWhere(
        (w) => !target.isBefore(w.start) && !target.isAfter(w.end),
        orElse: () => _weekOptions.first,
      );
      _selectedDay = target;
      _step = _Step.service;
      _loadOpenMapForWeek(_selectedWeek!);
    }
  }

  Future<void> _loadOpenMapForWeek(WeekOption week) async {
    setState(() => _loadingOpenMap = true);
    final map = <String, bool>{};
    for (var i = 0; i < 7; i++) {
      final day = week.start.add(Duration(days: i));
      if (day.isBefore(_today) || day.isAfter(_maxDate)) continue;
      final hours = await _availabilityService.effectiveHoursFor(day);
      map[formatDateKey(day)] = hours.isOpen;
    }
    if (!mounted) return;
    setState(() {
      _openMap = map;
      _loadingOpenMap = false;
    });
  }

  Future<void> _loadSlots() async {
    if (_selectedDay == null) return;
    setState(() {
      _loadingSlots = true;
      _slots = [];
      _selectedTime = null;
    });
    final slots = await context
        .read<AppointmentsProvider>()
        .availableSlotsFor(date: _selectedDay!);
    if (!mounted) return;
    setState(() {
      _slots = slots;
      _loadingSlots = false;
    });
  }

  void _advanceTo(_Step step) => setState(() => _step = step);

  void _onWeekSelected(WeekOption week) {
    setState(() {
      _selectedWeek = week;
      _selectedDay = null;
    });
    _loadOpenMapForWeek(week);
    _advanceTo(_Step.day);
  }

  void _onDaySelected(DateTime day) {
    setState(() => _selectedDay = day);
    _advanceTo(_Step.service);
  }

  Future<void> _onServiceSelected(Service service) async {
    setState(() => _selectedService = service);
    await _loadSlots();
    if (!mounted) return;
    _advanceTo(_Step.time);
  }

  void _goBack() {
    if (_step == _Step.week) {
      Navigator.of(context).pop();
      return;
    }
    _advanceTo(_Step.values[_step.index - 1]);
  }

  Future<void> _save() async {
    if (_selectedDay == null || _selectedService == null || _selectedTime == null) {
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<AppointmentsProvider>().createAppointment(
            phone: _phone.trim(),
            name: _name,
            serviceId: _selectedService!.id!,
            serviceName: _selectedService!.name,
            durationMinutes: _selectedService!.durationMinutes,
            date: _selectedDay!,
            startTime: _selectedTime!,
          );
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Randevu oluşturuldu')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String get _title {
    switch (_step) {
      case _Step.week:
        return 'Hafta Seç';
      case _Step.day:
        return 'Gün Seç';
      case _Step.service:
        return 'Hizmet Seç';
      case _Step.time:
        return 'Saat Seç';
      case _Step.contact:
        return 'Müşteri Bilgisi';
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = context.watch<ServicesProvider>().activeServices;

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Material(
            color: AppTheme.surfaceCardHigh,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _goBack,
              child: const Padding(
                padding: EdgeInsets.all(10),
                child: Icon(Icons.arrow_back, size: 20),
              ),
            ),
          ),
        ),
        title: const SectionLabel('Yeni Randevu'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              _StepDots(current: _step.index, total: _Step.values.length),
              const SizedBox(height: 12),
              Expanded(child: _buildStepBody(services)),
              if (_bottomBarButton case final button?) ...[
                const SizedBox(height: 12),
                button,
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget? get _bottomBarButton {
    if (_step != _Step.time && _step != _Step.contact) return null;

    final canProceed =
        _step == _Step.time ? _selectedTime != null : _phone.trim().isNotEmpty;
    final onPressed = _step == _Step.time
        ? () => _advanceTo(_Step.contact)
        : _save;

    return GradientButton(
      label: _step == _Step.contact ? 'Kaydet' : 'Onayla',
      icon: _step == _Step.contact ? Icons.check : null,
      loading: _saving,
      onPressed: canProceed ? onPressed : null,
    );
  }

  Widget _buildStepBody(List<Service> services) {
    switch (_step) {
      case _Step.week:
        return WeekSelector(
          options: _weekOptions,
          selected: _selectedWeek,
          onSelected: _onWeekSelected,
        );
      case _Step.day:
        if (_loadingOpenMap) {
          return const Center(child: CircularProgressIndicator());
        }
        return DaySelector(
          week: _selectedWeek!,
          today: _today,
          maxDate: _maxDate,
          openMap: _openMap,
          selected: _selectedDay,
          onSelected: _onDaySelected,
        );
      case _Step.service:
        return ServiceSelector(
          services: services,
          selected: _selectedService,
          onSelected: _onServiceSelected,
        );
      case _Step.time:
        return TimeSelector(
          slots: _slots,
          selected: _selectedTime,
          isLoading: _loadingSlots,
          onSelected: (time) => setState(() => _selectedTime = time),
        );
      case _Step.contact:
        return PhoneNameStep(
          phone: _phone,
          name: _name,
          onPhoneChanged: (value) => setState(() => _phone = value),
          onNameChanged: (value) => setState(() => _name = value),
        );
    }
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots({required this.current, required this.total});

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(total, (i) {
        final active = i <= current;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? scheme.primary : scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
