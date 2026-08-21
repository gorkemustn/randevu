import 'package:flutter/material.dart';

import '../../../models/service.dart';
import '../../../theme/app_theme.dart';

class ServiceSelector extends StatelessWidget {
  const ServiceSelector({
    super.key,
    required this.services,
    required this.selected,
    required this.onSelected,
  });

  final List<Service> services;
  final Service? selected;
  final ValueChanged<Service> onSelected;

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return const Center(child: Text('Önce bir hizmet tanımlamalısınız.'));
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.6,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        final isSelected = selected?.id == service.id;
        return Container(
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF3A2C1C) : AppTheme.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? AppTheme.amberSolid : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => onSelected(service),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.content_cut,
                      size: 32,
                      color: isSelected
                          ? AppTheme.amberSolid
                          : AppTheme.textMuted),
                  const SizedBox(height: 8),
                  Text(service.name,
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center),
                  Text('${service.durationMinutes} dk',
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: AppTheme.textMuted)),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
