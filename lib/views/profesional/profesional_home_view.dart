import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_colors.dart';
import '../../config/app_routes.dart';
import '../../controllers/auth_controller.dart';

class ProfesionalHomeView extends StatelessWidget {
  final AuthController controller;

  const ProfesionalHomeView({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SIGAC')),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,

            children: [
              Text(
                'Hola, ${controller.user?.name ?? ''}',

                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Organiza tu jornada de atención.',
                style: TextStyle(color: AppColors.muted, fontSize: 15),
              ),

              const SizedBox(height: 32),

              FilledButton.icon(
                onPressed: () {
                  context.go(AppRoutes.profesionalAgenda);
                },

                icon: const Icon(Icons.calendar_month),

                label: const Text('Consultar mi agenda'),
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: () {
                  context.go(AppRoutes.profesionalCitas);
                },

                icon: const Icon(Icons.assignment_outlined),

                label: const Text('Consultar mis citas'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
