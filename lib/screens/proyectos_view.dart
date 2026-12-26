import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/naranja_theme.dart';
import '../services/api_service.dart';
import 'proyectos/crear_proyecto_modal.dart';
import 'proyectos/proyecto_detalle_screen.dart';

class ProyectosView extends StatefulWidget {
  final int clienteId;
  const ProyectosView({super.key, required this.clienteId});

  @override
  State<ProyectosView> createState() => _ProyectosViewState();
}

class _ProyectosViewState extends State<ProyectosView> {
  static const String _apiUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/proyectos_api.php';

  List<Map<String, dynamic>> _proyectos = [];
  List<Map<String, dynamic>> _clientes = [];
  List<Map<String, dynamic>> _vendedores = [];
  Map<String, dynamic>? _proyectoAbierto;
  bool _cargando = true;
  String? _errorCarga;

  @override
  void initState() {
    super.initState();
    _cargarTodo();
  }

  Future<void> _cargarTodo() async {
    if (!mounted) return;
    setState(() => _cargando = true);
    _errorCarga = null;
    try {
      final resP = await http.get(Uri.parse(_apiUrl));
      if (resP.statusCode != 200) {
        throw Exception('Error HTTP ${resP.statusCode} al cargar proyectos');
      }
      final proyectos = List<Map<String, dynamic>>.from(jsonDecode(resP.body));
      final clientes = await ApiService.getClientes();
      final resV = await http.get(
        Uri.parse('${ApiService.baseUrl}/api.php?recurso=vendedores'),
      );
      if (resV.statusCode != 200) {
        throw Exception('Error HTTP ${resV.statusCode} al cargar vendedores');
      }
      final vendedores = List<Map<String, dynamic>>.from(jsonDecode(resV.body));

      if (!mounted) return;
      setState(() {
        _proyectos = proyectos;
        _clientes = clientes;
        _vendedores = vendedores;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorCarga = 'No se pudieron cargar los datos: $e';
        _cargando = false;
      });
    }
  }

  Future<void> _abrirNuevoProyecto() async {
    final creado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CrearProyectoModal(
        clientes: _clientes,
        vendedores: _vendedores,
      ),
    );
    if (creado == true) _cargarTodo();
  }

  void _verDetalleProyecto(Map<String, dynamic> p) {
    setState(() => _proyectoAbierto = p);
  }

  Widget _construirTabla(List<Map<String, dynamic>> lista) {
    if (lista.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No hay proyectos en esta sección.',
              style: TextStyle(color: NaranjaTheme.mutedSlate)),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Fecha Inicio')),
          DataColumn(label: Text('Tipo de Proyecto')),
          DataColumn(label: Text('Dominio')),
          DataColumn(label: Text('Vendedor')),
          DataColumn(label: Text('Estatus')),
          DataColumn(label: Text('Fecha Culminación')),
          DataColumn(label: Text('Acciones')),
        ],
        rows: lista.map((p) {
          final vendedor = (p['vendedor_nombre'] == null ||
                  p['vendedor_nombre'].toString().isEmpty)
              ? 'Admin'
              : p['vendedor_nombre'].toString();
          final completado = p['estado'] == 'publicado';
          final fechaInicio =
              (p['creado_en'] ?? '').toString().split(' ').first;
          final fechaFin = completado
              ? (p['actualizado_en'] ?? '').toString().split(' ').first
              : '—';

          return DataRow(
            cells: [
              DataCell(Text(fechaInicio)),
              DataCell(Text(p['tipo_promocion'] ?? '')),
              DataCell(Text(p['dominio'] ?? '')),
              DataCell(Text(vendedor)),
              DataCell(Chip(
                label: Text((p['estado'] ?? '').toString().toUpperCase(),
                    style: const TextStyle(fontSize: 11)),
                backgroundColor: completado
                    ? const Color(0xFFE8F8EE)
                    : const Color(0xFFFFF4E5),
              )),
              DataCell(Text(fechaFin)),
              DataCell(
                TextButton.icon(
                  onPressed: () => _verDetalleProyecto(p),
                  icon: const Icon(Icons.visibility_outlined, size: 18),
                  label: const Text('Ver'),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_proyectoAbierto != null) {
      final proyectoId =
          int.tryParse(_proyectoAbierto!['id']?.toString() ?? '') ?? 0;
      return ProyectoDetalleScreen(
        proyectoId: proyectoId,
        proyectoInicial: _proyectoAbierto,
        onVolver: () {
          setState(() => _proyectoAbierto = null);
          _cargarTodo();
        },
      );
    }

    final activos =
        _proyectos.where((p) => p['estado'] != 'publicado').toList();
    final completados =
        _proyectos.where((p) => p['estado'] == 'publicado').toList();

    return DefaultTabController(
      length: 2,
      child: Padding(
        padding: const EdgeInsets.all(24),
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
                      'Proyectos',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: NaranjaTheme.darkCharcoal,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Seguimiento de proyectos activos y completados',
                      style: TextStyle(
                          color: NaranjaTheme.mutedSlate, fontSize: 14),
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _abrirNuevoProyecto,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Nuevo Proyecto'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const TabBar(
              labelColor: NaranjaTheme.primaryOrange,
              unselectedLabelColor: NaranjaTheme.mutedSlate,
              indicatorColor: NaranjaTheme.primaryOrange,
              tabs: [
                Tab(text: 'Proyectos Activos'),
                Tab(text: 'Proyectos Completados'),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _errorCarga != null
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _errorCarga!,
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _cargarTodo,
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        )
                      : Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: TabBarView(
                            children: [
                              _construirTabla(activos),
                              _construirTabla(completados),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
