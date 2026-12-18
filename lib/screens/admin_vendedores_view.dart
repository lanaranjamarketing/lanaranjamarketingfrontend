import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

class AdminVendedoresView extends StatefulWidget {
  const AdminVendedoresView({super.key});

  @override
  State<AdminVendedoresView> createState() => _AdminVendedoresViewState();
}

class _AdminVendedoresViewState extends State<AdminVendedoresView> {
  static const String _baseUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/api.php';

  List> _vendedores = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarVendedores();
  }

  Future<void> _cargarVendedores() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http.get(Uri.parse('$_baseUrl?recurso=vendedores'));
      if (res.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(res.body);
        setState(() {
          _vendedores = decoded.cast>();
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error HTTP ${res.statusCode} al cargar vendedores';
          _loading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Error de conexión: $e';
        _loading = false;
      });
    }
  }

  Future<void> _guardarVendedor({
    int? id,
    required String nombre,
    required String email,
    required String telefono,
    required String codigoAfiliado,
    required double comisionDefault,
    required String password,
    required bool activo,
  }) async {
    final payload = jsonEncode({
      if (id != null) 'id': id,
      'nombre': nombre,
      'email': email,
      'telefono': telefono,
      'codigo_afiliado': codigoAfiliado.toUpperCase(),
      'comision_default': comisionDefault,
      if (id == null) 'password': password.isEmpty ? 'password' : password,
      'activo': activo ? 1 : 0,
    });

    final uri = id == null
        ? Uri.parse('$_baseUrl?recurso=vendedores')
        : Uri.parse('$_baseUrl?recurso=vendedores&id=$id');

    final res = id == null
        ? await http.post(uri,
            headers: {'Content-Type': 'application/json'}, body: payload)
        : await http.put(uri,
            headers: {'Content-Type': 'application/json'}, body: payload);

    if (res.statusCode == 200) {
      await _cargarVendedores();
    } else if (mounted) {
      final data = jsonDecode(res.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(data['error'] ?? 'Error al guardar vendedor'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Future<void> _eliminarVendedor(int id) async {
    final res =
        await http.delete(Uri.parse('$_baseUrl?recurso=vendedores&id=$id'));
    if (res.statusCode == 200) {
      await _cargarVendedores();
    }
  }

  void _abrirModalVendedor([Map<String, dynamic>? vendedor]) {
    final isEdit = vendedor != null;
    final nombreCtrl =
        TextEditingController(text: vendedor?['nombre']?.toString() ?? '');
    final emailCtrl =
        TextEditingController(text: vendedor?['email']?.toString() ?? '');
    final telCtrl =
        TextEditingController(text: vendedor?['telefono']?.toString() ?? '');
    final codigoCtrl = TextEditingController(
        text: vendedor?['codigo_afiliado']?.toString() ?? '');
    final comisionCtrl = TextEditingController(
        text: vendedor?['comision_default']?.toString() ?? '10');
    final passCtrl = TextEditingController();
    bool activo = (vendedor?['activo']?.toString() ?? '1') == '1';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Editar Vendedor' : 'Nuevo Vendedor',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 460,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo *',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Correo electrónico *',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: telCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Teléfono / WhatsApp',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: codigoCtrl,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            labelText: 'Código de afiliado',
                            hintText: 'Ej. CARLOS-10',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: comisionCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Comisión base (%)',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (!isEdit) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña de acceso (opcional)',
                        hintText: 'Por defecto: password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFFF97316),
                    title: const Text('Vendedor activo'),
                    value: activo,
                    onChanged: (v) => setModalState(() => activo = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () async {
                if (nombreCtrl.text.trim().isEmpty ||
                    emailCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                await _guardarVendedor(
                  id: isEdit ? int.tryParse(vendedor['id'].toString()) : null,
                  nombre: nombreCtrl.text.trim(),
                  email: emailCtrl.text.trim(),
                  telefono: telCtrl.text.trim(),
                  codigoAfiliado: codigoCtrl.text.trim(),
                  comisionDefault: double.tryParse(
                          comisionCtrl.text.replaceAll(',', '.')) ??
                      10.0,
                  password: passCtrl.text.trim(),
                  activo: activo,
                );
              },
              child: Text(isEdit ? 'Guardar Cambios' : 'Crear Vendedor'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirModalVendedor(),
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo Vendedor',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vendedores y Afiliados',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1D1D1F)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Crea y administra vendedores con su código de afiliado único y comisiones.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6E6E73)),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: _cargarVendedores,
                  tooltip: 'Actualizar',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFF97316)))
                  : _error != null
                      ? Center(
                          child: Text(_error!,
                              style: const TextStyle(color: Colors.red)))
                      : _vendedores.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.badge_outlined,
                                      size: 52, color: Color(0xFF8E8E93)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Aún no hay vendedores registrados',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _abrirModalVendedor(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF97316),
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Crear primer vendedor'),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              itemCount: _vendedores.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final v = _vendedores[index];
                                final activo = v['activo'].toString() == '1';
                                final codigo =
                                    v['codigo_afiliado']?.toString() ?? '';
                                final ventasActivas =
                                    v['ventas_activas']?.toString() ?? '0';
                                final comisionesTotales = double.tryParse(
                                            v['comisiones_totales']
                                                    ?.toString() ??
                                                '0')
                                        ?.toStringAsFixed(2) ??
                                    '0.00';

                                return Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: Colors.black.withOpacity(0.06)),
                                  ),
                                  child: Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 22,
                                        backgroundColor:
                                            const Color(0xFFFFF7ED),
                                        child: Text(
                                          (v['nombre']?.toString().isNotEmpty ??
                                                  false)
                                              ? v['nombre']
                                                  .toString()[0]
                                                  .toUpperCase()
                                              : 'V',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            color: Color(0xFFF97316),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  v['nombre']?.toString() ?? '',
                                                  style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w800),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                      horizontal: 8,
                                                      vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: activo
                                                        ? const Color(
                                                            0xFFECFDF5)
                                                        : const Color(
                                                            0xFFF3F4F6),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            999),
                                                  ),
                                                  child: Text(
                                                    activo
                                                        ? 'Activo'
                                                        : 'Inactivo',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: activo
                                                          ? const Color(
                                                              0xFF047857)
                                                          : const Color(
                                                              0xFF6B7280),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${v['email']}  •  ${v['telefono'] ?? 'Sin teléfono'}',
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFF6E6E73)),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              'Comisión base: ${v['comision_default']}%  •  Ventas activas: $ventasActivas  •  Comisiones: \$$comisionesTotales',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w600,
                                                  color: Color(0xFF1D1D1F)),
                                            ),
                                          ],
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          Clipboard.setData(
                                              ClipboardData(text: codigo));
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                  'Código $codigo copiado'),
                                              duration:
                                                  const Duration(seconds: 2),
                                            ),
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(10),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFFF7ED),
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            border: Border.all(
                                                color: const Color(0xFFF97316)
                                                    .withOpacity(0.4)),
                                          ),
                                          child: Row(
                                            children: [
                                              const Icon(Icons.copy_rounded,
                                                  size: 14,
                                                  color: Color(0xFFF97316)),
                                              const SizedBox(width: 6),
                                              Text(
                                                codigo,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                  color: Color(0xFFC2410C),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        tooltip: 'Editar vendedor',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () =>
                                            _abrirModalVendedor(v),
                                      ),
                                      IconButton(
                                        tooltip: 'Eliminar vendedor',
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.redAccent),
                                        onPressed: () => _eliminarVendedor(
                                            int.parse(v['id'].toString())),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}