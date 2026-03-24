import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportUtils {
  SupportUtils._();

  static Future<void> launchWhatsApp(BuildContext context) async {
    const phoneNumber = '+2349039087940'; // Updated company WhatsApp
    const message = 'Hello BRG Prime Support, I need assistance with my account.';
    final url = 'https://wa.me/$phoneNumber?text=${Uri.encodeComponent(message)}';
    
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch WhatsApp. Please make sure it is installed.')),
        );
      }
    }
  }

  static Future<void> launchEmail(BuildContext context) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: 'emmadeyemo5@gmail.com',
      query: encodeQueryParameters(<String, String>{
        'subject': 'Support Request - BRG Prime',
        'body': 'Hello BRG Prime Support Team,\n\nI am contacting you regarding...',
      }),
    );

    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open email app.')),
        );
      }
    }
  }

  static String? encodeQueryParameters(Map<String, String> params) {
    return params.entries
        .map((MapEntry<String, String> e) =>
            '\${Uri.encodeComponent(e.key)}=\${Uri.encodeComponent(e.value)}')
        .join('&');
  }
}
