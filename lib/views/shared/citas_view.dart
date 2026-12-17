import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/app_colors.dart';
import '../../controllers/auth_controller.dart';
import '../../controllers/citas_list_controller.dart';
import '../../utils/date_formatter.dart';

class CitasView<T> extends StatefulWidget {
  final AuthController authController;
  final CitasListController<T> controller;
  final String rol;

  final Widget Function(BuildContext context, T cita) itemBuilder;

  const CitasView({
    super.key,
    required this.authController,
    required this.controller,
    required this.rol,
    required this.itemBuilder,
  });

  @override
  State<CitasView<T>> createState() => _CitasViewState<T>();
}

class _CitasViewState<T> extends State<CitasView<T>> {
  AuthController get _auth => widget.authController;

  CitasListController<T> get _controller => widget.controller;

  static const _estados = <String, String>{
    '': 'Todos los estados',
    'Pendiente': 'Pendientes',
    'Confirmada': 'Confirmadas',
    'Realizada': 'Realizadas',
    'Cancelada': 'Canceladas',
    'NoAsistio': 'No asistió',
  };

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_cargar());
      }
    });
  }

  Future<void> _ejecutarConsulta(
    Future<void> Function(String token) consulta,
  ) async {
    final token = _auth.accessToken;

    if (token == null || _auth.user?.rol != widget.rol) {
      return;
    }
    await consulta(token);

    if (!mounted || _auth.accessToken != token) {
      return;
    }

    if (_controller.statusCode == 401) {
      await _auth.invalidarSesion(token: token);
    }
  }

  Future<void> _cargar() async {
    if (_controller.isLoading || _controller.isSubmitting) {
      return;
    }

    await _ejecutarConsulta(
      (token) =>
          _controller.cargar(token: token, page: _controller.currentPage),
    );
  }

  Future<void> _cambiarEstado(String? estado) {
    return _ejecutarConsulta(
      (token) => _controller.aplicarFiltros(
        token: token,
        estado: estado == '' ? null : estado,
        desde: _controller.desde,
        hasta: _controller.hasta,
      ),
    );
  }

  Future<void> _seleccionarFechas() async {
    final token = _auth.accessToken;

    final hoy = DateFormatter.hoyColombia();

    final desde = _controller.desde;
    final hasta = _controller.hasta;

    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035, 12, 31),
      currentDate: hoy,
      initialDateRange: desde != null && hasta != null
          ? DateTimeRange(
              start: DateTime.parse(desde),
              end: DateTime.parse(hasta),
            )
          : null,
      helpText: 'Seleccionar rango de fechas',
      cancelText: 'Cancelar',
      saveText: 'Aplicar',
    );

    if (!mounted || rango == null || _auth.accessToken != token) {
      return;
    }

    await _ejecutarConsulta(
      (token) => _controller.aplicarFiltros(
        token: token,
        estado: _controller.estado,
        desde: DateFormatter.fechaIso(rango.start),
        hasta: DateFormatter.fechaIso(rango.end),
      ),
    );
  }

  Future<void> _limpiarFiltros() {
    return _ejecutarConsulta(
      (token) => _controller.limpiarFiltros(token: token),
    );
  }

  Widget _filtros() {
    final bloqueado = _controller.isLoading || _controller.isSubmitting;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filtrar citas',
              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              key: ValueKey(_controller.estado ?? ''),
              initialValue: _controller.estado ?? '',
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Estado'),
              items: _estados.entries.map((entry) {
                return DropdownMenuItem<String>(
                  value: entry.key,
                  child: Text(entry.value),
                );
              }).toList(),
              onChanged: bloqueado ? null : _cambiarEstado,
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: bloqueado ? null : _seleccionarFechas,
                icon: const Icon(Icons.date_range_outlined),
                label: Text(
                  _controller.desde != null && _controller.hasta != null
                      ? '${_controller.desde} — '
                            '${_controller.hasta}'
                      : 'Seleccionar rango de fechas',
                ),
              ),
            ),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: bloqueado ? null : _limpiarFiltros,
                icon: const Icon(Icons.filter_alt_off_outlined),
                label: const Text('Limpiar filtros'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _paginacion() {
    final bloqueado = _controller.isLoading || _controller.isSubmitting;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Página anterior',
          onPressed: bloqueado || !_controller.hasPreviousPage
              ? null
              : () {
                  _ejecutarConsulta(
                    (token) => _controller.anteriorPagina(token: token),
                  );
                },
          icon: const Icon(Icons.chevron_left),
        ),

        Text(
          'Página ${_controller.currentPage} '
          'de ${_controller.lastPage}',
          style: TextStyle(
            color: AppColors.headingFor(context),
            fontWeight: FontWeight.w600,
          ),
        ),

        IconButton(
          tooltip: 'Página siguiente',
          onPressed: bloqueado || !_controller.hasNextPage
              ? null
              : () {
                  _ejecutarConsulta(
                    (token) => _controller.siguientePagina(token: token),
                  );
                },
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }

  Widget _mensaje({
    required IconData icon,
    required String titulo,
    required String descripcion,
    bool permitirReintento = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 42, color: colors.primary),

            const SizedBox(height: 12),

            Text(
              titulo,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.headingFor(context),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              descripcion,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.onSurfaceVariant),
            ),

            if (permitirReintento) ...[
              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _cargar,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_auth, _controller]),
      builder: (context, child) {
        final colors = Theme.of(context).colorScheme;

        if (!_auth.isAuthenticated || _auth.user?.rol != widget.rol) {
          return const SizedBox.shrink();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Mis citas'),
            actions: [
              IconButton(
                tooltip: 'Actualizar citas',
                onPressed: _controller.isLoading || _controller.isSubmitting
                    ? null
                    : _cargar,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          body: SafeArea(
            child: RefreshIndicator(
              onRefresh: _cargar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  _filtros(),

                  const SizedBox(height: 20),

                  if (_controller.isLoading)
                    LinearProgressIndicator(color: colors.secondary)
                  else if (_controller.error != null)
                    _mensaje(
                      icon: Icons.cloud_off_outlined,
                      titulo: 'No fue posible consultar',
                      descripcion: _controller.error!,
                      permitirReintento: true,
                    )
                  else if (_controller.resultado != null) ...[
                    Text(
                      '${_controller.total} citas encontradas',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),

                    const SizedBox(height: 12),

                    if (_controller.citas.isEmpty)
                      _mensaje(
                        icon: Icons.event_available_outlined,
                        titulo: 'Sin citas',
                        descripcion:
                            'No encontramos citas con '
                            'los filtros seleccionados.',
                      )
                    else
                      for (final cita in _controller.citas)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: widget.itemBuilder(context, cita),
                        ),
                    _paginacion(),
                  ] else
                    _mensaje(
                      icon: Icons.event_note_outlined,
                      titulo: 'Consulta tus citas',
                      descripcion:
                          'Actualiza para consultar tus citas registradas.',
                      permitirReintento: true,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
