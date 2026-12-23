import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class AdminServiciosView extends StatefulWidget {
  const AdminServiciosView({super.key});

  @override
  State<AdminServiciosView> createState() => _AdminServiciosViewState();
}

class _AdminServiciosViewState extends State<AdminServiciosView>
    with SingleTickerProviderStateMixin {
  static const String _baseUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/api.php';

  late TabController _tabController;
  List<Map<String, dynamic>> _tipos = [];
  List<Map<String, dynamic>> _servicios = [];
  List<Map<String, dynamic>> _promociones = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() => setState(() {}));
    _cargarTodo();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _cargarTodo() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        http.get(Uri.parse('$_baseUrl?recurso=tipos_servicio')),
        http.get(Uri.parse('$_baseUrl?recurso=servicios')),
        http.get(Uri.parse('$_baseUrl?recurso=promociones')),
      ]);

      if (results[0].statusCode == 200 &&
          results[1].statusCode == 200 &&
          results[2].statusCode == 200) {
        setState(() {
          _tipos = (jsonDecode(results[0].body) as List)
              .cast<Map<String, dynamic>>();
          _servicios = (jsonDecode(results[1].body) as List)
              .cast<Map<String, dynamic>>();
          _promociones = (jsonDecode(results[2].body) as List)
              .cast<Map<String, dynamic>>();
          _loading = false;
        });
      } else {
        setState(() {
          _error =
              'Error HTTP (${results[0].statusCode}/${results[1].statusCode}/${results[2].statusCode})';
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
    required int? tipoServicioId,
    required String descripcion,
    required List<String> incluye,
    required double precio,
    required double comisionPorcentaje,
    required int? limitePorCliente,
    required String ciclo,
    required bool activo,
  }) async {
    final payload = jsonEncode({
      if (id != null) 'id': id,
      'nombre': nombre,
      'tipo_servicio_id': tipoServicioId,
      'descripcion': descripcion,
      'incluye': incluye,
      'precio': precio,
      'comision_porcentaje': comisionPorcentaje,
      'limite_por_cliente': limitePorCliente,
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
      await _cargarTodo();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al guardar: ${res.body}'),
            backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _eliminarServicio(int id) async {
    final res =
        await http.delete(Uri.parse('$_baseUrl?recurso=servicios&id=$id'));
    if (res.statusCode == 200) await _cargarTodo();
  }

  Future<void> _guardarPromocion({
    int? id,
    required String nombre,
    required String descripcion,
    required double precioFinal,
    required double comisionPorcentaje,
    required String ciclo,
    required int? limitePorCliente,
    required int? seccionesInternas,
    required List<int> serviciosIds,
    required bool activo,
  }) async {
    final payload = jsonEncode({
      if (id != null) 'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio_final': precioFinal,
      'comision_porcentaje': comisionPorcentaje,
      'ciclo': ciclo,
      'limite_por_cliente': limitePorCliente,
      'secciones_internas': seccionesInternas,
      'servicios_ids': serviciosIds,
      'activo': activo ? 1 : 0,
    });

    final uri = id == null
        ? Uri.parse('$_baseUrl?recurso=promociones')
        : Uri.parse('$_baseUrl?recurso=promociones&id=$id');

    final res = id == null
        ? await http.post(uri,
            headers: {'Content-Type': 'application/json'}, body: payload)
        : await http.put(uri,
            headers: {'Content-Type': 'application/json'}, body: payload);

    if (res.statusCode == 200 || res.statusCode == 201) {
      await _cargarTodo();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al guardar promoción: ${res.body}'),
            backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _eliminarPromocion(int id) async {
    final res =
        await http.delete(Uri.parse('$_baseUrl?recurso=promociones&id=$id'));
    if (res.statusCode == 200) await _cargarTodo();
  }

  void _abrirModalServicio([Map<String, dynamic>? servicio]) {
    final isEdit = servicio != null;
    final nombreCtrl =
        TextEditingController(text: servicio?['nombre']?.toString() ?? '');
    final descCtrl =
        TextEditingController(text: servicio?['descripcion']?.toString() ?? '');
    final incluyeList = (servicio?['incluye'] is List)
        ? (servicio!['incluye'] as List).map((e) => e.toString()).toList()
        : <String>[];
    final incluyeCtrl = TextEditingController(text: incluyeList.join('\n'));
    final precioCtrl =
        TextEditingController(text: servicio?['precio']?.toString() ?? '');

    final double comisionOriginal = double.tryParse(
            servicio?['comision_porcentaje']
                    ?.toString()
                    .replaceAll(',', '.') ??
                '') ??
        10.0;
    final comisionCtrl = TextEditingController(
      text: isEdit ? comisionOriginal.toString() : '10',
    );

    final limiteCtrl = TextEditingController(
        text: servicio?['limite_por_cliente']?.toString() ?? '');
    int? tipoId =
        int.tryParse(servicio?['tipo_servicio_id']?.toString() ?? '') ??
            (_tipos.isNotEmpty
                ? int.tryParse(_tipos.first['id'].toString())
                : null);
    String ciclo = servicio?['ciclo']?.toString() ?? 'mensual';
    bool activo = (servicio?['activo']?.toString() ?? '1') == '1';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            isEdit ? 'Editar Servicio' : 'Nuevo Servicio',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del servicio *',
                      hintText: 'Ej. Hosting Cloud Pro',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _tipos.any((t) =>
                                  int.tryParse(t['id'].toString()) == tipoId)
                              ? tipoId
                              : null,
                          decoration: const InputDecoration(
                            labelText: 'Tipo de servicio *',
                            border: OutlineInputBorder(),
                          ),
                          items: _tipos
                              .map((t) => DropdownMenuItem<int>(
                                    value: int.parse(t['id'].toString()),
                                    child: Text(t['nombre'].toString()),
                                  ))
                              .toList(),
                          onChanged: (v) => setModalState(() => tipoId = v),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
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
                            DropdownMenuItem(
                                value: 'anual', child: Text('Anual')),
                          ],
                          onChanged: (v) =>
                              setModalState(() => ciclo = v ?? 'mensual'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: precioCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Precio (USD) *',
                            prefixText: '\$ ',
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
                            labelText: 'Comisión vendedor (%)',
                            suffixText: '%',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: limiteCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Límite / cliente',
                            hintText: 'Vacío = ilimitado',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Descripción general (opcional)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: incluyeCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText:
                          '¿Qué incluye este servicio? (1 ítem por línea)',
                      hintText:
                          'Dominio .com gratis por 1 año\nHosting NVMe 10GB\n3 correos corporativos\nCertificado SSL',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFFF97316),
                    title: const Text('Servicio activo'),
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
                final items = incluyeCtrl.text
                    .split('\n')
                    .map((e) => e.trim())
                    .where((e) => e.isNotEmpty)
                    .toList();
                final lim = int.tryParse(limiteCtrl.text.trim());
                Navigator.pop(ctx);
                await _guardarServicio(
                  id: isEdit ? int.tryParse(servicio['id'].toString()) : null,
                  nombre: nombreCtrl.text.trim(),
                  tipoServicioId: tipoId,
                  descripcion: descCtrl.text.trim(),
                  incluye: items,
                  precio:
                      double.tryParse(precioCtrl.text.replaceAll(',', '.')) ??
                          0.0,
                  comisionPorcentaje: double.tryParse(
                          comisionCtrl.text.trim().replaceAll(',', '.')) ??
                      comisionOriginal,
                  limitePorCliente: (lim != null && lim > 0) ? lim : null,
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

  void _abrirModalPromocion([Map<String, dynamic>? promo]) {
    final isEdit = promo != null;
    final nombreCtrl =
        TextEditingController(text: promo?['nombre']?.toString() ?? '');
    final descCtrl =
        TextEditingController(text: promo?['descripcion']?.toString() ?? '');
    final precioCtrl = TextEditingController(
        text: promo?['precio_final']?.toString() ?? '59.99');

    final double comisionOriginal = double.tryParse(
            promo?['comision_porcentaje']
                    ?.toString()
                    .replaceAll(',', '.') ??
                '') ??
        10.0;
    final comisionCtrl = TextEditingController(
      text: isEdit ? comisionOriginal.toString() : '10',
    );

    final limiteCtrl = TextEditingController(
        text: promo?['limite_por_cliente']?.toString() ?? '');
    final seccionesCtrl = TextEditingController(
        text: promo?['secciones_internas']?.toString() ?? '');
    String ciclo = promo?['ciclo']?.toString() ?? 'unico';
    bool activo = (promo?['activo']?.toString() ?? '1') == '1';
    final selectedIds = <int>{
      if (promo?['servicios_ids'] is List)
        ...(promo!['servicios_ids'] as List)
            .map((e) => int.tryParse(e.toString()) ?? 0)
            .where((e) => e > 0)
    };

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final sumaRegular = _servicios
              .where((s) =>
                  selectedIds.contains(int.tryParse(s['id'].toString()) ?? -1))
              .fold<double>(
                  0.0,
                  (acc, s) =>
                      acc + (double.tryParse(s['precio'].toString()) ?? 0.0));
          final precioFinalVal =
              double.tryParse(precioCtrl.text.replaceAll(',', '.')) ?? 0.0;
          final comPctVal =
              double.tryParse(comisionCtrl.text.trim().replaceAll(',', '.')) ??
                  comisionOriginal;
          final comMonto = precioFinalVal * comPctVal / 100;

          return AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Text(
              isEdit ? 'Editar Promoción' : 'Nueva Promoción / Paquete',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            content: SizedBox(
              width: 560,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la promoción *',
                        hintText: 'Ej. Promo Lanzamiento Web \$59.99',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: precioCtrl,
                            onChanged: (_) => setModalState(() {}),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Precio final (USD) *',
                              prefixText: '\$ ',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: comisionCtrl,
                            onChanged: (_) => setModalState(() {}),
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration: const InputDecoration(
                              labelText: 'Comisión vendedor (%)',
                              suffixText: '%',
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
                            controller: limiteCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Límite / cliente',
                              hintText: 'Ej. 1',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: seccionesCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Secciones Internas',
                              hintText: 'Ej. 5',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF7ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Valor regular sumado: \$${sumaRegular.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            'Comisión vendedor: \$${comMonto.toStringAsFixed(2)}',
                            style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFC2410C)),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Selecciona los servicios incluidos:',
                      style:
                          TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    if (_servicios.isEmpty)
                      const Text(
                          'Primero crea servicios en la pestaña "Servicios".',
                          style: TextStyle(color: Color(0xFF6E6E73)))
                    else
                      ..._servicios.map((s) {
                        final sid = int.parse(s['id'].toString());
                        final checked = selectedIds.contains(sid);
                        return CheckboxListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          activeColor: const Color(0xFFF97316),
                          value: checked,
                          title: Text(
                            '${s['nombre']} (\$${s['precio']})',
                            style: const TextStyle(fontSize: 13.5),
                          ),
                          onChanged: (v) {
                            setModalState(() {
                              if (v == true) {
                                selectedIds.add(sid);
                              } else {
                                selectedIds.remove(sid);
                              }
                            });
                          },
                        );
                      }),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: ['unico', 'mensual', 'anual'].contains(ciclo)
                          ? ciclo
                          : 'unico',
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
                          setModalState(() => ciclo = v ?? 'unico'),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: const Color(0xFFF97316),
                      title: const Text('Promoción activa'),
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
                  final lim = int.tryParse(limiteCtrl.text.trim());
                  final sec = int.tryParse(seccionesCtrl.text.trim());
                  Navigator.pop(ctx);
                  await _guardarPromocion(
                    id: isEdit ? int.tryParse(promo['id'].toString()) : null,
                    nombre: nombreCtrl.text.trim(),
                    descripcion: descCtrl.text.trim(),
                    precioFinal:
                        double.tryParse(precioCtrl.text.replaceAll(',', '.')) ??
                            0.0,
                    comisionPorcentaje: double.tryParse(
                            comisionCtrl.text.trim().replaceAll(',', '.')) ??
                        comisionOriginal,
                    ciclo: ciclo,
                    limitePorCliente: (lim != null && lim > 0) ? lim : null,
                    seccionesInternas: (sec != null && sec > 0) ? sec : null,
                    serviciosIds: selectedIds.toList(),
                    activo: activo,
                  );
                },
                child: Text(isEdit ? 'Guardar Promoción' : 'Crear Promoción'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esPromos = _tabController.index == 1;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            esPromos ? _abrirModalPromocion() : _abrirModalServicio(),
        backgroundColor: const Color(0xFFF97316),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          esPromos ? 'Nueva Promoción' : 'Nuevo Servicio',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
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
                      'Servicios y Promociones',
                      style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1D1D1F)),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tipos de servicio, listado de entregables, límites por cliente, paquetes y comisiones.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF6E6E73)),
                    ),
                  ],
                ),
                IconButton(
                  onPressed: _cargarTodo,
                  tooltip: 'Recargar',
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: const Color(0xFFF97316),
              unselectedLabelColor: const Color(0xFF6E6E73),
              indicatorColor: const Color(0xFFF97316),
              tabs: [
                Tab(text: 'Servicios (${_servicios.length})'),
                Tab(text: 'Promociones (${_promociones.length})'),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: _loading
                  ? const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFF97316)))
                  : _error != null
                      ? Center(
                          child: Text(_error!,
                              style: const TextStyle(color: Colors.red)))
                      : TabBarView(
                          controller: _tabController,
                          children: [
                            _buildGridServicios(),
                            _buildGridPromociones(),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridServicios() {
    if (_servicios.isEmpty) {
      return const Center(child: Text('Aún no hay servicios creados.'));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 430,
        mainAxisExtent: 310,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
      ),
      itemCount: _servicios.length,
      itemBuilder: (context, index) {
        final s = _servicios[index];
        final activo = s['activo'].toString() == '1';
        final precio = double.tryParse(s['precio']?.toString() ?? '0') ?? 0.0;
        final comPct =
            double.tryParse(s['comision_porcentaje']?.toString() ?? '0') ?? 0.0;
        final comUsd = (precio * comPct / 100).toStringAsFixed(2);
        final incluye = (s['incluye'] is List)
            ? (s['incluye'] as List).map((e) => e.toString()).toList()
            : <String>[];
        final limite = s['limite_por_cliente'];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.black.withOpacity(0.06)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF7ED),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      (s['tipo_nombre'] ?? s['categoria'] ?? 'General')
                          .toString(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF97316),
                      ),
                    ),
                  ),
                  if (limite != null && limite.toString().isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        'Máx. $limite / cliente',
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1D4ED8)),
                      ),
                    ),
                  ],
                  const Spacer(),
                  Icon(
                    Icons.circle,
                    size: 10,
                    color: activo ? const Color(0xFF10B981) : Colors.grey,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                s['nombre']?.toString() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D1D1F)),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: incluye.isNotEmpty
                    ? ListView(
                        padding: EdgeInsets.zero,
                        children: incluye
                            .take(4)
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(Icons.check_circle,
                                        size: 14, color: Color(0xFF10B981)),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        item,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            color: Color(0xFF374151)),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                            .toList(),
                      )
                    : Text(
                        (s['descripcion']?.toString().isNotEmpty ?? false)
                            ? s['descripcion'].toString()
                            : 'Sin listado de entregables.',
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 12.5, color: Color(0xFF6E6E73)),
                      ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Comisión vendedor: ${comPct.toStringAsFixed(1)}% (\$$comUsd)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC2410C),
                  ),
                ),
              ),
              const Divider(height: 16),
              Row(
                children: [
                  Text(
                    '\$${s['precio']} / ${s['ciclo']}',
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    onPressed: () => _abrirModalServicio(s),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 19, color: Colors.redAccent),
                    onPressed: () =>
                        _eliminarServicio(int.parse(s['id'].toString())),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGridPromociones() {
    if (_promociones.isEmpty) {
      return const Center(
          child: Text('Aún no hay promociones o paquetes creados.'));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 430,
        mainAxisExtent: 310,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
      ),
      itemCount: _promociones.length,
      itemBuilder: (context, index) {
        final p = _promociones[index];
        final serviciosInc = (p['servicios'] is List)
            ? (p['servicios'] as List).cast<Map<String, dynamic>>()
            : <Map<String, dynamic>>[];
        final precioReg =
            double.tryParse(p['precio_regular_sumado']?.toString() ?? '0') ??
                0.0;
        final comPct =
            double.tryParse(p['comision_porcentaje']?.toString() ?? '0') ?? 0.0;
        final comMonto =
            double.tryParse(p['comision_monto']?.toString() ?? '0') ?? 0.0;
        final secciones = p['secciones_internas'];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border:
                Border.all(color: const Color(0xFFF97316).withOpacity(0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF97316),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'PROMOCIÓN',
                      style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white),
                    ),
                  ),
                  if (secciones != null &&
                      secciones.toString().isNotEmpty &&
                      secciones.toString() != '0') ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$secciones secciones',
                        style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF374151)),
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (p['limite_por_cliente'] != null)
                    Text(
                      'Máx. ${p['limite_por_cliente']} / cliente',
                      style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1D4ED8)),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                p['nombre']?.toString() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: serviciosInc
                      .map((srv) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.layers_rounded,
                                    size: 14, color: Color(0xFFF97316)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${srv['nombre']} (\$${srv['precio']})',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12.5),
                                  ),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Comisión vendedor: ${comPct.toStringAsFixed(1)}% (\$${comMonto.toStringAsFixed(2)})',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFC2410C),
                  ),
                ),
              ),
              const Divider(height: 16),
              Row(
                children: [
                  Text(
                    '\$${p['precio_final']}',
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF97316)),
                  ),
                  if (precioReg > 0) ...[
                    const SizedBox(width: 8),
                    Text(
                      '\$${precioReg.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: Color(0xFF6E6E73),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 19),
                    onPressed: () => _abrirModalPromocion(p),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 19, color: Colors.redAccent),
                    onPressed: () =>
                        _eliminarPromocion(int.parse(p['id'].toString())),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}