import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../models/app_time.dart';
import '../../../theme/app_theme.dart';

/// iOS alarm kurma ekranındaki gibi dönen bir tekerlek (wheel) ile saat
/// seçimi. Kaydırma sırasında [onSelected] anlık olarak çağrılır; adımın
/// ilerlemesi ayrı bir "Onayla" aksiyonuyla (üst ekrandaki bottomNavigationBar)
/// tetiklenir — sürekli kayan bir tekerlekte "dokunma = ileri" doğal çalışmaz.
class TimeSelector extends StatefulWidget {
  const TimeSelector({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelected,
    required this.isLoading,
  });

  final List<AppTime> slots;
  final AppTime? selected;
  final ValueChanged<AppTime> onSelected;
  final bool isLoading;

  @override
  State<TimeSelector> createState() => _TimeSelectorState();
}

class _TimeSelectorState extends State<TimeSelector> {
  late FixedExtentScrollController _controller;
  late int _highlightedIndex = _initialIndex;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(initialItem: _initialIndex);
    if (widget.slots.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSelected(widget.slots[_initialIndex]);
      });
    }
  }

  int get _initialIndex {
    if (widget.selected == null) return 0;
    final index = widget.slots.indexOf(widget.selected!);
    return index < 0 ? 0 : index;
  }

  @override
  void didUpdateWidget(covariant TimeSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slots != widget.slots) {
      _controller.dispose();
      _controller = FixedExtentScrollController(initialItem: _initialIndex);
      _highlightedIndex = _initialIndex;
      if (widget.slots.isNotEmpty) {
        widget.onSelected(widget.slots[_initialIndex]);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (widget.slots.isEmpty) {
      return const Center(child: Text('Bu gün için boş saat yok.'));
    }

    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 24),
        Container(
          height: 240,
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppTheme.outline),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                height: 48,
                margin: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  gradient: AppTheme.amberGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              CupertinoPicker(
                backgroundColor: Colors.transparent,
                scrollController: _controller,
                itemExtent: 48,
                diameterRatio: 1.4,
                selectionOverlay: const SizedBox.shrink(),
                onSelectedItemChanged: (index) {
                  setState(() => _highlightedIndex = index);
                  widget.onSelected(widget.slots[index]);
                },
                children: [
                  for (var i = 0; i < widget.slots.length; i++)
                    Center(
                      child: Text(
                        widget.slots[i].format(),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: i == _highlightedIndex
                              ? const Color(0xFF241505)
                              : AppTheme.textMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
