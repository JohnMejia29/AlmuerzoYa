import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/almuerzo.dart';
import '../services/almuerzo_service.dart';
import '../services/api_exceptions.dart';
import '../widgets/food_illustration.dart';
import 'almuerzo_form_screen.dart';

/// Pantalla de detalle del pedido inspirada en la referencia visual de confirmacion.
class AlmuerzoDetailScreen extends StatefulWidget {
  final AlmuerzoService almuerzoService;
  final Almuerzo pedido;
  final VoidCallback onUnauthorized;

  const AlmuerzoDetailScreen({
    super.key,
    required this.almuerzoService,
    required this.pedido,
    required this.onUnauthorized,
  });

  @override
  State<AlmuerzoDetailScreen> createState() => _AlmuerzoDetailScreenState();
}

class _AlmuerzoDetailScreenState extends State<AlmuerzoDetailScreen> {
  late Almuerzo _pedido;
  bool _isLoading = false;
  bool _huboCambios = false;

  @override
  void initState() {
    super.initState();
    _pedido = widget.pedido;
  }

  Future<void> _toggleEntregado() async {
    if (_pedido.id == null) return;
    setState(() => _isLoading = true);
    try {
      final actualizado = _pedido.copyWith(entregado: !_pedido.entregado);
      final respuesta = await widget.almuerzoService.actualizarPedido(
        _pedido.id!,
        actualizado,
      );
      if (!mounted) return;
      setState(() {
        _pedido = respuesta;
        _huboCambios = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.petrolDark,
          content: Text(
            respuesta.entregado
                ? 'Pedido marcado como entregado correctamente'
                : 'Pedido devuelto a estado pendiente',
          ),
        ),
      );
    } on UnauthorizedException {
      if (!mounted) return;
      Navigator.of(context).pop(false);
      widget.onUnauthorized();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _editar() async {
    final guardado = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AlmuerzoFormScreen(
          almuerzoService: widget.almuerzoService,
          pedidoExistente: _pedido,
          onUnauthorized: widget.onUnauthorized,
        ),
      ),
    );

    if (guardado == true && _pedido.id != null) {
      setState(() => _isLoading = true);
      try {
        final refrescado =
            await widget.almuerzoService.obtenerPedido(_pedido.id!);
        if (!mounted) return;
        setState(() {
          _pedido = refrescado;
          _huboCambios = true;
        });
      } on UnauthorizedException {
        if (!mounted) return;
        Navigator.of(context).pop(false);
        widget.onUnauthorized();
      } on ApiException catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  Future<void> _confirmarAnular() async {
    if (_pedido.id == null) return;
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anular pedido'),
        content: Text(
          '¿Seguro que deseas anular el pedido #${_pedido.id} de ${_pedido.cliente}?',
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
            child: const Text('Anular'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    setState(() => _isLoading = true);
    try {
      await widget.almuerzoService.eliminarPedido(_pedido.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pedido anulado correctamente')),
      );
      Navigator.of(context).pop(true);
    } on UnauthorizedException {
      if (!mounted) return;
      Navigator.of(context).pop(false);
      widget.onUnauthorized();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final entregado = _pedido.entregado;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.of(context).pop(_huboCambios);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.surfaceWhite,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () => Navigator.of(context).pop(_huboCambios),
          ),
          title: const Text(
            'Detalle del pedido',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_isLoading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(minHeight: 3),
                  ),
                Center(
                  child: Column(
                    children: [
                      Text(
                        entregado ? 'Pedido entregado' : 'Pedido pendiente',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              entregado ? AppTheme.mintSoft : AppTheme.coralSoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          entregado ? 'Entregado' : 'Pendiente de entrega',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: entregado
                                ? AppTheme.petrolDark
                                : AppTheme.coral,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      FoodIllustration(
                        size: 124,
                        icon: entregado
                            ? Icons.verified_rounded
                            : Icons.delivery_dining_rounded,
                        circleColor:
                            entregado ? AppTheme.mintSoft : AppTheme.coralSoft,
                        iconColor:
                            entregado ? AppTheme.petrolDark : AppTheme.coral,
                        badgeColor: entregado
                            ? AppTheme.petrolDark
                            : AppTheme.goldAccent,
                        badgeIcon: entregado
                            ? Icons.check_rounded
                            : Icons.schedule_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.borderSoft),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumen del pedido',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _DetailRow(
                        label: 'Codigo del pedido',
                        value: '#${_pedido.id ?? '-'}',
                      ),
                      _DetailRow(label: 'Cliente', value: _pedido.cliente),
                      _DetailRow(label: 'Plato', value: _pedido.plato),
                      _DetailRow(
                        label: 'Cantidad',
                        value: '${_pedido.cantidad}',
                      ),
                      _DetailRow(
                        label: 'Precio unitario',
                        value: 'S/ ${_pedido.precio.toStringAsFixed(2)}',
                      ),
                      _DetailRow(
                        label: 'Fecha',
                        value: _pedido.fechaPedido,
                      ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'S/ ${_pedido.total.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.petrolDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isLoading ? null : _toggleEntregado,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        entregado ? AppTheme.petrolDark : AppTheme.coral,
                  ),
                  icon: Icon(
                    entregado
                        ? Icons.undo_rounded
                        : Icons.check_circle_outline_rounded,
                  ),
                  label: Text(
                    entregado
                        ? 'Marcar como pendiente'
                        : 'Marcar como entregado',
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _editar,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppTheme.petrolDark,
                          side: const BorderSide(color: AppTheme.petrolDark),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Editar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _confirmarAnular,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: AppTheme.coral,
                          side: const BorderSide(color: AppTheme.coral),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.delete_outline_rounded),
                        label: const Text('Anular'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => Navigator.of(context).pop(_huboCambios),
                  child: const Text(
                    'Volver a la lista',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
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

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
