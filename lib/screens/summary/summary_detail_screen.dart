import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/appointments_provider.dart';
import '../../utils/date_utils.dart';

enum _Period { day, week, month, year }

class SummaryDetailScreen extends StatefulWidget {
  const SummaryDetailScreen({super.key});

  @override
  State<SummaryDetailScreen> createState() => _SummaryDetailScreenState();
}

class _SummaryDetailScreenState extends State<SummaryDetailScreen> {
  _Period _period = _Period.day;
  DateTime _anchor = dateOnly(DateTime.now());
  int? _count;

  @override
  void initState() {
    super.initState();
    _load();
  }

  (DateTime, DateTime) get _range {
    switch (_period) {
      case _Period.day:
        return (_anchor, _anchor);
      case _Period.week:
        return (startOfWeek(_anchor), endOfWeek(_anchor));
      case _Period.month:
        return (startOfMonth(_anchor), endOfMonth(_anchor));
      case _Period.year:
        return (startOfYear(_anchor), endOfYear(_anchor));
    }
  }

  String get _rangeLabel {
    final (start, end) = _range;
    switch (_period) {
      case _Period.day:
        return isSameDay(start, DateTime.now())
            ? 'Bugün'
            : '${trWeekdayShort(start)} ${trDayMonth(start)}';
      case _Period.week:
        return '${trDayMonth(start)} – ${trDayMonth(end)}';
      case _Period.month:
        return '${_monthName(start.month)} ${start.year}';
      case _Period.year:
        return '${start.year}';
    }
  }

  static const _months = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
  ];
  String _monthName(int month) => _months[month - 1];

  Future<void> _load() async {
    final (start, end) = _range;
    final count = await context.read<AppointmentsProvider>().countBetween(start, end);
    if (!mounted) return;
    setState(() => _count = count);
  }

  void _shift(int direction) {
    setState(() {
      switch (_period) {
        case _Period.day:
          _anchor = _anchor.add(Duration(days: direction));
          break;
        case _Period.week:
          _anchor = _anchor.add(Duration(days: 7 * direction));
          break;
        case _Period.month:
          _anchor = DateTime(_anchor.year, _anchor.month + direction, 1);
          break;
        case _Period.year:
          _anchor = DateTime(_anchor.year + direction, _anchor.month, 1);
          break;
      }
    });
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Özet')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            SegmentedButton<_Period>(
              segments: const [
                ButtonSegment(value: _Period.day, label: Text('Gün')),
                ButtonSegment(value: _Period.week, label: Text('Hafta')),
                ButtonSegment(value: _Period.month, label: Text('Ay')),
                ButtonSegment(value: _Period.year, label: Text('Yıl')),
              ],
              selected: {_period},
              onSelectionChanged: (selection) {
                setState(() => _period = selection.first);
                _load();
              },
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _shift(-1),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(_rangeLabel,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      Text(
                        _count?.toString() ?? '—',
                        style: Theme.of(context).textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      Text('randevu',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _shift(1),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
