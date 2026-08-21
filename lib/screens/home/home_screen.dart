import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../models/appointment.dart';
import '../../services/contact_launcher_service.dart';
import '../../state/appointments_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/section_label.dart';
import '../new_appointment/new_appointment_screen.dart';
import 'widgets/current_customer_card.dart';
import 'widgets/summary_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _launcher = ContactLauncherService();
  final _pageController = PageController(viewportFraction: 0.86);
  Timer? _undoTimer;
  int _currentIndex = 0;
  int _lastQueueLength = -1;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppointmentsProvider>().refreshQueue();
    });
  }

  @override
  void dispose() {
    _undoTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _onStart(Appointment appointment) async {
    HapticFeedback.mediumImpact();
    final provider = context.read<AppointmentsProvider>();
    await provider.startAppointment(appointment);
    _undoTimer?.cancel();
    _undoTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) provider.clearLastStarted();
    });
  }

  Future<void> _onUndo() async {
    _undoTimer?.cancel();
    HapticFeedback.lightImpact();
    await context.read<AppointmentsProvider>().undoLastStart();
  }

  Future<void> _onCancel(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Randevuyu iptal et'),
        content: Text(
          '${appointment.customerName ?? appointment.phone} — ${appointment.startTime.format()} randevusu iptal edilsin mi?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İptal Et'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await context.read<AppointmentsProvider>().cancelAppointment(appointment);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppointmentsProvider>();
    final queue = provider.queue;
    final showUndo = provider.lastStarted != null;

    if (queue.length != _lastQueueLength) {
      _lastQueueLength = queue.length;
      final safeIndex = queue.isEmpty ? 0 : _currentIndex.clamp(0, queue.length - 1);
      if (safeIndex != _currentIndex) _currentIndex = safeIndex;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients && queue.isNotEmpty) {
          final page = _pageController.page?.round() ?? 0;
          if (page >= queue.length) {
            _pageController.jumpToPage(queue.length - 1);
          }
        }
      });
    }

    final current = queue.isEmpty ? null : queue[_currentIndex.clamp(0, queue.length - 1)];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SectionLabel('Premium Berber'),
                      const SizedBox(height: 4),
                      Text('Merhaba, Usta',
                          style: Theme.of(context).textTheme.headlineSmall),
                    ],
                  ),
                ),
                const SummaryWidget(),
              ],
            ),
            Expanded(
              child: queue.isEmpty
                  ? const CurrentCustomerCard(appointment: null)
                  : PageView.builder(
                      controller: _pageController,
                      itemCount: queue.length,
                      onPageChanged: (index) => setState(() => _currentIndex = index),
                      itemBuilder: (context, index) =>
                          CurrentCustomerCard(appointment: queue[index]),
                    ),
            ),
            if (showUndo) ...[
              TextButton.icon(
                onPressed: _onUndo,
                icon: const Icon(Icons.undo),
                label: const Text('Geri Al'),
              ),
              const SizedBox(height: 8),
            ],
            if (current != null) ...[
              GradientButton(
                label: 'Başla',
                icon: Icons.play_arrow_rounded,
                onPressed: () => _onStart(current),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.surfaceCardHigh,
                        foregroundColor: AppTheme.teal,
                      ),
                      onPressed: () => _launcher.openWhatsApp(current.phone),
                      icon: const Icon(Icons.chat_bubble_outline),
                      label: const Text('WhatsApp'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.surfaceCardHigh,
                        foregroundColor: AppTheme.amberSolid,
                      ),
                      onPressed: () => _launcher.call(current.phone),
                      icon: const Icon(Icons.call_outlined),
                      label: const Text('Ara'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppTheme.danger),
                onPressed: () => _onCancel(current),
                child: const Text('Randevuyu İptal Et'),
              ),
            ],
            const SizedBox(height: 8),
            GradientButton(
              label: 'Yeni Randevu',
              icon: Icons.add,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NewAppointmentScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
