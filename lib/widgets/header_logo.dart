import 'package:flutter/material.dart';

class HeaderLogo extends StatelessWidget {
  final double height;
  const HeaderLogo({super.key, this.height = 24});

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).appBarTheme.titleTextStyle;
    final color = titleStyle?.color ?? Colors.green;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/logo_text.png', 
          height: height, 
          color: color, 
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Image.asset(
          'assets/images/logo_barbel.png', 
          height: height + 4, 
          color: color, 
          fit: BoxFit.contain,
        ),
      ],
    );
  }
}
