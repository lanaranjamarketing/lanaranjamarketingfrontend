import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../theme/naranja_theme.dart';

class CrearProyectoModal extends StatefulWidget {
  final List<Map<String, dynamic>> clientes;
  final List<Map<String, dynamic>> vendedores;

  const CrearProyectoModal({
    super.key,
    required this.clientes,
    required this.vendedores,
  });

  @override
  State<CrearProyectoModal> createState() => _CrearProyectoModalState();
}

class _CrearProyectoModalState extends State<CrearProyectoModal> {
  static const String _apiUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/proyectos_api.php';

  int? _clienteId;
  String _tipoProyecto = 'Landing page';
  int? _vendedorId; // null = asignado al Admin
  String? _codigoVendedor;
  bool _guardando = false;

  final List<String> _tipos = [
    'Landing page',
    'Web Corporativa',
    'Tienda en linea',
  ];

  Future<void> _crearProyecto() async {
    if (_clienteId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Debes seleccionar un cliente.')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final res = await http.post(
        Uri.parse('$_apiUrl?action=crear'),
        body: {
          'cliente_id': _clienteId.toString(),
          'tipo_promocion': _tipoProyecto,
          'codigo_vendedor': _codigoVendedor ?? '',
          'dominio': 'pendiente.com',
          'rubro': 'Por definir',
          'secciones_json': '{}',
        },
      );
      final data = jsonDecode(res.body);
      if (res.statusCode == 200 && data['ok'] == true) {
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Error al crear proyecto')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de conexión: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NaranjaTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: const Text(
        'Crear Nuevo Proyecto',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<int>(
              value: _clienteId,
              decoration: const InputDecoration(
                labelText: 'Cliente *',
                prefixIcon: Icon(Icons.person_outline),
              ),
              items: widget.clientes
                  .map((c) => DropdownMenuItem<int>(
                        value: int.parse(c['id'].toString()),
                        child: Text('${c['nombre']} (${c['email']})'),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _clienteId = v),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _tipoProyecto,
              decoration: const InputDecoration(
                labelText: 'Tipo de Proyecto *',
                prefixIcon: Icon(Icons.web_outlined),
              ),
              items: _tipos
                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _tipoProyecto = v);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<int?>(
              value: _vendedorId,
              decoration: const InputDecoration(
                labelText: 'Vendedor Asociado',
                helperText: 'Si no seleccionas ninguno, se asigna al Admin.',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Asignado al Admin (Sin vendedor)'),
                ),
                ...widget.vendedores.map((v) => DropdownMenuItem<int?>(
                      value: int.parse(v['id'].toString()),
                      child: Text('${v['nombre']} • ${v['codigo_afiliado']}'),
                    )),
              ],
              onChanged: (v) {
                setState(() {
                  _vendedorId = v;
                  final found = widget.vendedores
                      .where((x) => int.parse(x['id'].toString()) == v);
                  _codigoVendedor =
                      found.isNotEmpty ? found.first['codigo_afiliado'] : null;
                });
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: _guardando ? null : _crearProyecto,
          icon: const Icon(Icons.add, size: 18),
          label: Text(_guardando ? 'Creando...' : 'Crear Proyecto'),
        ),
      ],
    );
  }
}
