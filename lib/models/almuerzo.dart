/// Modelo de pedido de almuerzo que representa la respuesta y peticion de la API.
class Almuerzo {
  final int? id;
  final String cliente;
  final String plato;
  final int cantidad;
  final double precio;
  final double total;
  final String fechaPedido;
  final bool entregado;

  const Almuerzo({
    this.id,
    required this.cliente,
    required this.plato,
    required this.cantidad,
    required this.precio,
    required this.total,
    required this.fechaPedido,
    required this.entregado,
  });

  factory Almuerzo.fromJson(Map<String, dynamic> json) {
    final cantidad = (json['cantidad'] as num).toInt();
    final precio = (json['precio'] as num).toDouble();
    final total = json['total'] != null
        ? (json['total'] as num).toDouble()
        : cantidad * precio;

    return Almuerzo(
      id: (json['id'] as num?)?.toInt(),
      cliente: json['cliente'] as String,
      plato: json['plato'] as String,
      cantidad: cantidad,
      precio: precio,
      total: total,
      fechaPedido: json['fechaPedido'] as String? ?? '',
      entregado: json['entregado'] as bool? ?? false,
    );
  }

  /// Cuerpo enviado a POST /almuerzos y PUT /almuerzos/{id}.
  /// No incluye usuarioId porque el backend lo obtiene del token JWT.
  Map<String, dynamic> toRequestJson() {
    return {
      'cliente': cliente.trim(),
      'plato': plato.trim(),
      'cantidad': cantidad,
      'precio': double.parse(precio.toStringAsFixed(2)),
      'entregado': entregado,
    };
  }

  Almuerzo copyWith({
    int? id,
    String? cliente,
    String? plato,
    int? cantidad,
    double? precio,
    double? total,
    String? fechaPedido,
    bool? entregado,
  }) {
    return Almuerzo(
      id: id ?? this.id,
      cliente: cliente ?? this.cliente,
      plato: plato ?? this.plato,
      cantidad: cantidad ?? this.cantidad,
      precio: precio ?? this.precio,
      total: total ?? this.total,
      fechaPedido: fechaPedido ?? this.fechaPedido,
      entregado: entregado ?? this.entregado,
    );
  }
}
