import 'package:material_ui/material_ui.dart';

import '../../widgets/sigac_logo.dart';
import '../../config/app_colors.dart';
import '../../controllers/onboarding_controller.dart';
import '../../models/onboarding_page.dart';

class OnboardingView extends StatefulWidget {
  final OnboardingController controller;
  final Future<void> Function() onCompleted;

  const OnboardingView({
    super.key,
    required this.controller,
    required this.onCompleted,
  });

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  static const List<OnboardingPage> _pages = [
    OnboardingPage(
      title: 'Bienvenido a SIGAC',
      description: 'Tu salud y tus citas, en un solo lugar.',
      icon: Icons.health_and_safety_outlined,
    ),

    OnboardingPage(
      title: 'Agenda tus citas',
      description:
          'Consulta servicios, profesionales y horarios '
          'disponibles de manera sencilla.',
      icon: Icons.calendar_month_outlined,
    ),

    OnboardingPage(
      title: 'Gestiona tus citas',
      description:
          'Consulta, reprograma y cancela tus citas '
          'desde tu dispositivo.',
      icon: Icons.event_available_outlined,
    ),

    OnboardingPage(
      title: 'Tu acceso, protegido',
      description:
          'Utiliza la biometría de tu dispositivo '
          'compatible para acceder de forma segura.',
      icon: Icons.fingerprint,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();

    super.dispose();
  }

  Future<void> _complete() async {
    final completed = await widget.controller.complete();

    if (!mounted || !completed) {
      return;
    }

    await widget.onCompleted();
  }

  Future<void> _nextPage() async {
    final currentPage = widget.controller.currentPage;

    if (currentPage == _pages.length - 1) {
      await _complete();

      return;
    }

    await _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _previousPage() async {
    if (widget.controller.currentPage == 0) {
      return;
    }

    await _pageController.previousPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: colors.surface,

      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,

          builder: (context, child) {
            final currentPage = widget.controller.currentPage;

            final loading = widget.controller.isLoading;

            final isLastPage = currentPage == _pages.length - 1;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),

                  child: Align(
                    alignment: Alignment.centerRight,

                    child: TextButton(
                      onPressed: loading ? null : _complete,

                      child: Text(
                        'Omitir',
                        style: TextStyle(color: colors.primary),
                      ),
                    ),
                  ),
                ),

                const SigacLogo(height: 75),

                const SizedBox(height: 16),

                Expanded(
                  child: PageView.builder(
                    controller: _pageController,

                    physics: loading
                        ? const NeverScrollableScrollPhysics()
                        : const PageScrollPhysics(),

                    itemCount: _pages.length,

                    onPageChanged: widget.controller.setPage,

                    itemBuilder: (context, index) {
                      return _buildPage(_pages[index]);
                    },
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [
                      _buildIndicators(currentPage),

                      const SizedBox(height: 24),

                      if (widget.controller.error != null) ...[
                        Text(
                          widget.controller.error!,

                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.error, fontSize: 14),
                        ),

                        const SizedBox(height: 16),
                      ],

                      FilledButton(
                        onPressed: loading ? null : _nextPage,

                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 52),

                          shape: const StadiumBorder(),
                        ),

                        child: loading
                            ? const SizedBox(
                                width: 22,
                                height: 22,

                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(isLastPage ? 'Comenzar' : 'Siguiente'),
                      ),

                      const SizedBox(height: 8),

                      TextButton(
                        onPressed: loading || currentPage == 0
                            ? null
                            : _previousPage,

                        child: const Text('Anterior'),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingPage page) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 32
                  ? constraints.maxHeight - 32
                  : 0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        page.icon,
                        size: 88,
                        color: colors.onPrimaryContainer,
                      ),
                    ),

                    const SizedBox(height: 40),

                    Text(
                      page.title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.headingFor(context),
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Text(
                      page.description,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIndicators(int currentPage) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (index) {
        final selected = index == currentPage;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: selected ? 26 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: selected ? colors.secondary : colors.outlineVariant,
            borderRadius: BorderRadius.circular(8),
          ),
        );
      }),
    );
  }
}
