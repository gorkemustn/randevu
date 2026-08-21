import 'dart:async';

import 'package:flutter/material.dart';

import '../../../data/repositories/customer_repository.dart';
import '../../../theme/app_theme.dart';
import '../../../widgets/section_label.dart';

class PhoneNameStep extends StatefulWidget {
  const PhoneNameStep({
    super.key,
    required this.phone,
    required this.name,
    required this.onPhoneChanged,
    required this.onNameChanged,
  });

  final String phone;
  final String? name;
  final ValueChanged<String> onPhoneChanged;
  final ValueChanged<String?> onNameChanged;

  @override
  State<PhoneNameStep> createState() => _PhoneNameStepState();
}

class _PhoneNameStepState extends State<PhoneNameStep> {
  final _repository = CustomerRepository();
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  Timer? _debounce;
  bool _matched = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = widget.phone;
    _nameController.text = widget.name ?? '';
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _onPhoneEdited(String value) {
    widget.onPhoneChanged(value);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final customer = await _repository.findByPhone(value.trim());
      if (!mounted) return;
      if (customer != null && customer.name != null) {
        _nameController.text = customer.name!;
        widget.onNameChanged(customer.name);
        setState(() => _matched = true);
      } else {
        setState(() => _matched = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionLabel('Telefon Numarası'),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            autofocus: true,
            decoration: InputDecoration(
              hintText: '05xx xxx xx xx',
              suffixIcon: _matched
                  ? const Icon(Icons.check_circle, color: AppTheme.teal)
                  : null,
            ),
            onChanged: _onPhoneEdited,
          ),
          if (_matched)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Kayıtlı müşteri bulundu',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: AppTheme.teal)),
            ),
          const SizedBox(height: 20),
          const SectionLabel('İsim (opsiyonel)'),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: 'Sonradan da eklenebilir',
            ),
            onChanged: (value) =>
                widget.onNameChanged(value.isEmpty ? null : value),
          ),
        ],
      ),
    );
  }
}
