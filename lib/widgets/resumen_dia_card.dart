import 'package:flutter/material.dart';

import '../config/app_theme.dart';

/// Tarjeta destacada de Resumen del dia (funcionalidad complementaria del PDF).
class ResumenDiaCard extends StatelessWidget {
  final int cantidadPedidosHoy;
  final int cantidadAlmuerzosHoy;
  final double montoTotalHoy;

  const ResumenDiaCard({
    super.key,
    required this.cantidadPedidosHoy,
    required this.cantidadAlmuerzosHoy,
    required this.montoTotalHoy,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.petrolDark, AppTheme.petrolMedium],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.petrolDark.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.today_rounded,
                      size: 14,
                      color: AppTheme.goldAccent,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Resumen del dia',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                '$cantidadAlmuerzosHoy plato(s)',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ResumenDato(
                  label: 'Pedidos de hoy',
                  value: '$cantidadPedidosHoy',
                ),
              ),
              Container(
                width: 1,
                height: 36,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: _ResumenDato(
                    label: 'Total vendido',
                    value: 'S/ ${montoTotalHoy.toStringAsFixed(2)}',
                    highlight: true,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ResumenDato extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _ResumenDato({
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
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              color: highlight ? AppTheme.goldAccent : Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
