import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../state/appointments_provider.dart';
import '../../../theme/app_theme.dart';
import '../../summary/summary_detail_screen.dart';

/// Ana ekranın sağ üst köşesindeki pill özet widget'ı ("• Bugün N randevu").
/// Dokununca günlük/haftalık/aylık/yıllık özet ekranını açar. Sayaç
/// [AppointmentsProvider]'daki her randevu işleminden sonra otomatik tazelenir.
class SummaryWidget extends StatelessWidget {
  const SummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final todayCount = context.watch<AppointmentsProvider>().todayCount;
    return Material(
      color: AppTheme.surfaceCardHigh,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const SummaryDetailScreen()),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.circle, size: 8, color: AppTheme.amberSolid),
              const SizedBox(width: 8),
              Text(
                'Bugün $todayCount randevu',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
