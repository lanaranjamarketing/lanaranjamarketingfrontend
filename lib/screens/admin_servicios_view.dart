import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminServiciosView extends StatefulWidget {
  const AdminServiciosView({super.key});

  @override
  State<AdminServiciosView> createState() => _AdminServiciosViewState();
}

class _AdminServiciosViewState extends State<AdminServiciosView> {
  static const String _baseUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/api.php';

  List<Map<String, dynamic>> _servicios = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarServicios();
  }

  Future<void> _cargarServicios() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await http.get(Uri.parse('$_baseUrl?recurso=servicios'));
      if (res.statusCode == 200) {
        final List<dynamic> decoded = jsonDecode(res.body);
        setState(() {
          _servicios = decoded.cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() {
          _error = 'Error HTTP ${res.statusCode}: ${res.body}';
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

  Future<void> _guardarServicio({
    int? id,
    required String nombre,
    required String categoria,
    required String descripcion,
    required double precio,
    required String ciclo,
    required bool activo,
  }) async {
    try {
      final payload = jsonEncode({
        if (id != null) 'id': id,
        'nombre': nombre,
        'categoria': categoria,
        'descripcion': descripcion,
        'precio': precio,
        'ciclo': ciclo,
        'activo': activo ? 1 : 0,
      });

      final uri = id == null
          ? Uri.parse('$_baseUrl?recurso=servicios')
          : Uri.parse('$_baseUrl?recurso=servicios&id=$id');

      final res = id == null
          ? await http.post(uri,
              headers: {'Content-Type': 'application/json'}, body: payload)
          : await http.put(uri,
              headers: {'Content-Type': 'application/json'}, body: payload);

      if (res.statusCode == 200 || res.statusCode == 201) {
        await _cargarServicios();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Servicio guardado correctamente'),
              backgroundColor: Color(0xFF047857),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text('Error al guardar (${res.statusCode}): ${res.body}'),
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de red: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  Future<void> _eliminarServicio(int id) async {
    try {
      final res =
          await http.delete(Uri.parse('$_baseUrl?recurso=servicios&id=$id'));
      if (res.statusCode == 200) {
        await _cargarServicios();
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar (${res.statusCode}): ${res.body}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error de red: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _abrirModalServicio([Map<String, dynamic>? servicio]) {
    final isEdit = servicio != null;
    final nombreCtrl =
        TextEditingController(text: servicio?['nombre']?.toString() ?? '');
    final categoriaCtrl = TextEditingController(
        text: servicio?['categoria']?.toString() ?? 'Desarrollo Web');
    final descCtrl =
        TextEditingController(text: servicio?['descripcion']?.toString() ?? '');
    final precioCtrl =
        TextEditingController(text: servicio?['precio']?.toString() ?? '');
    String ciclo = servicio?['ciclo']?.toString() ?? 'mensual';
    bool activo = (servicio?['activo']?.toString() ?? '1') == '1';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Editar Servicio' : 'Nuevo Servicio en Catálogo',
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
                      labelText: 'Nombre del servicio *',
                      hintText: 'Ej. Paquete Web + Hosting + Dominio',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: categoriaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Categoría',
                            hintText: 'Web, Apps, Branding, Ads',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: precioCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio base (USD) *',
                            prefixText: '\$ ',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    value: ['unico', 'mensual', 'anual'].contains(ciclo)
                        ? ciclo
                        : 'mensual',
                    decoration: const InputDecoration(
                      labelText: 'Ciclo de facturación',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'unico', child: Text('Pago único')),
                      DropdownMenuItem(
                          value: 'mensual', child: Text('Mensual')),
                      DropdownMenuItem(value: 'anual', child: Text('Anual')),
                    ],
                    onChanged: (v) =>
                        setModalState(() => ciclo = v ?? 'mensual'),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Descripción / Entregables',
                      hintText:
                          'Incluye hosting 1 año, dominio .com, 3 correos...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFFF97316),
                    title: const Text('Servicio disponible para contratación'),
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
                if (nombreCtrl.text.trim().isEmpty) return;
                Navigator.pop(ctx);
                await _guardarServicio(
                  id: isEdit ? int.tryParse(servicio['id'].toString()) : null,
                  nombre: nombreCtrl.text.trim(),
                  categoria: categoriaCtrl.text.trim().isEmpty
                      ? 'General'
                      : categoriaCtrl.text.trim(),
                  descripcion: descCtrl.text.trim(),
                  precio:
                      double.tryParse(precioCtrl.text.replaceAll(',', '.')) ??
                          0.0,
                  ciclo: ciclo,
                  activo: activo,
                );
              },
              child: Text(isEdit ? 'Guardar Cambios' : 'Crear Servicio'),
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
        onPressed: () => _abrirModalServicio(),
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Servicio',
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
                      'Catálogo de Servicios',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1D1D1F)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Crea y gestiona los servicios disponibles de La Naranja Marketing para asignar a clientes.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6E6E73)),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: _cargarServicios,
                  tooltip: 'Recargar catálogo',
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
                      : _servicios.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.layers_outlined,
                                      size: 52, color: Color(0xFF8E8E93)),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'Aún no hay servicios creados en el catálogo',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _abrirModalServicio(),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFF97316),
                                      foregroundColor: Colors.white,
                                    ),
                                    icon: const Icon(Icons.add),
                                    label: const Text('Crear primer servicio'),
                                  ),
                                ],
                              ),
                            )
                          : GridView.builder(
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 420,
                                mainAxisExtent: 225,
                                crossAxisSpacing: 18,
                                mainAxisSpacing: 18,
                              ),
                              itemCount: _servicios.length,
                              itemBuilder: (context, index) {
                                final s = _servicios[index];
                                final activo = s['activo'].toString() == '1';
                                final clientesCount = int.tryParse(
                                        s['clientes_activos']?.toString() ??
                                            '0') ??
                                    0;

                                return Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                        color: Colors.black.withOpacity(0.06)),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF7ED),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              s['categoria']?.toString() ??
                                                  'General',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFF97316),
                                              ),
                                            ),
                                          ),
                                          const Spacer(),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: activo
                                                  ? const Color(0xFFECFDF5)
                                                  : const Color(0xFFF3F4F6),
                                              borderRadius:
                                                  BorderRadius.circular(999),
                                            ),
                                            child: Text(
                                              activo ? 'Activo' : 'Inactivo',
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: activo
                                                    ? const Color(0xFF047857)
                                                    : const Color(0xFF6B7280),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        s['nombre']?.toString() ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF1D1D1F),
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Expanded(
                                        child: Text(
                                          (s['descripcion']
                                                      ?.toString()
                                                      .isNotEmpty ??
                                                  false)
                                              ? s['descripcion'].toString()
                                              : 'Sin descripción detallada.',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF6E6E73)),
                                        ),
                                      ),
                                      const Divider(height: 16),
                                      Row(
                                        children: [
                                          Text(
                                            '\$${s['precio']} / ${s['ciclo']}',
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xFF1D1D1F),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            '• $clientesCount activos',
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: Color(0xFF6E6E73)),
                                          ),
                                          const Spacer(),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 19),
                                            onPressed: () =>
                                                _abrirModalServicio(s),
                                          ),
                                          IconButton(
                                            icon: const Icon(
                                                Icons.delete_outline,
                                                size: 19,
                                                color: Colors.redAccent),
                                            onPressed: () => _eliminarServicio(
                                                int.parse(s['id'].toString())),
                                          ),
                                        ],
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
