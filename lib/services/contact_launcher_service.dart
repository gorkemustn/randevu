import 'package:url_launcher/url_launcher.dart';

class ContactLauncherService {
  String _digitsOnly(String phone) => phone.replaceAll(RegExp(r'[^0-9+]'), '');

  Future<void> openWhatsApp(String phone) async {
    final number = _digitsOnly(phone).replaceAll('+', '');
    final uri = Uri.parse('https://wa.me/$number');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> call(String phone) async {
    final uri = Uri(scheme: 'tel', path: _digitsOnly(phone));
    await launchUrl(uri);
  }
}
