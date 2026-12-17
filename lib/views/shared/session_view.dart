import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../config/app_routes.dart';

import '../../config/app_colors.dart';

import '../../controllers/auth_controller.dart';
import '../../controllers/profile_controller.dart';

import '../../models/profile.dart';

import '../../widgets/sigac_profile_form.dart';

class SessionView extends StatefulWidget {
  final AuthController controller;
  final ProfileController profileController;
  final Future<void> Function() onProfileChanged;

  const SessionView({
    super.key,
    required this.controller,
    required this.profileController,
    required this.onProfileChanged,
  });

  @override
  State<SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  AuthController get _auth => widget.controller;

  ProfileController get _profileController => widget.profileController;

  @override
  void initState() {
    super.initState();
    _profileController.addListener(_onProfileStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cargar());
      }
    });
  }

  Future<void> _cargar() async {
    final token = _auth.accessToken;

    if (token == null) {
      return;
    }

    await _profileController.cargar(token: token);

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_profileController.statusCode == 401) {
      await _auth.invalidarSesion(token: token);

      return;
    }

    final profile = _profileController.profile;

    if (profile != null) {
      _auth.actualizarUsuario(token: token, usuario: profile.user);
    }
  }

  @override
  void dispose() {
    _profileController.removeListener(_onProfileStateChanged);

    super.dispose();
  }

  Widget _encabezado(Profile? profile) {
    final colors = Theme.of(context).colorScheme;
    final user = _auth.user!;

    final initials = [user.name.trim(), user.lastName.trim()]
        .where((value) => value.isNotEmpty)
        .map((value) => value.characters.first.toUpperCase())
        .join();

    final perfilCompleto = profile?.perfilCompleto == true;

    final statusForeground = perfilCompleto
        ? AppColors.successFor(context)
        : AppColors.warningFor(context);

    final statusBackground = perfilCompleto
        ? AppColors.successBackgroundFor(context)
        : AppColors.warningBackgroundFor(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: colors.primaryContainer,

              child: Text(
                initials.isEmpty ? '?' : initials,

                style: TextStyle(
                  color: colors.onPrimaryContainer,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Text(
              user.fullName,
              textAlign: TextAlign.center,

              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              user.rol == 'paciente' ? 'Paciente' : 'Profesional de la salud',

              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            if (profile != null) ...[
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: statusBackground,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Row(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Icon(
                      perfilCompleto
                          ? Icons.check_circle_outline
                          : Icons.warning_amber_outlined,

                      size: 18,
                      color: statusForeground,
                    ),

                    const SizedBox(width: 6),

                    Text(
                      perfilCompleto ? 'Perfil completo' : 'Perfil incompleto',

                      style: TextStyle(
                        color: statusForeground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _errorCard() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              color: AppColors.warningFor(context),
              size: 40,
            ),

            const SizedBox(height: 16),

            Text(
              _profileController.error ?? 'No fue posible consultar tu perfil.',

              textAlign: TextAlign.center,

              style: TextStyle(color: colors.onSurface),
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: _profileController.isBusy ? null : _cargar,
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _profesionalSinPerfil() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          children: [
            Icon(
              Icons.info_outline,
              size: 40,
              color: AppColors.warningFor(context),
            ),

            const SizedBox(height: 16),

            Text(
              'Perfil profesional no disponible',
              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.headingFor(context),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Comunícate con el administrador '
              'para completar tu registro profesional.',

              textAlign: TextAlign.center,

              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seguridad() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Text(
              'Seguridad de la cuenta',

              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: Icon(Icons.fingerprint, color: colors.primary),

              title: const Text('Acceso biométrico'),

              subtitle: Text(
                _auth.biometricEnabled ? 'Activado' : 'Desactivado',

                style: TextStyle(
                  color: _auth.biometricEnabled
                      ? AppColors.successFor(context)
                      : colors.onSurfaceVariant,
                ),
              ),
            ),

            const Divider(),

            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: Icon(Icons.lock_outline, color: colors.primary),

              title: const Text('Cambiar contraseña'),

              subtitle: Text(
                'Actualiza tus credenciales de acceso.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),

              trailing: Icon(
                Icons.chevron_right,
                color: colors.onSurfaceVariant,
              ),

              onTap: widget.controller.isLoading
                  ? null
                  : () {
                      context.push(AppRoutes.passwordChange);
                    },
            ),

            if (_auth.error != null) ...[
              Text(_auth.error!, style: TextStyle(color: colors.error)),

              const SizedBox(height: 12),
            ],

            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: colors.error),

              onPressed: _auth.isLoading || _profileController.isSaving
                  ? null
                  : () async {
                      await _auth.logout();
                    },

              icon: const Icon(Icons.logout),

              label: Text(
                _auth.isLoading ? 'Cerrando sesión...' : 'Cerrar sesión',
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _onProfileStateChanged() {
    final token = _auth.accessToken;

    if (token == null ||
        _profileController.isBusy ||
        _profileController.statusCode != 401) {
      return;
    }

    unawaited(_auth.invalidarSesion(token: token));
  }

  Widget _configuracion() {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,

          children: [
            Text(
              'Preferencias de la aplicación',

              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            ListTile(
              contentPadding: EdgeInsets.zero,

              leading: Icon(Icons.settings_outlined, color: colors.primary),

              title: const Text('Configuración'),

              subtitle: Text(
                'Tema y tamaño de letra',

                style: TextStyle(color: colors.onSurfaceVariant),
              ),

              trailing: Icon(
                Icons.chevron_right,
                color: colors.onSurfaceVariant,
              ),

              onTap: _auth.isLoading || _profileController.isSaving
                  ? null
                  : () {
                      context.push(AppRoutes.settings);
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _profileController]),
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;
        final token = _auth.accessToken;
        if (token == null || _auth.user == null) {
          return const SizedBox.shrink();
        }

        final profile = _profileController.profile;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mi perfil'),
            actions: [
              IconButton(
                tooltip: 'Actualizar información',
                onPressed: _profileController.isBusy ? null : _cargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _cargar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  _encabezado(profile),

                  const SizedBox(height: 16),
                  if (_profileController.isLoading) ...[
                    LinearProgressIndicator(color: colors.secondary),

                    const SizedBox(height: 16),
                  ],

                  if (profile == null && !_profileController.isLoading)
                    _errorCard(),

                  if (profile != null) ...[
                    if (profile.esProfesional && !profile.perfilCompleto)
                      _profesionalSinPerfil()
                    else
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: SigacProfileForm(
                            key: ValueKey(
                              '${profile.user.id}:'
                              '${profile.perfilCompleto}',
                            ),
                            profile: profile,
                            controller: _profileController,
                            token: token,
                            onSaved: (updated) async {
                              final accepted = _auth.actualizarUsuario(
                                token: token,
                                usuario: updated.user,
                              );

                              if (accepted) {
                                await widget.onProfileChanged();
                              }
                            },
                          ),
                        ),
                      ),
                  ],

                  if (_profileController.resultadoIncierto) ...[
                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: _profileController.isBusy ? null : _cargar,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Consultar estado del perfil'),
                    ),
                  ],

                  const SizedBox(height: 16),

                  _configuracion(),

                  const SizedBox(height: 16),

                  _seguridad(),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
