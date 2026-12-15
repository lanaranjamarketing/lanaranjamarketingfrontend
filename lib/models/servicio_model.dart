class ServicioModel {
  final int id;
  final int usuarioId;
  final String nombreServicio;
  final String categoria;
  final String dominioOProyecto;
  final double montoMensual;
  final String estado;
  final String fechaInicio;
  final String? fechaRenovacion;

  ServicioModel({
    required this.id,
    required this.usuarioId,
    required this.nombreServicio,
    required this.categoria,
    required this.dominioOProyecto,
    required this.montoMensual,
    required this.estado,
    required this.fechaInicio,
    this.fechaRenovacion,
  });

  factory ServicioModel.fromJson(Map<String, dynamic> json) {
    return ServicioModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      usuarioId: int.tryParse(json['usuario_id'].toString()) ?? 0,
      nombreServicio: json['nombre_servicio'] ?? '',
      categoria: json['categoria'] ?? 'Websites',
      dominioOProyecto: json['dominio_o_proyecto'] ?? '',
      montoMensual: double.tryParse(json['monto_mensual'].toString()) ?? 0.0,
      estado: json['estado'] ?? 'Activo',
      fechaInicio: json['fecha_inicio'] ?? '',
      fechaRenovacion: json['fecha_renovacion'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'nombre_servicio': nombreServicio,
      'categoria': categoria,
      'dominio_o_proyecto': dominioOProyecto,
      'monto_mensual': montoMensual,
      'estado': estado,
      'fecha_inicio': fechaInicio,
      'fecha_renovacion': fechaRenovacion,
    };
  }
}
