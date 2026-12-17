import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';

class ModulePlaceholderView extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;

  const ModulePlaceholderView({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),

      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                Icon(icon, size: 72, color: colors.secondary),

                const SizedBox(height: 24),

                Text(
                  title,
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: AppColors.headingFor(context),
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  description,
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
