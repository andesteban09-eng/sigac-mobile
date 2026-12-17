import 'package:material_ui/material_ui.dart';

import '../../controllers/notification_controller.dart';
import '../../models/notificacion.dart';

class NotificacionesView extends StatefulWidget {
  final NotificationController controller;

  const NotificacionesView({super.key, required this.controller});

  @override
  State<NotificacionesView> createState() => _NotificacionesViewState();
}

class _NotificacionesViewState extends State<NotificacionesView> {
  NotificationController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller.abrirHistorial();
      }
    });
  }

  @override
  void dispose() {
    _controller.cerrarHistorial();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final ocupado = _controller.historyLoading || _controller.markingAsRead;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notificaciones'),
            actions: [
              IconButton(
                tooltip: 'Marcar todas como leídas',
                onPressed: ocupado || _controller.noLeidas == 0
                    ? null
                    : _controller.marcarTodasComoLeidas,
                icon: const Icon(Icons.done_all),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                _filtros(ocupado),

                if (ocupado) const LinearProgressIndicator(),

                if (_controller.historyError != null &&
                    _controller.notificaciones.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      'No fue posible actualizar el historial. '
                      'Se muestran las últimas notificaciones consultadas.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),

                if (_controller.readError != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _controller.readError!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),

                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _controller.actualizarHistorial,
                    child: _contenido(),
                  ),
                ),

                if (_controller.lastPage > 1) _paginacion(ocupado),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _filtros(bool ocupado) {
    final cantidad = _controller.noLeidas;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ChoiceChip(
            label: const Text('Todas'),
            selected: !_controller.soloNoLeidas,
            onSelected: ocupado
                ? null
                : (_) {
                    _controller.aplicarFiltro(soloNoLeidas: false);
                  },
          ),
          ChoiceChip(
            label: Text(
              cantidad == null ? 'No leídas' : 'No leídas ($cantidad)',
            ),
            selected: _controller.soloNoLeidas,
            onSelected: ocupado
                ? null
                : (_) {
                    _controller.aplicarFiltro(soloNoLeidas: true);
                  },
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_controller.historyLoading && _controller.notificaciones.isEmpty) {
      return _estadoVacio(
        icon: Icons.notifications_outlined,
        titulo: 'Cargando notificaciones...',
      );
    }

    if (_controller.historyError != null &&
        _controller.notificaciones.isEmpty) {
      return _estadoVacio(
        icon: Icons.cloud_off_outlined,
        titulo: 'No fue posible cargar el historial',
        descripcion: _controller.historyError,
        permitirReintento: true,
      );
    }

    final notificaciones = _controller.notificaciones;

    if (notificaciones.isEmpty) {
      return _estadoVacio(
        icon: Icons.notifications_none_outlined,
        titulo: _controller.soloNoLeidas
            ? 'Estás al día'
            : 'No tienes notificaciones',
        descripcion: _controller.soloNoLeidas
            ? 'No tienes notificaciones pendientes de leer.'
            : 'Las novedades de tus citas aparecerán aquí.',
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: notificaciones.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return _tarjeta(notificaciones[index]);
      },
    );
  }

  Widget _estadoVacio({
    required IconData icon,
    required String titulo,
    String? descripcion,
    bool permitirReintento = false,
  }) {
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(32),
      children: [
        const SizedBox(height: 64),

        Icon(icon, size: 56, color: theme.colorScheme.primary),

        const SizedBox(height: 20),

        Text(
          titulo,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),

        if (descripcion != null) ...[
          const SizedBox(height: 12),
          Text(descripcion, textAlign: TextAlign.center),
        ],

        if (permitirReintento) ...[
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: _controller.actualizarHistorial,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ],
    );
  }

  Widget _paginacion(bool ocupado) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            tooltip: 'Página anterior',
            onPressed: ocupado || !_controller.hasPreviousPage
                ? null
                : _controller.anteriorPagina,
            icon: const Icon(Icons.chevron_left),
          ),

          Flexible(
            child: Text(
              'Página ${_controller.currentPage} '
              'de ${_controller.lastPage}',
              textAlign: TextAlign.center,
            ),
          ),

          IconButton(
            tooltip: 'Página siguiente',
            onPressed: ocupado || !_controller.hasNextPage
                ? null
                : _controller.siguientePagina,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }

  IconData _icono(String tipo) {
    return switch (tipo) {
      'cita_agendada' => Icons.event_available_outlined,
      'cita_reprogramada' => Icons.edit_calendar_outlined,
      'cita_retirada' => Icons.event_busy_outlined,
      'cita_cancelada' => Icons.cancel_outlined,
      'cita_confirmada' => Icons.how_to_reg_outlined,
      'cita_realizada' => Icons.check_circle_outline,
      'cita_no_asistio' => Icons.person_off_outlined,
      'cita_recordatorio' => Icons.schedule,
      _ => Icons.notifications_outlined,
    };
  }

  Widget _tarjeta(Notificacion notificacion) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      color: notificacion.leida
          ? null
          : colors.primaryContainer.withValues(alpha: 0.35),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _controller.markingAsRead
            ? null
            : () => _mostrarDetalle(notificacion),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Icon(_icono(notificacion.tipo)),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notificacion.titulo,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: notificacion.leida
                            ? FontWeight.w500
                            : FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(notificacion.mensaje),

                    const SizedBox(height: 8),

                    Text(
                      _formatearFecha(notificacion.creadaEn),
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),

              if (!notificacion.leida) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.circle,
                  size: 9,
                  color: colors.primary,
                  semanticLabel: 'No leída',
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final bogota = fecha.toUtc().subtract(const Duration(hours: 5));

    String dos(int valor) => valor.toString().padLeft(2, '0');

    return '${dos(bogota.day)}/${dos(bogota.month)}/'
        '${bogota.year} · '
        '${dos(bogota.hour)}:${dos(bogota.minute)}';
  }

  Future<void> _mostrarDetalle(Notificacion notificacion) async {
    final sessionVersion = _controller.sessionVersion;
    if (!notificacion.leida) {
      // La lectura se registra al abrir el detalle.
      // El controlador verifica la sesión y consulta Oracle.
      final lectura = _controller.marcarComoLeida(notificacion.id);

      await lectura;
    }

    if (!mounted || !_controller.esSesionActual(sessionVersion)) {
      return;
    }

    // Si hubo un error o cambio de sesión, no abrir datos
    // que ya no estén disponibles para la cuenta actual.
    if (_controller.readError != null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  notificacion.titulo,
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 12),

                Text(notificacion.mensaje),

                const SizedBox(height: 12),

                Text(_formatearFecha(notificacion.creadaEn)),

                const Divider(height: 32),

                _datosDetalle(notificacion.datos),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cerrar'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _datosDetalle(Map<String, dynamic> datos) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _campo('Servicio', datos['servicio']),
        _campo('Fecha', datos['fecha']),
        _campo('Hora', datos['hora']),
        _campo('Sede', datos['sede']),
        _campo('Estado', datos['estado']),

        if (datos['anterior'] is Map)
          _programacion('Programación anterior', datos['anterior'] as Map),

        if (datos['nueva'] is Map)
          _programacion('Nueva programación', datos['nueva'] as Map),

        _campo(
          'Reprogramaciones restantes',
          datos['reprogramaciones_restantes'],
        ),
      ],
    );
  }

  Widget _programacion(String titulo, Map datos) {
    if (datos.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: Theme.of(context).textTheme.titleSmall),

          const SizedBox(height: 8),

          _campo('Fecha', datos['fecha']),
          _campo('Hora', datos['hora']),
          _campo('Sede', datos['sede']),
        ],
      ),
    );
  }

  Widget _campo(String etiqueta, Object? valor) {
    if (valor == null || valor.toString().isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$etiqueta: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: valor.toString()),
          ],
        ),
      ),
    );
  }
}
