import 'package:flutter/material.dart';

import '../../../data/repositories/appointment_repository.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_utils.dart';

class WeekOption {
  final DateTime start;
  final DateTime end;
  const WeekOption(this.start, this.end);
}

List<WeekOption> buildWeekOptions(DateTime today, DateTime maxDate) {
  final firstMonday =
      dateOnly(today).subtract(Duration(days: today.weekday - 1));
  final weeks = <WeekOption>[];
  var cursor = firstMonday;
  while (cursor.isBefore(maxDate) || isSameDay(cursor, maxDate)) {
    final end = cursor.add(const Duration(days: 6));
    weeks.add(WeekOption(cursor, end));
    cursor = cursor.add(const Duration(days: 7));
  }
  return weeks;
}

class WeekSelector extends StatefulWidget {
  const WeekSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<WeekOption> options;
  final WeekOption? selected;
  final ValueChanged<WeekOption> onSelected;

  @override
  State<WeekSelector> createState() => _WeekSelectorState();
}

class _WeekSelectorState extends State<WeekSelector> {
  final _repository = AppointmentRepository();
  final Map<int, int> _counts = {};

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    for (var i = 0; i < widget.options.length; i++) {
      final week = widget.options[i];
      final count = await _repository.countBetween(
        formatDateKey(week.start),
        formatDateKey(week.end),
      );
      if (!mounted) return;
      setState(() => _counts[i] = count);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: widget.options.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final week = widget.options[index];
        final isSelected = widget.selected != null &&
            isSameDay(widget.selected!.start, week.start);
        final isCurrent = index == 0;
        final label = index == 0
            ? 'Bu Hafta'
            : index == 1
                ? 'Gelecek Hafta'
                : '${trDayMonth(week.start)} – ${trDayMonth(week.end)}';
        final count = _counts[index];

        return Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected || isCurrent
                  ? AppTheme.amberSolid
                  : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => widget.onSelected(week),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceCardHigh,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      (index + 1).toString().padLeft(2, '0'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: AppTheme.amberSolid,
                          ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Text(label,
                                style: Theme.of(context).textTheme.titleMedium),
                            if (isCurrent) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  'ŞU AN',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(fontSize: 9),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${trDayMonth(week.start)} – ${trDayMonth(week.end)}'
                          '${count != null ? ' · $count randevu' : ''}',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: AppTheme.textMuted),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
