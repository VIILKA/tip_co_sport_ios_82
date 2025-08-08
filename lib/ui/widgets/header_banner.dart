import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class HeaderBanner extends StatelessWidget {
  const HeaderBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradients = theme.extension<AppGradients>()!;
    return Container(
      height: 180,
      decoration: BoxDecoration(gradient: gradients.headerGradient),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Text(
              'OFFICIAL STYLE',
              style: TextStyle(color: Colors.white70, letterSpacing: 1.2),
            ),
            SizedBox(height: 8),
            Text(
              'Tip & Co Sport',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
