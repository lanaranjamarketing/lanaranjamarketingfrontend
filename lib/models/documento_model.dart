class DocumentoItemModel {
  final int? id;
  final String descripcion;
  final int cantidad;
  final double precioUnitario;

  DocumentoItemModel({
    this.id,
    required this.descripcion,
    required this.cantidad,
    required this.precioUnitario,
  });

  double get totalLinea => cantidad * precioUnitario;

  factory DocumentoItemModel.fromJson(Map<String, dynamic> json) {
    return DocumentoItemModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      descripcion: json['descripcion'] ?? '',
      cantidad: int.tryParse(json['cantidad'].toString()) ?? 1,
      precioUnitario:
          double.tryParse(json['precio_unitario'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'descripcion': descripcion,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'total_linea': totalLinea,
    };
  }
}

class DocumentoModel {
  final int? id;
  final int usuarioId;
  final String tipo; // 'factura' o 'presupuesto'
  final String numeroCorrelativo;
  final String estado; // 'Pendiente', 'Pagada', 'Aprobado', 'Borrador'
  final double subtotal;
  final double impuesto;
  final double total;
  final String? notas;
  final String fechaEmision;
  final String? fechaVencimiento;
  final String? clienteNombre;
  final String? clienteEmpresa;
  final String? clienteEmail;
  final List<DocumentoItemModel> items;

  DocumentoModel({
    this.id,
    required this.usuarioId,
    required this.tipo,
    required this.numeroCorrelativo,
    required this.estado,
    required this.subtotal,
    this.impuesto = 0.0,
    required this.total,
    this.notas,
    required this.fechaEmision,
    this.fechaVencimiento,
    this.clienteNombre,
    this.clienteEmpresa,
    this.clienteEmail,
    required this.items,
  });

  bool get esFactura => tipo.toLowerCase() == 'factura';

  factory DocumentoModel.fromJson(Map<String, dynamic> json) {
    var rawItems = json['items'] as List<dynamic>? ?? [];
    return DocumentoModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      usuarioId: int.tryParse(json['usuario_id'].toString()) ?? 0,
      tipo: json['tipo'] ?? 'factura',
      numeroCorrelativo: json['numero_correlativo'] ?? '',
      estado: json['estado'] ?? 'Pendiente',
      subtotal: double.tryParse(json['subtotal'].toString()) ?? 0.0,
      impuesto: double.tryParse(json['impuesto'].toString()) ?? 0.0,
      total: double.tryParse(json['total'].toString()) ?? 0.0,
      notas: json['notas'],
      fechaEmision: json['fecha_emision'] ?? '',
      fechaVencimiento: json['fecha_vencimiento'],
      clienteNombre: json['cliente_nombre'],
      clienteEmpresa: json['cliente_empresa'],
      clienteEmail: json['cliente_email'],
      items: rawItems.map((e) => DocumentoItemModel.fromJson(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'usuario_id': usuarioId,
      'tipo': tipo,
      'numero_correlativo': numeroCorrelativo,
      'estado': estado,
      'subtotal': subtotal,
      'impuesto': impuesto,
      'total': total,
      'notas': notas,
      'fecha_emision': fechaEmision,
      'fecha_vencimiento': fechaVencimiento,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}
