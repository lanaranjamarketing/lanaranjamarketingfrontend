import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario_model.dart';
import '../models/servicio_model.dart';
import '../models/documento_model.dart';

class ApiService {
  // Cambia esta URL por la ruta real de tu servidor PHP (local o hosting)
  static const String baseUrl = 'https://api.lanaranjamarketing.com';

  // Iniciar sesión
  static Future<UsuarioModel> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 && data['success'] == true) {
      final usuario = UsuarioModel.fromJson(data['usuario']);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('usuario_sesion', jsonEncode(usuario.toJson()));
      return usuario;
    } else {
      throw Exception(data['error'] ?? 'Credenciales incorrectas');
    }
  }

  // Obtener usuario guardado en sesión
  static Future<UsuarioModel?> getUsuarioActual() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('usuario_sesion');
    if (raw == null) return null;
    return UsuarioModel.fromJson(jsonDecode(raw));
  }

  // Cerrar sesión
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('usuario_sesion');
  }

  // Listar servicios activos de un usuario
  static Future<List<ServicioModel>> getServiciosActivos(int usuarioId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/servicios.php?usuario_id=$usuarioId'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(response.body);
      return lista.map((e) => ServicioModel.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar servicios activos');
    }
  }

  // Listar facturas y presupuestos
  static Future<List<DocumentoModel>> getDocumentos({
    required int usuarioId,
    String? tipo, // 'factura', 'presupuesto' o null para todos
  }) async {
    String url = '$baseUrl/documentos.php?usuario_id=$usuarioId';
    if (tipo != null) url += '&tipo=$tipo';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(response.body);
      return lista.map((e) => DocumentoModel.fromJson(e)).toList();
    } else {
      throw Exception('Error al cargar documentos');
    }
  }

  // Crear nueva factura o presupuesto en PHP
  static Future<DocumentoModel> crearDocumento(DocumentoModel doc) async {
    final response = await http.post(
      Uri.parse('$baseUrl/documentos.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(doc.toJson()),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return DocumentoModel.fromJson(data['documento']);
    } else {
      throw Exception(data['error'] ?? 'No se pudo guardar el documento');
    }
  }
}