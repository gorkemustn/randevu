import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/service.dart';
import '../../state/services_provider.dart';
import '../../theme/app_theme.dart';

class ServicesListScreen extends StatelessWidget {
  const ServicesListScreen({super.key});

  Future<void> _openEditor(BuildContext context, {Service? existing}) async {
    final provider = context.read<ServicesProvider>();
    final nameController = TextEditingController(text: existing?.name ?? '');
    final durationController =
        TextEditingController(text: existing?.durationMinutes.toString() ?? '');
    final priceController =
        TextEditingController(text: existing?.price?.toString() ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Yeni Hizmet' : 'Hizmeti Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Hizmet adı'),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: durationController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Süre (dakika)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration:
                  const InputDecoration(labelText: 'Fiyat (opsiyonel)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (result != true) return;
    final name = nameController.text.trim();
    final duration = int.tryParse(durationController.text.trim());
    final price = double.tryParse(priceController.text.trim());
    if (name.isEmpty || duration == null || duration <= 0) return;

    if (existing == null) {
      await provider.create(Service(name: name, durationMinutes: duration, price: price));
    } else {
      await provider.update(existing.copyWith(
        name: name,
        durationMinutes: duration,
        price: price,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ServicesProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: provider.services.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final service = provider.services[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF3A2C1C),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.content_cut,
                            color: AppTheme.amberSolid, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(service.name,
                                style: Theme.of(context).textTheme.titleMedium),
                            Text(
                              '${service.durationMinutes} dk'
                              '${service.price != null ? ' · ${service.price!.toStringAsFixed(0)} TL' : ''}',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      _CircleIconButton(
                        icon: Icons.edit_outlined,
                        color: AppTheme.teal,
                        onPressed: () => _openEditor(context, existing: service),
                      ),
                      const SizedBox(width: 8),
                      _CircleIconButton(
                        icon: Icons.delete_outline,
                        color: AppTheme.danger,
                        onPressed: () => provider.delete(service.id!),
                      ),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.amberSolid,
        foregroundColor: const Color(0xFF241505),
        onPressed: () => _openEditor(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surfaceCardHigh,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}
