import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';
import '../../../utils/date_utils.dart';
import 'week_selector.dart';

class DaySelector extends StatelessWidget {
  const DaySelector({
    super.key,
    required this.week,
    required this.today,
    required this.maxDate,
    required this.openMap,
    required this.selected,
    required this.onSelected,
  });

  final WeekOption week;
  final DateTime today;
  final DateTime maxDate;

  /// formatDateKey(date) -> o gün açık mı (mesai şablonu + istisna sonucu).
  final Map<String, bool> openMap;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final days = List.generate(7, (i) => week.start.add(Duration(days: i)));
    return GridView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.3,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final key = formatDateKey(day);
        final isPast = day.isBefore(dateOnly(today));
        final isBeyondMax = day.isAfter(maxDate);
        final isClosed = openMap[key] == false;
        final isDisabled = isPast || isBeyondMax || isClosed;
        final isSelected = selected != null && isSameDay(selected!, day);

        return Container(
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFF3A2C1C)
                : AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.amberSolid : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: isDisabled ? null : () => onSelected(day),
            child: Opacity(
              opacity: isDisabled ? 0.35 : 1,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(trWeekdayShort(day),
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(color: AppTheme.textMuted)),
                    const SizedBox(height: 4),
                    Text(
                      '${day.day}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (isClosed && !isPast && !isBeyondMax)
                      Text('Kapalı',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: AppTheme.textMuted)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
