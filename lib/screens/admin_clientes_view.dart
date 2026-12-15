import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminClientesView extends StatefulWidget {
  const AdminClientesView({super.key});

  @override
  State<AdminClientesView> createState() => _AdminClientesViewState();
}

class _AdminClientesViewState extends State<AdminClientesView> {
  static const String _baseUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/api.php';

  List<Map<String, dynamic>> _clientes = [];
  List<Map<String, dynamic>> _catalogoServicios = [];
  List<Map<String, dynamic>> _todasAsignaciones = [];
  bool _loading = true;
  String? _error;
  String _filtroBusqueda = '';

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$_baseUrl?recurso=clientes')),
        http.get(Uri.parse('$_baseUrl?recurso=servicios')),
        http.get(Uri.parse('$_baseUrl?recurso=cliente_servicios')),
      ]);

      if (results[0].statusCode == 200 &&
          results[1].statusCode == 200 &&
          results[2].statusCode == 200) {
        setState(() {
          _clientes = (jsonDecode(results[0].body) as List)
              .cast<Map<String, dynamic>>();
          _catalogoServicios = (jsonDecode(results[1].body) as List)
              .cast<Map<String, dynamic>>();
          _todasAsignaciones = (jsonDecode(results[2].body) as List)
              .cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() {
          _error =
              'Error HTTP al cargar datos (${results[0].statusCode}/${results[1].statusCode}/${results[2].statusCode})';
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

  List<Map<String, dynamic>> _serviciosDeCliente(int clienteId) {
    return _todasAsignaciones
        .where(
            (item) => int.tryParse(item['cliente_id'].toString()) == clienteId)
        .toList();
  }

  Future<void> _guardarCliente({
    int? id,
    required String nombre,
    required String empresa,
    required String email,
    required String telefono,
    required String direccion,
  }) async {
    final payload = jsonEncode({
      if (id != null) 'id': id,
      'nombre': nombre,
      'empresa': empresa,
      'email': email,
      'telefono': telefono,
      'direccion': direccion,
    });

    final uri = id == null
        ? Uri.parse('$_baseUrl?recurso=clientes')
        : Uri.parse('$_baseUrl?recurso=clientes&id=$id');

    final res = id == null
        ? await http.post(uri,
            headers: {'Content-Type': 'application/json'}, body: payload)
        : await http.put(uri,
            headers: {'Content-Type': 'application/json'}, body: payload);

    if (res.statusCode == 200) {
      await _cargarTodo();
    }
  }

  Future<void> _eliminarCliente(int id) async {
    final res =
        await http.delete(Uri.parse('$_baseUrl?recurso=clientes&id=$id'));
    if (res.statusCode == 200) {
      await _cargarTodo();
    }
  }

  void _abrirModalCliente([Map<String, dynamic>? cliente]) {
    final isEdit = cliente != null;
    final nombreCtrl =
        TextEditingController(text: cliente?['nombre']?.toString() ?? '');
    final empresaCtrl =
        TextEditingController(text: cliente?['empresa']?.toString() ?? '');
    final emailCtrl =
        TextEditingController(text: cliente?['email']?.toString() ?? '');
    final telCtrl =
        TextEditingController(text: cliente?['telefono']?.toString() ?? '');
    final dirCtrl =
        TextEditingController(text: cliente?['direccion']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEdit ? 'Editar Cliente' : 'Nuevo Cliente',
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
                    labelText: 'Nombre de contacto *',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: empresaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Empresa / Marca',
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
                          labelText: 'Correo electrónico',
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
                TextField(
                  controller: dirCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Dirección de facturación',
                    border: OutlineInputBorder(),
                  ),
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
              if (nombreCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              await _guardarCliente(
                id: isEdit ? int.tryParse(cliente['id'].toString()) : null,
                nombre: nombreCtrl.text.trim(),
                empresa: empresaCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                telefono: telCtrl.text.trim(),
                direccion: dirCtrl.text.trim(),
              );
            },
            child: Text(isEdit ? 'Guardar' : 'Crear Cliente'),
          ),
        ],
      ),
    );
  }

  void _abrirModalServiciosCliente(Map<String, dynamic> cliente) {
    final int clienteId = int.parse(cliente['id'].toString());
    final activosCatalogo =
        _catalogoServicios.where((s) => s['activo'].toString() == '1').toList();

    int? servicioSeleccionadoId = activosCatalogo.isNotEmpty
        ? int.tryParse(activosCatalogo.first['id'].toString())
        : null;
    final precioCtrl = TextEditingController(
      text: activosCatalogo.isNotEmpty
          ? activosCatalogo.first['precio'].toString()
          : '0.00',
    );
    final notasCtrl = TextEditingController();
    final renovacionCtrl = TextEditingController();
    String estadoNuevo = 'activo';
    bool guardando = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final asignados = _serviciosDeCliente(clienteId);

          Future<void> asignarServicio() async {
            if (servicioSeleccionadoId == null || guardando) return;
            setModalState(() => guardando = true);
            final res = await http.post(
              Uri.parse('$_baseUrl?recurso=cliente_servicios'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'cliente_id': clienteId,
                'servicio_id': servicioSeleccionadoId,
                'precio_acordado':
                    double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0,
                'estado': estadoNuevo,
                'fecha_inicio':
                    DateTime.now().toIso8601String().split('T').first,
                'fecha_renovacion': renovacionCtrl.text.trim(),
                'notas': notasCtrl.text.trim(),
              }),
            );
            if (res.statusCode == 200) {
              notasCtrl.clear();
              renovacionCtrl.clear();
              await _cargarTodo();
            }
            setModalState(() => guardando = false);
          }

          Future<void> cambiarEstadoAsignacion(
              Map<String, dynamic> item, String nuevoEstado) async {
            await http.put(
              Uri.parse('$_baseUrl?recurso=cliente_servicios&id=${item['id']}'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'id': item['id'],
                'estado': nuevoEstado,
                'precio_acordado': item['precio_acordado'],
                'fecha_renovacion': item['fecha_renovacion'] ?? '',
                'notas': item['notas'] ?? '',
              }),
            );
            await _cargarTodo();
            setModalState(() {});
          }

          Future<void> quitarAsignacion(int asignacionId) async {
            await http.delete(
              Uri.parse('$_baseUrl?recurso=cliente_servicios&id=$asignacionId'),
            );
            await _cargarTodo();
            setModalState(() {});
          }

          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Servicios de ${cliente['nombre']}',
                  style: const TextStyle(
                      fontWeight: FontWeight.w800, fontSize: 20),
                ),
                if ((cliente['empresa']?.toString().isNotEmpty ?? false))
                  Text(
                    cliente['empresa'].toString(),
                    style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF6E6E73),
                        fontWeight: FontWeight.w500),
                  ),
              ],
            ),
            content: SizedBox(
              width: 620,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // BLOQUE 1: ASIGNAR NUEVO SERVICIO DEL CATÁLOGO
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F7),
                        borderRadius: BorderRadius.circular(16),
                        border:
                            Border.all(color: Colors.black.withOpacity(0.06)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Asignar servicio del catálogo',
                            style: TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 14),
                          ),
                          const SizedBox(height: 12),
                          if (activosCatalogo.isEmpty)
                            const Text(
                              'No hay servicios activos en el catálogo. Crea servicios primero en la pestaña "Servicios".',
                              style: TextStyle(
                                  fontSize: 13, color: Color(0xFF6E6E73)),
                            )
                          else ...[
                            DropdownButtonFormField<int>(
                              value: servicioSeleccionadoId,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Servicio',
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(),
                              ),
                              items: activosCatalogo.map((s) {
                                final sid = int.parse(s['id'].toString());
                                return DropdownMenuItem<int>(
                                  value: sid,
                                  child: Text(
                                    '${s['nombre']} (\$${s['precio']} / ${s['ciclo']})',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setModalState(() {
                                  servicioSeleccionadoId = val;
                                  final encontrado = activosCatalogo.firstWhere(
                                    (s) => int.parse(s['id'].toString()) == val,
                                  );
                                  precioCtrl.text =
                                      encontrado['precio'].toString();
                                });
                              },
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: precioCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: const InputDecoration(
                                      labelText: 'Precio acordado (\$)',
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: estadoNuevo,
                                    decoration: const InputDecoration(
                                      labelText: 'Estado',
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(),
                                    ),
                                    items: const [
                                      DropdownMenuItem(
                                          value: 'activo',
                                          child: Text('Activo')),
                                      DropdownMenuItem(
                                          value: 'pendiente',
                                          child: Text('Pendiente')),
                                      DropdownMenuItem(
                                          value: 'pausado',
                                          child: Text('Pausado')),
                                    ],
                                    onChanged: (v) => setModalState(
                                        () => estadoNuevo = v ?? 'activo'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: renovacionCtrl,
                                    decoration: const InputDecoration(
                                      labelText:
                                          'Próx. renovación (YYYY-MM-DD)',
                                      hintText: '2027-12-15',
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: TextField(
                                    controller: notasCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Nota / Dominio asociado',
                                      hintText: 'ej. midominio.com',
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFF97316),
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                ),
                                onPressed: guardando ? null : asignarServicio,
                                icon: const Icon(Icons.add_circle_outline,
                                    size: 18),
                                label: Text(guardando
                                    ? 'Asignando...'
                                    : 'Agregar Servicio al Cliente'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // BLOQUE 2: LISTA DE SERVICIOS DEL CLIENTE (0..N)
                    Text(
                      'Servicios contratados (${asignados.length})',
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                    const SizedBox(height: 10),
                    if (asignados.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border:
                              Border.all(color: Colors.black.withOpacity(0.08)),
                        ),
                        child: const Text(
                          'Este cliente aún tiene 0 servicios contratados.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Color(0xFF6E6E73)),
                        ),
                      )
                    else
                      ...asignados.map((item) {
                        final estado = item['estado']?.toString() ?? 'activo';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.black.withOpacity(0.08)),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['servicio_nombre']?.toString() ??
                                          'Servicio',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '\$${item['precio_acordado']} (${item['ciclo']})'
                                      '${(item['notas']?.toString().isNotEmpty ?? false) ? ' • ${item['notas']}' : ''}'
                                      '${(item['fecha_renovacion']?.toString().isNotEmpty ?? false) ? ' • Renueva: ${item['fecha_renovacion']}' : ''}',
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6E6E73)),
                                    ),
                                  ],
                                ),
                              ),
                              DropdownButton<String>(
                                value: [
                                  'activo',
                                  'pendiente',
                                  'pausado',
                                  'cancelado'
                                ].contains(estado)
                                    ? estado
                                    : 'activo',
                                underline: const SizedBox(),
                                items: const [
                                  DropdownMenuItem(
                                      value: 'activo', child: Text('Activo')),
                                  DropdownMenuItem(
                                      value: 'pendiente',
                                      child: Text('Pendiente')),
                                  DropdownMenuItem(
                                      value: 'pausado', child: Text('Pausado')),
                                  DropdownMenuItem(
                                      value: 'cancelado',
                                      child: Text('Cancelado')),
                                ],
                                onChanged: (nuevo) {
                                  if (nuevo != null) {
                                    cambiarEstadoAsignacion(item, nuevo);
                                  }
                                },
                              ),
                              IconButton(
                                tooltip: 'Quitar servicio',
                                icon: const Icon(Icons.delete_outline,
                                    color: Colors.redAccent, size: 20),
                                onPressed: () => quitarAsignacion(
                                    int.parse(item['id'].toString())),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cerrar'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtrados = _clientes.where((c) {
      if (_filtroBusqueda.isEmpty) return true;
      final q = _filtroBusqueda.toLowerCase();
      return (c['nombre']?.toString().toLowerCase().contains(q) ?? false) ||
          (c['empresa']?.toString().toLowerCase().contains(q) ?? false) ||
          (c['email']?.toString().toLowerCase().contains(q) ?? false);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirModalCliente(),
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuevo Cliente',
            style: TextStyle(fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Clientes y Suscripciones',
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1D1D1F)),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Cada cliente puede tener 0 o múltiples servicios activos asignados desde el catálogo.',
                        style:
                            TextStyle(fontSize: 14, color: Color(0xFF6E6E73)),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 280,
                  child: TextField(
                    onChanged: (v) => setState(() => _filtroBusqueda = v),
                    decoration: InputDecoration(
                      hintText: 'Buscar cliente o empresa...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _cargarTodo,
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
                      : filtrados.isEmpty
                          ? const Center(
                              child: Text(
                                'No se encontraron clientes.',
                                style: TextStyle(
                                    fontSize: 15, color: Color(0xFF6E6E73)),
                              ),
                            )
                          : ListView.separated(
                              itemCount: filtrados.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final c = filtrados[index];
                                final cid = int.parse(c['id'].toString());
                                final susServicios = _serviciosDeCliente(cid);
                                final activos = susServicios
                                    .where((s) => s['estado'] == 'activo')
                                    .toList();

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
                                          (c['nombre']?.toString().isNotEmpty ??
                                                  false)
                                              ? c['nombre']
                                                  .toString()[0]
                                                  .toUpperCase()
                                              : 'C',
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
                                                  c['nombre']?.toString() ?? '',
                                                  style: const TextStyle(
                                                      fontSize: 16,
                                                      fontWeight:
                                                          FontWeight.w800),
                                                ),
                                                if ((c['empresa']
                                                        ?.toString()
                                                        .isNotEmpty ??
                                                    false)) ...[
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '• ${c['empresa']}',
                                                    style: const TextStyle(
                                                        fontSize: 13,
                                                        color:
                                                            Color(0xFF6E6E73)),
                                                  ),
                                                ],
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${c['email'] ?? 'Sin email'}  •  ${c['telefono'] ?? 'Sin teléfono'}',
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  color: Color(0xFF6E6E73)),
                                            ),
                                            if (activos.isNotEmpty) ...[
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 6,
                                                runSpacing: 6,
                                                children: activos.map((srv) {
                                                  return Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 10,
                                                        vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: const Color(
                                                          0xFFECFDF5),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              999),
                                                    ),
                                                    child: Text(
                                                      '${srv['servicio_nombre']} (\$${srv['precio_acordado']})',
                                                      style: const TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color:
                                                            Color(0xFF047857),
                                                      ),
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      OutlinedButton.icon(
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor:
                                              const Color(0xFFF97316),
                                          side: const BorderSide(
                                              color: Color(0xFFF97316)),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12)),
                                        ),
                                        onPressed: () =>
                                            _abrirModalServiciosCliente(c),
                                        icon: const Icon(Icons.layers_outlined,
                                            size: 18),
                                        label: Text(
                                          'Servicios (${activos.length} activos)',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      IconButton(
                                        tooltip: 'Editar cliente',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _abrirModalCliente(c),
                                      ),
                                      IconButton(
                                        tooltip: 'Eliminar cliente',
                                        icon: const Icon(Icons.delete_outline,
                                            color: Colors.redAccent),
                                        onPressed: () => _eliminarCliente(cid),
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
