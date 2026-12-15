import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/usuario_model.dart';
import '../models/servicio_model.dart';
import '../models/documento_model.dart';

class ApiService {
  // Cambia esta URL por la ruta real de tu servidor PHP (local o hosting)
  static const String baseUrl = 'https://api.lanaranjamarketing.com';

  // =========================================================
  // AUTENTICACIÓN Y SESIÓN
  // =========================================================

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

  // =========================================================
  // GESTIÓN DE CLIENTES (PANEL ADMINISTRATIVO)
  // =========================================================

  // Listar todos los clientes (con email, teléfono, nombre y dirección de facturación)
  static Future<List<Map<String, dynamic>>> getClientes() async {
    final response = await http.get(Uri.parse('$baseUrl/clientes.php'));

    if (response.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(response.body);
      return lista.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('Error al cargar la lista de clientes');
    }
  }

  // Registrar un nuevo cliente desde el panel administrativo
  static Future<Map<String, dynamic>> crearCliente({
    required String nombre,
    required String email,
    required String telefono,
    required String direccionFacturacion,
    String empresa = '',
    String password = 'Naranja2026!',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/clientes.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre.trim(),
        'empresa': empresa.trim(),
        'email': email.trim(),
        'telefono': telefono.trim(),
        'direccion': direccionFacturacion.trim(),
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['error'] ?? 'No se pudo registrar el cliente');
    }
  }

  // =========================================================
  // SERVICIOS (PORTAL CLIENTE Y PANEL ADMINISTRATIVO)
  // =========================================================

  // Listar servicios activos de un usuario (vista Cliente)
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

  // Listar todos los servicios para el Panel Administrativo (con cliente asociado y estado)
  static Future<List<Map<String, dynamic>>> getServiciosAdmin(
      {int? usuarioId}) async {
    final uri = usuarioId != null
        ? Uri.parse('$baseUrl/servicios.php?usuario_id=$usuarioId')
        : Uri.parse('$baseUrl/servicios.php');

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(response.body);
      return lista.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('Error al cargar los servicios');
    }
  }

  // Crear servicio desde el Panel Administrativo
  // tipoServicio: 'Hosting', 'VPS', 'Servidor Dedicado', 'Cloud Hosting', 'Dominios'
  // modalidadPago: 'unico', 'periodico', 'inicial_y_periodico'
  static Future<Map<String, dynamic>> crearServicioAdmin({
    required int usuarioId,
    required String tipoServicio,
    required String nombreServicio,
    String dominioAsociado = '',
    required String modalidadPago,
    double montoInicial = 0.0,
    double montoPeriodico = 0.0,
    String cicloFacturacion = 'mensual',
    bool activo = true,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/servicios.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'usuario_id': usuarioId,
        'tipo_servicio': tipoServicio,
        'nombre_servicio': nombreServicio.trim(),
        'dominio_asociado': dominioAsociado.trim(),
        'modalidad_pago': modalidadPago,
        'monto_inicial': modalidadPago == 'periodico' ? 0.0 : montoInicial,
        'monto_periodico': modalidadPago == 'unico' ? 0.0 : montoPeriodico,
        'ciclo_facturacion':
            modalidadPago == 'unico' ? 'ninguno' : cicloFacturacion,
        'activo': activo ? 1 : 0,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['error'] ?? 'No se pudo registrar el servicio');
    }
  }

  // Activar o desactivar un servicio existente
  static Future<void> cambiarEstadoServicio({
    required int servicioId,
    required bool activo,
  }) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/servicios.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': servicioId,
        'activo': activo ? 1 : 0,
      }),
    );

    if (response.statusCode != 200) {
      final data = jsonDecode(response.body);
      throw Exception(
          data['error'] ?? 'No se pudo actualizar el estado del servicio');
    }
  }

  // =========================================================
  // PRESUPUESTOS Y FACTURAS (DOCUMENTOS)
  // =========================================================

  // Listar facturas y presupuestos de un usuario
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

  // Listar todos los presupuestos/documentos en el Panel Administrativo (incluye datos del cliente)
  static Future<List<Map<String, dynamic>>> getDocumentosAdmin({
    int? usuarioId,
    String? tipo,
  }) async {
    final queryParams = <String, String>{};
    if (usuarioId != null) queryParams['usuario_id'] = usuarioId.toString();
    if (tipo != null) queryParams['tipo'] = tipo;

    final uri = Uri.parse('$baseUrl/documentos.php').replace(
      queryParameters: queryParams.isEmpty ? null : queryParams,
    );

    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> lista = jsonDecode(response.body);
      return lista.map((e) => Map<String, dynamic>.from(e)).toList();
    } else {
      throw Exception('Error al cargar presupuestos y facturas');
    }
  }

  // Crear nueva factura o presupuesto en PHP (con modelo tipado)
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

  // Crear presupuesto desde el Panel Administrativo asociado obligatoriamente a un cliente
  static Future<Map<String, dynamic>> crearPresupuestoAdmin({
    required int usuarioId,
    required String titulo,
    required List<Map<String, dynamic>> items,
    String tipo = 'presupuesto',
    String estado = 'pendiente',
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/documentos.php'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'usuario_id': usuarioId,
        'tipo': tipo,
        'titulo': titulo.trim(),
        'estado': estado,
        'items': items,
      }),
    );

    final data = jsonDecode(response.body);
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Map<String, dynamic>.from(data);
    } else {
      throw Exception(data['error'] ?? 'No se pudo crear el presupuesto');
    }
  }
}
