import 'package:material_ui/material_ui.dart';

class SigacMetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  final Color? color;
  final Color? backgroundColor;

  final bool compact;

  const SigacMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.backgroundColor,
    this.compact = false,
  });

  Widget _buildIcon(Color foreground, Color background) {
    return Container(
      width: compact ? 40 : 56,
      height: compact ? 40 : 56,

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),

      child: Icon(icon, color: foreground, size: compact ? 22 : 28),
    );
  }

  Widget _buildValue(Color foreground) {
    return Text(
      value,
      style: TextStyle(
        color: foreground,
        fontSize: 28,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildLabel(Color foreground) {
    return Text(label, style: TextStyle(color: foreground, fontSize: 14));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final iconForeground = color ?? colors.onPrimaryContainer;
    final iconBackground = backgroundColor ?? colors.primaryContainer;

    final iconWidget = _buildIcon(iconForeground, iconBackground);

    final valueWidget = _buildValue(color ?? colors.primary);

    final labelWidget = _buildLabel(colors.onSurfaceVariant);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(compact ? 14 : 18),

        child: compact
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  iconWidget,
                  const SizedBox(height: 10),
                  valueWidget,
                  const SizedBox(height: 4),
                  labelWidget,
                ],
              )
            : Row(
                children: [
                  iconWidget,
                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        labelWidget,
                        const SizedBox(height: 4),
                        valueWidget,
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
