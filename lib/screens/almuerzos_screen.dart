import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/almuerzo.dart';
import '../services/almuerzo_service.dart';
import '../services/api_exceptions.dart';
import '../services/auth_service.dart';
import '../services/token_storage_service.dart';
import '../widgets/almuerzo_card.dart';
import '../widgets/estado_vacio_view.dart';
import '../widgets/resumen_dia_card.dart';
import 'almuerzo_detail_screen.dart';
import 'almuerzo_form_screen.dart';
import 'login_screen.dart';

enum FiltroPedidos { todos, pendientes, entregados }

/// Pantalla principal Mis pedidos con resumen del dia, buscador, filtros y CRUD.
class AlmuerzosScreen extends StatefulWidget {
  final TokenStorageService tokenStorage;
  final AuthService authService;

  const AlmuerzosScreen({
    super.key,
    required this.tokenStorage,
    required this.authService,
  });

  @override
  State<AlmuerzosScreen> createState() => _AlmuerzosScreenState();
}

class _AlmuerzosScreenState extends State<AlmuerzosScreen> {
  late final AlmuerzoService _almuerzoService;
  final TextEditingController _searchController = TextEditingController();

  List<Almuerzo> _pedidos = [];
  FiltroPedidos _filtro = FiltroPedidos.todos;
  String _query = '';
  String _nombreUsuario = '';
  bool _isLoading = true;
  bool _isActionLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _almuerzoService = AlmuerzoService(tokenStorage: widget.tokenStorage);
    _cargarUsuarioYDatos();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _cargarUsuarioYDatos() async {
    final nombre = await widget.tokenStorage.getNombre();
    if (mounted && nombre != null && nombre.isNotEmpty) {
      setState(() => _nombreUsuario = nombre);
    }
    await _cargarPedidos();
  }

  Future<void> _cargarPedidos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final lista = await _almuerzoService.listarPedidos();
      if (!mounted) return;
      setState(() => _pedidos = lista);
    } on UnauthorizedException catch (e) {
      _manejar401(e.message);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'No se pudieron cargar los pedidos.',
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _manejar401([String? mensaje]) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          mensaje ?? 'Tu sesion ha expirado. Inicia sesion nuevamente.',
        ),
      ),
    );
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          tokenStorage: widget.tokenStorage,
          authService: widget.authService,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _cerrarSesion() async {
    await widget.authService.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          tokenStorage: widget.tokenStorage,
          authService: widget.authService,
        ),
      ),
      (_) => false,
    );
  }

  Future<void> _abrirFormulario([Almuerzo? pedido]) async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AlmuerzoFormScreen(
          almuerzoService: _almuerzoService,
          pedidoExistente: pedido,
          onUnauthorized: _manejar401,
        ),
      ),
    );
    if (guardado == true) {
      await _cargarPedidos();
    }
  }

  Future<void> _abrirDetalle(Almuerzo pedido) async {
    final actualizado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AlmuerzoDetailScreen(
          almuerzoService: _almuerzoService,
          pedido: pedido,
          onUnauthorized: _manejar401,
        ),
      ),
    );
    if (actualizado == true) {
      await _cargarPedidos();
    }
  }

  Future<void> _toggleEntregado(Almuerzo pedido) async {
    if (pedido.id == null) return;
    setState(() => _isActionLoading = true);
    try {
      final actualizado = pedido.copyWith(entregado: !pedido.entregado);
      final respuesta = await _almuerzoService.actualizarPedido(
        pedido.id!,
        actualizado,
      );
      if (!mounted) return;
      setState(() {
        _pedidos = _pedidos
            .map((p) => p.id == respuesta.id ? respuesta : p)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.petrolDark,
          content: Text(
            respuesta.entregado
                ? 'Pedido marcado como entregado'
                : 'Pedido marcado como pendiente',
          ),
        ),
      );
    } on UnauthorizedException catch (e) {
      _manejar401(e.message);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  Future<void> _confirmarYEliminar(Almuerzo pedido) async {
    if (pedido.id == null) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anular pedido'),
        content: Text(
          '¿Deseas eliminar el pedido de ${pedido.cliente} (${pedido.plato})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppTheme.coral,
              minimumSize: const Size(110, 42),
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _isActionLoading = true);
    try {
      await _almuerzoService.eliminarPedido(pedido.id!);
      if (!mounted) return;
      setState(() {
        _pedidos.removeWhere((p) => p.id == pedido.id);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido eliminado')),
      );
    } on UnauthorizedException catch (e) {
      _manejar401(e.message);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isActionLoading = false);
      }
    }
  }

  List<Almuerzo> get _pedidosFiltrados {
    final q = _query.trim().toLowerCase();
    return _pedidos.where((p) {
      final pasaFiltro = switch (_filtro) {
        FiltroPedidos.todos => true,
        FiltroPedidos.pendientes => !p.entregado,
        FiltroPedidos.entregados => p.entregado,
      };
      if (!pasaFiltro) return false;
      if (q.isEmpty) return true;
      return p.cliente.toLowerCase().contains(q) ||
          p.plato.toLowerCase().contains(q);
    }).toList();
  }

  String get _hoyIso {
    final now = DateTime.now();
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '${now.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _pedidosFiltrados;
    final hoy = _hoyIso;
    final pedidosHoy = _pedidos.where((p) => p.fechaPedido == hoy).toList();
    final almuerzosHoy = pedidosHoy.fold<int>(0, (s, p) => s + p.cantidad);
    final totalHoy = pedidosHoy.fold<double>(0.0, (s, p) => s + p.total);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceWhite,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/images/logo.jpg',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AlmuerzoYa',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppTheme.petrolDark,
                      fontSize: 19,
                    ),
                  ),
                  if (_nombreUsuario.isNotEmpty)
                    Text(
                      'Hola, $_nombreUsuario',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            onPressed: _isLoading ? null : _cargarPedidos,
            icon: const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            tooltip: 'Cerrar sesion',
            onPressed: _cerrarSesion,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.coral,
        foregroundColor: Colors.white,
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nuevo pedido',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isActionLoading) const LinearProgressIndicator(minHeight: 2),
          ResumenDiaCard(
            cantidadPedidosHoy: pedidosHoy.length,
            cantidadAlmuerzosHoy: almuerzosHoy,
            montoTotalHoy: totalHoy,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mis pedidos',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${filtrados.length} resultado(s)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Buscar por cliente o plato...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.textSecondary,
                ),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _FilterPill(
                  label: 'Todos',
                  selected: _filtro == FiltroPedidos.todos,
                  onSelected: () =>
                      setState(() => _filtro = FiltroPedidos.todos),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Pendientes',
                  selected: _filtro == FiltroPedidos.pendientes,
                  onSelected: () =>
                      setState(() => _filtro = FiltroPedidos.pendientes),
                ),
                const SizedBox(width: 8),
                _FilterPill(
                  label: 'Entregados',
                  selected: _filtro == FiltroPedidos.entregados,
                  onSelected: () =>
                      setState(() => _filtro = FiltroPedidos.entregados),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(child: _buildBody(filtrados)),
        ],
      ),
    );
  }

  Widget _buildBody(List<Almuerzo> filtrados) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return RefreshIndicator(
        onRefresh: _cargarPedidos,
        child: EstadoVacioView(
          icon: Icons.cloud_off_rounded,
          iconColor: AppTheme.coral,
          title: 'No se pudo cargar tus pedidos',
          subtitle: _errorMessage!,
          actionLabel: 'Reintentar',
          onAction: _cargarPedidos,
        ),
      );
    }

    if (_pedidos.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cargarPedidos,
        child: EstadoVacioView(
          icon: Icons.receipt_long_rounded,
          title: 'Aun no tienes pedidos registrados',
          subtitle:
              'Presiona el boton "Nuevo pedido" para registrar el primer almuerzo.',
          actionLabel: 'Nuevo pedido',
          onAction: () => _abrirFormulario(),
        ),
      );
    }

    if (filtrados.isEmpty) {
      return RefreshIndicator(
        onRefresh: _cargarPedidos,
        child: const EstadoVacioView(
          icon: Icons.search_off_rounded,
          title: 'Sin coincidencias',
          subtitle:
              'No encontramos pedidos con ese filtro o texto de busqueda.',
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _cargarPedidos,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 92),
        itemCount: filtrados.length,
        itemBuilder: (context, index) {
          final pedido = filtrados[index];
          return AlmuerzoCard(
            almuerzo: pedido,
            isUpdating: _isActionLoading,
            onTap: () => _abrirDetalle(pedido),
            onToggleEntregado: () => _toggleEntregado(pedido),
            onEdit: () => _abrirFormulario(pedido),
            onDelete: () => _confirmarYEliminar(pedido),
          );
        },
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppTheme.textPrimary,
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppTheme.petrolDark,
      backgroundColor: AppTheme.surfaceWhite,
      side: BorderSide(
        color: selected ? AppTheme.petrolDark : AppTheme.borderSoft,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => onSelected(),
    );
  }
}
