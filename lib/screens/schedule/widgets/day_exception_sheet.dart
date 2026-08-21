import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/app_time.dart';
import '../../../models/day_exception.dart';
import '../../../models/time_range.dart';
import '../../../state/working_hours_provider.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_utils.dart';

Future<void> showDayExceptionSheet(BuildContext context, DateTime date) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppTheme.surfaceCard,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => DayExceptionSheet(date: date),
  );
}

class DayExceptionSheet extends StatefulWidget {
  const DayExceptionSheet({super.key, required this.date});

  final DateTime date;

  @override
  State<DayExceptionSheet> createState() => _DayExceptionSheetState();
}

class _DayExceptionSheetState extends State<DayExceptionSheet> {
  DayException? _existing;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final provider = context.read<WorkingHoursProvider>();
    final existing = await provider.exceptionFor(widget.date);
    if (!mounted) return;
    setState(() {
      _existing = existing;
      _loading = false;
    });
  }

  Future<void> _toggleClosedAllDay() async {
    final provider = context.read<WorkingHoursProvider>();
    final current = _existing ?? DayException(date: formatDateKey(widget.date));
    final updated = current.copyWith(closedAllDay: !current.closedAllDay);
    await provider.saveException(updated);
    if (!mounted) return;
    setState(() => _existing = updated);
  }

  Future<void> _shiftOpenLater(int hours) async {
    final provider = context.read<WorkingHoursProvider>();
    final weekly = provider.weeklyTemplate[widget.date.weekday];
    if (weekly == null) return;
    final current = _existing ?? DayException(date: formatDateKey(widget.date));
    final newOpen =
        (current.overrideOpenTime ?? weekly.openTime).addMinutes(hours * 60);
    final updated = current.copyWith(overrideOpenTime: newOpen);
    await provider.saveException(updated);
    if (!mounted) return;
    setState(() => _existing = updated);
  }

  Future<void> _pickBlockRange() async {
    final weekly = context.read<WorkingHoursProvider>().weeklyTemplate[widget.date.weekday];
    if (weekly == null) return;

    final start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 15, minute: 0),
      helpText: 'Blok başlangıcı',
    );
    if (start == null || !mounted) return;
    final end = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: start.hour + 1, minute: start.minute),
      helpText: 'Blok bitişi',
    );
    if (end == null || !mounted) return;

    final range = TimeRange(
      AppTime.hm(start.hour, start.minute),
      AppTime.hm(end.hour, end.minute),
    );
    final provider = context.read<WorkingHoursProvider>();
    final current = _existing ?? DayException(date: formatDateKey(widget.date));
    final updated = current.copyWith(
      blockedRanges: [...current.blockedRanges, range],
    );
    await provider.saveException(updated);
    if (!mounted) return;
    setState(() => _existing = updated);
  }

  Future<void> _clear() async {
    await context.read<WorkingHoursProvider>().clearException(widget.date);
    if (!mounted) return;
    setState(() => _existing = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final closed = _existing?.closedAllDay ?? false;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${trWeekdayShort(widget.date)} ${trDayMonth(widget.date)} — Gün İstisnası',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Bugün kapalı'),
              value: closed,
              onChanged: (_) => _toggleClosedAllDay(),
            ),
            if (!closed) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.schedule, color: AppTheme.amberSolid),
                title: const Text('1 saat geç aç'),
                onTap: () => _shiftOpenLater(1),
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.block, color: AppTheme.danger),
                title: const Text('Bir saat aralığını blokla'),
                onTap: _pickBlockRange,
              ),
              if (_existing != null && _existing!.blockedRanges.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Wrap(
                    spacing: 8,
                    children: _existing!.blockedRanges
                        .map((r) => Chip(
                              label: Text(
                                  '${r.start.format()}–${r.end.format()}'),
                            ))
                        .toList(),
                  ),
                ),
            ],
            if (_existing != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TextButton(
                  onPressed: _clear,
                  child: const Text('İstisnayı Temizle'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
