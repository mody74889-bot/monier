import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme/app_theme.dart';

/// Minimal footer used across screens. Launches devmaster.online when clicked.
class DevMasterFooter extends StatelessWidget {
  const DevMasterFooter({super.key, this.textColor, this.color});

  final Color? textColor;
  final Color? color;

  Future<void> _launchUrl() async {
    final uri = Uri.parse('https://devmaster.online');
    try {
      if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        debugPrint('Could not launch $uri');
      }
    } catch (e) {
      debugPrint('Error launching url: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final textCol = textColor ?? Colors.white.withValues(alpha: 0.6);
    final accent = color ?? AppColors.gold;

    return InkWell(
      onTap: _launchUrl,
      highlightColor: Colors.transparent,
      splashColor: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          textDirection: TextDirection.ltr,
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'powered by ',
              style: TextStyle(
                color: textCol,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
            Text(
              'devmaster',
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.6,
                fontSize: 13,
                decoration: TextDecoration.underline,
                decorationColor: accent,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '© 2026',
              style: TextStyle(
                color: textCol,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

