import 'package:material_ui/material_ui.dart';

class SigacLogo extends StatelessWidget {
  final double? height;
  final double? width;

  const SigacLogo({super.key, this.height, this.width});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Image.asset(
      isDark
          ? 'assets/images/logo-SIGAC-DarkMode.png'
          : 'assets/images/logo-SIGAC.png',
      height: height ?? (width == null ? 110 : null),
      width: width,
      fit: BoxFit.contain,
    );
  }
}
