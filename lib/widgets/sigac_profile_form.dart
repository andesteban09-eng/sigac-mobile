import 'package:material_ui/material_ui.dart';

import '../config/app_colors.dart';
import '../controllers/profile_controller.dart';
import '../models/profile.dart';

class SigacProfileForm extends StatefulWidget {
  final Profile profile;
  final ProfileController controller;
  final String token;
  final Future<void> Function(Profile) onSaved;

  const SigacProfileForm({
    super.key,
    required this.profile,
    required this.controller,
    required this.token,
    required this.onSaved,
  });

  @override
  State<SigacProfileForm> createState() => _SigacProfileFormState();
}

class _SigacProfileFormState extends State<SigacProfileForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _lastNameController;
  late final TextEditingController _documentController;
  late final TextEditingController _phoneController;
  late final TextEditingController _cityController;
  late final TextEditingController _addressController;

  String? _tipoDocumento;

  ProfileController get _controller => widget.controller;

  Profile get _profile => widget.profile;

  @override
  void initState() {
    super.initState();

    final profile = widget.profile;
    final details = profile.details;

    _nameController = TextEditingController(text: profile.user.name);

    _lastNameController = TextEditingController(text: profile.user.lastName);

    _documentController = TextEditingController(
      text: details?.numeroDocumento ?? '',
    );

    _phoneController = TextEditingController(text: details?.telefono ?? '');

    _cityController = TextEditingController(text: details?.ciudad ?? '');

    _addressController = TextEditingController(text: details?.direccion ?? '');

    _tipoDocumento = details?.tipoDocumento;
  }

  @override
  void didUpdateWidget(covariant SigacProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.token != widget.token ||
        !identical(oldWidget.profile, widget.profile)) {
      _sincronizarCampos();
    }
  }

  void _sincronizarCampos() {
    final details = _profile.details;

    _nameController.text = _profile.user.name;
    _lastNameController.text = _profile.user.lastName;

    _documentController.text = details?.numeroDocumento ?? '';

    _phoneController.text = details?.telefono ?? '';

    _cityController.text = details?.ciudad ?? '';

    _addressController.text = details?.direccion ?? '';

    _tipoDocumento = details?.tipoDocumento;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _lastNameController.dispose();
    _documentController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();

    super.dispose();
  }

  String? _validarCampo(String? value, String label, int maxLength) {
    final text = value?.trim() ?? '';

    if (text.isEmpty) {
      return '$label es obligatorio.';
    }

    if (text.length > maxLength) {
      return 'Máximo $maxLength caracteres.';
    }

    return null;
  }

  Future<void> _guardar() async {
    if (!_controller.puedeGuardar) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    FocusScope.of(context).unfocus();

    final token = widget.token;
    final onSaved = widget.onSaved;

    final updated = await _controller.guardar(
      token: token,
      name: _nameController.text,
      lastName: _lastNameController.text,
      telefono: _phoneController.text,
      tipoDocumento: _tipoDocumento,
      numeroDocumento: _documentController.text,
      ciudad: _cityController.text,
      direccion: _addressController.text,
    );

    if (updated == null) {
      return;
    }

    // La sincronización de sesión no debe depender
    // de que el formulario continúe visible.
    await onSaved(updated);

    if (!mounted || widget.token != token) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Información personal actualizada correctamente.'),
      ),
    );
  }

  Widget _campo({
    required TextEditingController controller,
    required String field,
    required String label,
    required IconData icon,
    required int maxLength,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    int maxLines = 1,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,
        enabled: !_controller.isBusy && !_controller.resultadoIncierto,
        readOnly: readOnly,
        keyboardType: keyboardType,
        maxLines: maxLines,
        maxLength: readOnly ? null : maxLength,
        textInputAction: TextInputAction.next,

        style: TextStyle(color: colors.onSurface),

        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(icon, color: colors.onSurfaceVariant),

          suffixIcon: readOnly
              ? Icon(
                  Icons.lock_outline,
                  size: 18,
                  color: colors.onSurfaceVariant,
                )
              : null,

          filled: true,

          fillColor: readOnly ? colors.surfaceContainer : colors.surface,

          counterText: '',
          errorText: _controller.fieldError(field),
        ),

        validator: readOnly
            ? null
            : (value) => _validarCampo(value, label, maxLength),

        onChanged: readOnly
            ? null
            : (_) {
                _controller.limpiarErrorCampo(field);
              },
      ),
    );
  }

  Widget _soloLectura({
    required String label,
    required String value,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,

          prefixIcon: Icon(icon, color: colors.onSurfaceVariant),

          suffixIcon: Icon(
            Icons.lock_outline,
            size: 18,
            color: colors.onSurfaceVariant,
          ),

          filled: true,
          fillColor: colors.surfaceContainer,
        ),

        child: Text(
          value.isEmpty ? 'Sin registrar' : value,

          style: TextStyle(
            color: value.isEmpty ? colors.onSurfaceVariant : colors.onSurface,
          ),
        ),
      ),
    );
  }

  Widget _campoTipoDocumento() {
    final colors = Theme.of(context).colorScheme;
    final types = _controller.documentTypes;

    if (!_profile.puedeEditarDocumento) {
      final value = _profile.details?.tipoDocumento ?? '';

      var label = value;

      for (final type in types) {
        if (type.value == value) {
          label = type.label;
          break;
        }
      }

      return _soloLectura(
        label: 'Tipo de documento',
        value: label,
        icon: Icons.badge_outlined,
      );
    }

    final selected = types.any((type) => type.value == _tipoDocumento)
        ? _tipoDocumento
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DropdownButtonFormField<String>(
        initialValue: selected,
        isExpanded: true,

        dropdownColor: colors.surface,

        style: TextStyle(color: colors.onSurface, fontSize: 16),

        decoration: InputDecoration(
          labelText: 'Tipo de documento',

          prefixIcon: Icon(
            Icons.badge_outlined,
            color: colors.onSurfaceVariant,
          ),

          filled: true,
          fillColor: colors.surface,
          errorText: _controller.fieldError('tipodoc'),
        ),
        items: types.map((type) {
          return DropdownMenuItem<String>(
            value: type.value,
            child: Text(type.label, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged:
            _controller.isBusy || _controller.resultadoIncierto || types.isEmpty
            ? null
            : (value) {
                setState(() {
                  _tipoDocumento = value;
                });

                _controller.limpiarErrorCampo('tipodoc');
              },
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Selecciona un tipo de documento.';
          }

          return null;
        },
      ),
    );
  }

  Widget _errorView() {
    final foreground = AppColors.dangerFor(context);
    final background = AppColors.dangerBackgroundFor(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(Icons.info_outline, color: foreground),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              _controller.error!,
              style: TextStyle(color: foreground),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Información personal',
                style: TextStyle(
                  color: AppColors.headingFor(context),
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                'Mantén actualizados tus datos personales.',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),

              const SizedBox(height: 24),

              if (_controller.error != null) _errorView(),

              _campo(
                controller: _nameController,
                field: 'name',
                label: 'Nombres',
                icon: Icons.person_outline,
                maxLength: 255,
              ),

              _campo(
                controller: _lastNameController,
                field: 'last_name',
                label: 'Apellidos',
                icon: Icons.person_outline,
                maxLength: 255,
              ),

              _soloLectura(
                label: 'Correo electrónico',
                value: _profile.user.email,
                icon: Icons.email_outlined,
              ),

              _campoTipoDocumento(),

              _campo(
                controller: _documentController,
                field: 'numdoc',
                label: 'Número de documento',
                icon: Icons.credit_card_outlined,
                maxLength: 45,
                readOnly: !_profile.puedeEditarDocumento,
              ),

              _campo(
                controller: _phoneController,
                field: 'telefono',
                label: 'Teléfono',
                icon: Icons.phone_outlined,
                maxLength: 20,
                keyboardType: TextInputType.phone,
              ),

              if (_profile.esPaciente) ...[
                _campo(
                  controller: _cityController,
                  field: 'ciudad',
                  label: 'Ciudad',
                  icon: Icons.location_city_outlined,
                  maxLength: 60,
                ),

                _campo(
                  controller: _addressController,
                  field: 'direccion',
                  label: 'Dirección',
                  icon: Icons.location_on_outlined,
                  maxLength: 150,
                  maxLines: 2,
                ),
              ],

              const SizedBox(height: 6),

              FilledButton.icon(
                onPressed: _controller.puedeGuardar ? _guardar : null,
                icon: _controller.isSaving
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _controller.isSaving
                      ? 'Guardando...'
                      : _profile.perfilCompleto
                      ? 'Guardar cambios'
                      : 'Completar perfil',
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
