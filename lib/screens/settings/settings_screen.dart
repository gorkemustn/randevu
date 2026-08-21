import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/section_label.dart';
import '../services_admin/services_list_screen.dart';
import '../working_hours/working_hours_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: const SectionLabel('Yönetim')),
        body: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ayarlar', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceCard,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    gradient: AppTheme.amberGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: const Color(0xFF241505),
                  unselectedLabelColor: AppTheme.textMuted,
                  labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                  tabs: const [
                    Tab(text: 'Hizmetler'),
                    Tab(text: 'Mesai Saatleri'),
                  ],
                ),
              ),
              const Expanded(
                child: TabBarView(
                  children: [
                    ServicesListScreen(),
                    WorkingHoursScreen(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
