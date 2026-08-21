import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/app_time.dart';
import '../../state/working_hours_provider.dart';
import '../../theme/app_theme.dart';

const _weekdayNames = {
  1: 'Pazartesi',
  2: 'Salı',
  3: 'Çarşamba',
  4: 'Perşembe',
  5: 'Cuma',
  6: 'Cumartesi',
  7: 'Pazar',
};

class WorkingHoursScreen extends StatelessWidget {
  const WorkingHoursScreen({super.key});

  Future<AppTime?> _pickTime(BuildContext context, AppTime initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial.hour, minute: initial.minute),
    );
    if (picked == null) return null;
    return AppTime.hm(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<WorkingHoursProvider>();

    if (provider.isLoading || provider.weeklyTemplate.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemCount: 7,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final weekday = index + 1;
        final day = provider.weeklyTemplate[weekday]!;
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _weekdayNames[weekday]!,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          day.isOpen
                              ? '${day.openTime.format()} — ${day.closeTime.format()}'
                              : 'Kapalı',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: day.isOpen
                                    ? AppTheme.amberSolid
                                    : AppTheme.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: day.isOpen,
                    onChanged: (value) =>
                        provider.updateDay(day.copyWith(isOpen: value)),
                  ),
                ],
              ),
              if (day.isOpen) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    _TimeButton(
                      label: 'Açılış',
                      time: day.openTime,
                      onTap: () async {
                        final picked = await _pickTime(context, day.openTime);
                        if (picked != null) {
                          provider.updateDay(day.copyWith(openTime: picked));
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _TimeButton(
                      label: 'Kapanış',
                      time: day.closeTime,
                      onTap: () async {
                        final picked = await _pickTime(context, day.closeTime);
                        if (picked != null) {
                          provider.updateDay(day.copyWith(closeTime: picked));
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _TimeButton(
                      label: 'Mola başlangıç',
                      time: day.breakStart,
                      onTap: () async {
                        final picked = await _pickTime(
                            context, day.breakStart ?? AppTime.hm(13, 0));
                        if (picked != null) {
                          provider.updateDay(day.copyWith(breakStart: picked));
                        }
                      },
                    ),
                    const SizedBox(width: 10),
                    _TimeButton(
                      label: 'Mola bitiş',
                      time: day.breakEnd,
                      onTap: () async {
                        final picked = await _pickTime(
                            context, day.breakEnd ?? AppTime.hm(14, 0));
                        if (picked != null) {
                          provider.updateDay(day.copyWith(breakEnd: picked));
                        }
                      },
                    ),
                    if (day.breakStart != null)
                      IconButton(
                        icon: const Icon(Icons.close,
                            size: 18, color: AppTheme.textMuted),
                        onPressed: () => provider.updateDay(
                            day.copyWith(clearBreak: true)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _TimeButton extends StatelessWidget {
  const _TimeButton({required this.label, required this.time, required this.onTap});

  final String label;
  final AppTime? time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AppTheme.surfaceCardHigh,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: AppTheme.textMuted)),
                Text(time?.format() ?? '—',
                    style: Theme.of(context).textTheme.titleMedium),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
