class UsuarioModel {
  final int id;
  final String nombre;
  final String empresa;
  final String email;
  final String rol;
  final String? telefono;
  final String? direccion;
  final String? token;

  UsuarioModel({
    required this.id,
    required this.nombre,
    required this.empresa,
    required this.email,
    required this.rol,
    this.telefono,
    this.direccion,
    this.token,
  });

  bool get isAdmin => rol.toLowerCase() == 'admin';

  factory UsuarioModel.fromJson(Map<String, dynamic> json) {
    return UsuarioModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      nombre: json['nombre'] ?? '',
      empresa: json['empresa'] ?? '',
      email: json['email'] ?? '',
      rol: json['rol'] ?? 'cliente',
      telefono: json['telefono'],
      direccion: json['direccion'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'empresa': empresa,
      'email': email,
      'rol': rol,
      'telefono': telefono,
      'direccion': direccion,
      'token': token,
    };
  }
}
