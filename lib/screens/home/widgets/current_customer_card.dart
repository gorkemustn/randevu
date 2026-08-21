import 'package:flutter/material.dart';

import '../../../models/appointment.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/date_utils.dart';
import '../../../widgets/initials_avatar.dart';
import '../../../widgets/section_label.dart';

/// Ana Ekran'daki kaydırılabilir müşteri kuyruğunun tek bir kartı.
class CurrentCustomerCard extends StatelessWidget {
  const CurrentCustomerCard({super.key, this.appointment});

  final Appointment? appointment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (appointment == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.event_available_outlined,
                size: 56, color: AppTheme.textMuted),
            const SizedBox(height: 12),
            Text(
              'Bekleyen randevu yok',
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: AppTheme.textMuted),
            ),
          ],
        ),
      );
    }

    final appt = appointment!;
    final date = parseDateKey(appt.date);
    final isToday = isSameDay(date, DateTime.now());
    final dateLabel =
        isToday ? 'Bugün' : '${trWeekdayShort(date)} · ${trDayMonth(date)}';
    final customerLabel =
        appt.customerName?.isNotEmpty == true ? appt.customerName! : appt.phone;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.outline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SectionLabel(dateLabel == 'Bugün' ? 'Sıradaki Randevu' : dateLabel),
          const SizedBox(height: 10),
          Text(
            appt.startTime.format(),
            style: theme.textTheme.displayLarge,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.surfaceCardHigh,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                InitialsAvatar(label: customerLabel),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        customerLabel,
                        style: theme.textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (appt.customerName?.isNotEmpty == true)
                        Text(
                          appt.phone,
                          style: theme.textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.content_cut,
                          size: 14, color: AppTheme.amberSolid),
                      const SizedBox(width: 4),
                      Text(
                        appt.serviceName,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.amberSolid,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
