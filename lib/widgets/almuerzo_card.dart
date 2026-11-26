import 'package:flutter/material.dart';

import '../config/app_theme.dart';
import '../models/almuerzo.dart';

/// Tarjeta moderna para cada pedido en la lista Mis pedidos.
class AlmuerzoCard extends StatelessWidget {
  final Almuerzo almuerzo;
  final bool isUpdating;
  final VoidCallback onTap;
  final VoidCallback onToggleEntregado;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const AlmuerzoCard({
    super.key,
    required this.almuerzo,
    required this.isUpdating,
    required this.onTap,
    required this.onToggleEntregado,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final entregado = almuerzo.entregado;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: entregado
              ? AppTheme.mint.withValues(alpha: 0.7)
              : AppTheme.borderSoft,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: entregado
                            ? AppTheme.mintSoft
                            : AppTheme.coralSoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        entregado
                            ? Icons.check_circle_rounded
                            : Icons.lunch_dining_rounded,
                        color: entregado ? AppTheme.petrolDark : AppTheme.coral,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            almuerzo.cliente,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            almuerzo.plato,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _EstadoBadge(entregado: entregado),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _MetricItem(
                        label: 'Cantidad',
                        value: '${almuerzo.cantidad}',
                      ),
                      _MetricItem(
                        label: 'Precio unit.',
                        value: 'S/ ${almuerzo.precio.toStringAsFixed(2)}',
                      ),
                      _MetricItem(
                        label: 'Total',
                        value: 'S/ ${almuerzo.total.toStringAsFixed(2)}',
                        highlight: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 13,
                      color: AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      almuerzo.fechaPedido,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: isUpdating ? null : onToggleEntregado,
                      style: TextButton.styleFrom(
                        foregroundColor: entregado
                            ? AppTheme.textSecondary
                            : AppTheme.petrolDark,
                        visualDensity: VisualDensity.compact,
                      ),
                      icon: Icon(
                        entregado
                            ? Icons.undo_rounded
                            : Icons.check_circle_outline_rounded,
                        size: 18,
                      ),
                      label: Text(entregado ? 'Pendiente' : 'Entregar'),
                    ),
                    IconButton(
                      tooltip: 'Editar pedido',
                      onPressed: isUpdating ? null : onEdit,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.edit_outlined,
                        color: AppTheme.petrolDark,
                        size: 20,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Anular pedido',
                      onPressed: isUpdating ? null : onDelete,
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppTheme.coral,
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EstadoBadge extends StatelessWidget {
  final bool entregado;

  const _EstadoBadge({required this.entregado});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: entregado ? AppTheme.mintSoft : AppTheme.coralSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        entregado ? 'Entregado' : 'Pendiente',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: entregado ? AppTheme.petrolDark : AppTheme.coral,
        ),
      ),
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _MetricItem({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: highlight ? FontWeight.w800 : FontWeight.w600,
            color: highlight ? AppTheme.petrolDark : AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }
}
