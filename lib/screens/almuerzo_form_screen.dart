import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/almuerzo.dart';
import '../services/almuerzo_service.dart';
import '../services/api_exceptions.dart';

/// Formulario unificado para registrar y editar pedidos de almuerzo.
class AlmuerzoFormScreen extends StatefulWidget {
  final AlmuerzoService almuerzoService;
  final Almuerzo? pedidoExistente;
  final VoidCallback onUnauthorized;

  const AlmuerzoFormScreen({
    super.key,
    required this.almuerzoService,
    required this.onUnauthorized,
    this.pedidoExistente,
  });

  @override
  State<AlmuerzoFormScreen> createState() => _AlmuerzoFormScreenState();
}

class _AlmuerzoFormScreenState extends State<AlmuerzoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _clienteController;
  late final TextEditingController _platoController;
  late final TextEditingController _cantidadController;
  late final TextEditingController _precioController;

  late bool _entregado;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _esEdicion => widget.pedidoExistente != null;

  @override
  void initState() {
    super.initState();
    final pedido = widget.pedidoExistente;
    _clienteController = TextEditingController(text: pedido?.cliente ?? '');
    _platoController = TextEditingController(text: pedido?.plato ?? '');
    _cantidadController = TextEditingController(
      text: pedido != null ? '${pedido.cantidad}' : '1',
    );
    _precioController = TextEditingController(
      text: pedido != null ? pedido.precio.toStringAsFixed(2) : '',
    );
    _entregado = pedido?.entregado ?? false;

    _cantidadController.addListener(_refreshTotal);
    _precioController.addListener(_refreshTotal);
  }

  void _refreshTotal() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _clienteController.dispose();
    _platoController.dispose();
    _cantidadController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  double get _totalEstimado {
    final cantidad = int.tryParse(_cantidadController.text.trim()) ?? 0;
    final precio = double.tryParse(
          _precioController.text.trim().replaceAll(',', '.'),
        ) ??
        0.0;
    if (cantidad <= 0 || precio <= 0) return 0.0;
    return cantidad * precio;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    final cantidad = int.parse(_cantidadController.text.trim());
    final precio = double.parse(
      _precioController.text.trim().replaceAll(',', '.'),
    );

    final payload = Almuerzo(
      id: widget.pedidoExistente?.id,
      cliente: _clienteController.text.trim(),
      plato: _platoController.text.trim(),
      cantidad: cantidad,
      precio: precio,
      total: cantidad * precio,
      fechaPedido: widget.pedidoExistente?.fechaPedido ?? '',
      entregado: _entregado,
    );

    try {
      if (_esEdicion) {
        await widget.almuerzoService.actualizarPedido(
          widget.pedidoExistente!.id!,
          payload,
        );
      } else {
        await widget.almuerzoService.crearPedido(payload);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.petrolDark,
          content: Text(
            _esEdicion
                ? 'Pedido actualizado correctamente'
                : 'Pedido registrado correctamente',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on UnauthorizedException {
      if (!mounted) return;
      Navigator.of(context).pop(false);
      widget.onUnauthorized();
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _errorMessage = 'No se pudo guardar el pedido. Intenta de nuevo.',
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _esEdicion ? 'Editar pedido' : 'Nuevo pedido',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_errorMessage != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.coralSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppTheme.coral.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: AppTheme.textPrimary),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                TextFormField(
                  controller: _clienteController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Cliente',
                    hintText: 'Ej. Maria Lopez',
                    prefixIcon: Icon(Icons.person_outline_rounded),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'El nombre del cliente es obligatorio';
                    }
                    if (text.length > 100) {
                      return 'Maximo 100 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _platoController,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Plato',
                    hintText: 'Ej. Arroz con pato, Seco de cabrito',
                    prefixIcon: Icon(Icons.restaurant_rounded),
                  ),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) {
                      return 'El plato es obligatorio';
                    }
                    if (text.length > 100) {
                      return 'Maximo 100 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cantidadController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Cantidad',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        validator: (value) {
                          final parsed = int.tryParse(value?.trim() ?? '');
                          if (parsed == null || parsed <= 0) {
                            return 'Mayor a 0';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _precioController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          labelText: 'Precio unitario (S/)',
                          hintText: '15.00',
                          prefixText: 'S/ ',
                        ),
                        validator: (value) {
                          final normalized =
                              (value ?? '').trim().replaceAll(',', '.');
                          final parsed = double.tryParse(normalized);
                          if (parsed == null || parsed <= 0) {
                            return 'Mayor a 0';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                if (_esEdicion) ...[
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderSoft),
                    ),
                    child: SwitchListTile(
                      value: _entregado,
                      activeThumbColor: AppTheme.petrolDark,
                      onChanged: _isSaving
                          ? null
                          : (val) => setState(() => _entregado = val),
                      title: const Text(
                        'Pedido entregado',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Activa si el cliente ya recibio su almuerzo',
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.mintSoft,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total calculado',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.petrolDark,
                            ),
                          ),
                          Text(
                            'Cantidad × Precio unitario',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'S/ ${_totalEstimado.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.petrolDark,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _isSaving ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.coral,
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: Text(
                    _esEdicion ? 'Guardar cambios' : 'Guardar pedido',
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
