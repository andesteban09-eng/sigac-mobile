import 'package:material_ui/material_ui.dart';

import '../../controllers/appearance_controller.dart';

class SettingsView extends StatelessWidget {
  final AppearanceController controller;

  const SettingsView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final theme = Theme.of(context);

        return Scaffold(
          appBar: AppBar(title: const Text('Configuración')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (controller.isBusy) const LinearProgressIndicator(),

                if (controller.error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      controller.error!,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),

                Text('Apariencia', style: theme.textTheme.titleLarge),

                const SizedBox(height: 16),

                _tema(context),

                const SizedBox(height: 16),

                _tamanoLetra(context),

                const SizedBox(height: 24),

                _vistaPrevia(context),

                const SizedBox(height: 16),

                Text(
                  'Las preferencias se guardan automáticamente '
                  'en este dispositivo.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _tema(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.palette_outlined),
              title: const Text('Tema de la aplicación'),
              subtitle: const Text('Personaliza la apariencia de SIGAC.'),
            ),

            const Divider(),

            RadioGroup<ThemeMode>(
              groupValue: controller.themeMode,
              onChanged: (value) {
                if (value != null) {
                  controller.setThemeMode(value);
                }
              },
              child: Column(
                children: [
                  RadioListTile<ThemeMode>(
                    value: ThemeMode.system,
                    enabled: !controller.isBusy,
                    title: const Text('Sistema'),
                    subtitle: const Text('Usar el tema del dispositivo'),
                  ),

                  RadioListTile<ThemeMode>(
                    value: ThemeMode.light,
                    enabled: !controller.isBusy,
                    title: const Text('Claro'),
                  ),

                  RadioListTile<ThemeMode>(
                    value: ThemeMode.dark,
                    enabled: !controller.isBusy,
                    title: const Text('Oscuro'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tamanoLetra(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.format_size),
              title: const Text('Tamaño de letra'),
              subtitle: const Text('Mejora la legibilidad de la aplicación.'),
            ),

            const Divider(),

            RadioGroup<AppFontSize>(
              groupValue: controller.fontSize,
              onChanged: (value) {
                if (value != null) {
                  controller.setFontSize(value);
                }
              },
              child: Column(
                children: [
                  RadioListTile<AppFontSize>(
                    value: AppFontSize.system,
                    enabled: !controller.isBusy,
                    title: const Text('Sistema'),
                  ),

                  RadioListTile<AppFontSize>(
                    value: AppFontSize.large,
                    enabled: !controller.isBusy,
                    title: const Text('Grande'),
                    subtitle: const Text('120 %'),
                  ),

                  RadioListTile<AppFontSize>(
                    value: AppFontSize.extraLarge,
                    enabled: !controller.isBusy,
                    title: const Text('Muy grande'),
                    subtitle: const Text('140 %'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _vistaPrevia(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Vista previa', style: theme.textTheme.labelLarge),

            const SizedBox(height: 16),

            Text('Bienvenido a SIGAC', style: theme.textTheme.titleLarge),

            const SizedBox(height: 8),

            const Text(
              'Consulta tus citas y gestiona '
              'tus servicios de salud.',
            ),

            const SizedBox(height: 16),

            Text('Medicina General', style: theme.textTheme.titleMedium),

            const SizedBox(height: 8),

            const Text('18 de diciembre · 8:00 AM'),
          ],
        ),
      ),
    );
  }
}
