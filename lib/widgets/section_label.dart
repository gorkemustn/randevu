import 'package:flutter/material.dart';

/// Küçük, büyük harfli, izlekli amber etiket — "MÜŞTERİ", "TARIH & SAAT" gibi
/// bölüm başlıkları için.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall,
    );
  }
}
