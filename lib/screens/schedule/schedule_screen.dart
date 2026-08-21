import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_time.dart';
import '../../models/appointment.dart';
import '../../services/availability_service.dart';
import '../../state/appointments_provider.dart';
import '../../theme/app_theme.dart';
import '../../utils/date_utils.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/initials_avatar.dart';
import '../../widgets/section_label.dart';
import '../new_appointment/new_appointment_screen.dart';
import 'widgets/day_exception_sheet.dart';

enum _ViewMode { all, freeOnly }

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _availabilityService = AvailabilityService();
  DateTime _selectedDate = dateOnly(DateTime.now());
  _ViewMode _mode = _ViewMode.all;

  List<AppTime> _freeSlots = [];
  bool _loadingFree = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    await context.read<AppointmentsProvider>().loadForDate(_selectedDate);
    if (_mode == _ViewMode.freeOnly) {
      await _loadFreeSlots();
    }
  }

  Future<void> _loadFreeSlots() async {
    setState(() => _loadingFree = true);
    final slots = await _availabilityService.getAvailableSlots(date: _selectedDate);
    if (!mounted) return;
    setState(() {
      _freeSlots = slots;
      _loadingFree = false;
    });
  }

  void _changeDay(int deltaDays) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: deltaDays));
    });
    _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentsProvider>();

    return Scaffold(
      appBar: AppBar(title: const SectionLabel('Program')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            _DateHeader(
              date: _selectedDate,
              onPrevious: () => _changeDay(-1),
              onNext: () => _changeDay(1),
              onLongPress: () async {
                await showDayExceptionSheet(context, _selectedDate);
                _refresh();
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<_ViewMode>(
              segments: const [
                ButtonSegment(value: _ViewMode.all, label: Text('Tümü')),
                ButtonSegment(
                    value: _ViewMode.freeOnly, label: Text('Boş Saatler')),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() => _mode = selection.first);
                if (_mode == _ViewMode.freeOnly) _loadFreeSlots();
              },
            ),
            Expanded(
              child: _mode == _ViewMode.all
                  ? _AllScheduleList(
                      appointments: provider.selectedDateAppointments,
                      isLoading: provider.isLoading,
                    )
                  : _FreeSlotsList(slots: _freeSlots, isLoading: _loadingFree),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: GradientButton(
                label: 'Yeni Randevu',
                icon: Icons.add,
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => NewAppointmentScreen(initialDate: _selectedDate),
                    ),
                  );
                  _refresh();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateHeader extends StatelessWidget {
  const _DateHeader({
    required this.date,
    required this.onPrevious,
    required this.onNext,
    required this.onLongPress,
  });

  final DateTime date;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final isToday = isSameDay(date, DateTime.now());
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          IconButton(
              icon: const Icon(Icons.chevron_left), onPressed: onPrevious),
          Expanded(
            child: GestureDetector(
              onLongPress: onLongPress,
              child: Column(
                children: [
                  Text(
                    isToday ? 'Bugün' : trWeekdayShort(date),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: AppTheme.textMuted, fontSize: 12),
                  ),
                  Text(
                    trDayMonth(date),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text(
                    'Gün ayarları için basılı tutun',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.chevron_right), onPressed: onNext),
        ],
      ),
    );
  }
}

class _AllScheduleList extends StatelessWidget {
  const _AllScheduleList({required this.appointments, required this.isLoading});

  final List<Appointment> appointments;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (appointments.isEmpty) {
      return Center(
        child: Text('Bu gün için randevu yok.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppTheme.textMuted)),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: appointments.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final appt = appointments[index];
        final isCancelled = appt.status == AppointmentStatus.cancelled;
        final isStarted = appt.status == AppointmentStatus.started;
        final label = appt.customerName?.isNotEmpty == true
            ? appt.customerName!
            : appt.phone;

        return Opacity(
          opacity: isCancelled ? 0.5 : 1,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCard,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(
                    appt.startTime.format(),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                InitialsAvatar(label: label, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      decoration:
                          isCancelled ? TextDecoration.lineThrough : null,
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCardHigh,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    appt.serviceName,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.amberSolid,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (isCancelled)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.cancel_outlined,
                        color: AppTheme.danger, size: 18),
                  )
                else if (isStarted)
                  const Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(Icons.check_circle,
                        color: AppTheme.teal, size: 18),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FreeSlotsList extends StatelessWidget {
  const _FreeSlotsList({required this.slots, required this.isLoading});

  final List<AppTime> slots;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (slots.isEmpty) {
      return Center(
        child: Text('Bu gün için boş saat yok.',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: AppTheme.textMuted)),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: slots
            .map((s) => Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.outline),
                  ),
                  child: Text(s.format(),
                      style: Theme.of(context).textTheme.titleMedium),
                ))
            .toList(),
      ),
    );
  }
}
