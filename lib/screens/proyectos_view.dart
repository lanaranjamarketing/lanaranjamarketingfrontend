import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../theme/naranja_theme.dart';

class ProyectosView extends StatefulWidget {
  final int clienteId;
  const ProyectosView({super.key, required this.clienteId});

  @override
  State<ProyectosView> createState() => _ProyectosViewState();
}

class _ProyectosViewState extends State<ProyectosView> {
  static const String _apiUrl =
      'https://api.lanaranjamarketing.com/proyectos_api.php';

  int _pasoActual = 0;
  bool _cargando = false;

  // Datos del formulario
  String _tipoPromocion = 'Landing page';
  final _codigoVendedorCtrl = TextEditingController();
  final _dominioCtrl = TextEditingController();
  String _extensionSeleccionada = '.com';
  final _rubroCtrl = TextEditingController();

  Uint8List? _logoBytes;
  String? _logoNombre;

  final Map<String, TextEditingController> _seccionesCtrl = {
    'Home': TextEditingController(),
    'Nosotros': TextEditingController(),
    'Servicios': TextEditingController(),
    'Historia': TextEditingController(),
    'Contacto': TextEditingController(),
    'Mision': TextEditingController(),
    'Vision': TextEditingController(),
    'Otro': TextEditingController(),
  };

  // Respuesta del servidor
  int? _proyectoId;
  String? _logoProcesadoUrl;
  List<dynamic> _paletas = [];
  String _promptGenerado = '';
  int _disenoSeleccionado = 1;
  bool _pagado = false;

  final List<String> _extensiones = ['.com', '.org', '.online', '.app'];
  final List<String> _promociones = [
    'Landing page',
    'Web Corporativa',
    'Tienda en linea'
  ];

  Future<void> _seleccionarLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() {
        _logoBytes = result.files.single.bytes;
        _logoNombre = result.files.single.name;
      });
    }
  }

  Future<void> _guardarYProcesar() async {
    final baseDominio = _dominioCtrl.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '');
    if (baseDominio.isEmpty || _rubroCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Completa el dominio y el rubro del negocio.')),
      );
      return;
    }

    setState(() => _cargando = true);
    try {
      final req =
          http.MultipartRequest('POST', Uri.parse('$_apiUrl?action=crear'));
      req.fields['cliente_id'] = widget.clienteId.toString();
      req.fields['codigo_vendedor'] = _codigoVendedorCtrl.text.trim();
      req.fields['tipo_promocion'] = _tipoPromocion;
      req.fields['dominio'] = '$baseDominio$_extensionSeleccionada';
      req.fields['rubro'] = _rubroCtrl.text.trim();

      final Map<String, String> secMap = {};
      _seccionesCtrl.forEach((k, c) => secMap[k] = c.text.trim());
      req.fields['secciones_json'] = jsonEncode(secMap);

      if (_logoBytes != null) {
        req.files.add(http.MultipartFile.fromBytes('logo', _logoBytes!,
            filename: _logoNombre ?? 'logo.png'));
      }

      final res = await req.send();
      final body = await res.stream.bytesToString();
      final data = jsonDecode(body);

      if (res.statusCode == 200 && data['ok'] == true) {
        setState(() {
          _proyectoId = int.tryParse(data['id'].toString());
          _logoProcesadoUrl = data['logo_procesado_url'];
          _paletas = data['paletas'] ?? [];
          _promptGenerado = data['prompt_generado'] ?? '';
          _pasoActual = 3;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(data['error'] ?? 'Error al guardar el proyecto')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    } finally {
      setState(() => _cargando = false);
    }
  }

  Future<void> _actualizarEstado(String estado,
      {int? diseno, bool? pagado}) async {
    if (_proyectoId == null) return;
    await http.put(
      Uri.parse('$_apiUrl?action=estado'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': _proyectoId,
        'estado': estado,
        if (diseno != null) 'diseno_seleccionado': diseno,
        if (pagado != null) 'pagado': pagado ? 1 : 0,
      }),
    );
  }

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NaranjaTheme.backgroundLight,
      appBar:
          AppBar(title: const Text('Módulo de Proyectos • Seguimiento Web')),
      body: Stepper(
        currentStep: _pasoActual,
        onStepTapped: (i) => setState(() => _pasoActual = i),
        onStepContinue: () {
          if (_pasoActual == 2) {
            _guardarYProcesar();
          } else if (_pasoActual < 4) {
            setState(() => _pasoActual++);
          }
        },
        onStepCancel: () {
          if (_pasoActual > 0) setState(() => _pasoActual--);
        },
        steps: [
          // PASO 1: Promoción & Vendedor
          Step(
            title: const Text('1. Promoción y Vendedor'),
            isActive: _pasoActual >= 0,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 10,
                  children: _promociones.map((p) {
                    final sel = _tipoPromocion == p;
                    return ChoiceChip(
                      label: Text(p),
                      selected: sel,
                      selectedColor: NaranjaTheme.primaryOrange,
                      labelStyle: TextStyle(
                          color:
                              sel ? Colors.white : NaranjaTheme.darkCharcoal),
                      onSelected: (_) => setState(() => _tipoPromocion = p),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _codigoVendedorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Código del Vendedor (para asignar comisión)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                ),
              ],
            ),
          ),

          // PASO 2: Dominio, Rubro y Logo
          Step(
            title: const Text('2. Dominio, Rubro y Logo (1080x1080 sin fondo)'),
            isActive: _pasoActual >= 1,
            content: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dominioCtrl,
                        decoration: const InputDecoration(
                            labelText: 'Nombre del dominio (sin www)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _extensionSeleccionada,
                      items: _extensiones
                          .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold))))
                          .toList(),
                      onChanged: (v) =>
                          setState(() => _extensionSeleccionada = v ?? '.com'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _rubroCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Rubro o actividad económica'),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _seleccionarLogo,
                  icon: const Icon(Icons.upload_file),
                  label: Text(_logoNombre == null
                      ? 'Subir Logotipo'
                      : 'Logo listo: $_logoNombre'),
                ),
              ],
            ),
          ),

          // PASO 3: Secciones de la Web
          Step(
            title: const Text('3. Información de las Secciones'),
            isActive: _pasoActual >= 2,
            content: Column(
              children: _seccionesCtrl.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: entry.value,
                    maxLines: 2,
                    decoration: InputDecoration(labelText: entry.key),
                  ),
                );
              }).toList(),
            ),
          ),

          // PASO 4: Paletas extraídas, Prompt & 3 Diseños PDF
          Step(
            title: const Text('4. Paletas, Prompt y Selección de Diseño'),
            isActive: _pasoActual >= 3,
            content: _cargando
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_logoProcesadoUrl != null)
                        Text(
                            'Logo 1080x1080 procesado en servidor: $_logoProcesadoUrl',
                            style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 12),
                      const Text('3 Paletas extraídas del logo (por código):',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ..._paletas.map((pal) => Card(
                            child: ListTile(
                              title: Text(pal['nombre'] ?? ''),
                              subtitle: Row(
                                children: [
                                  pal['primario'],
                                  pal['secundario'],
                                  pal['acento']
                                ].map((hex) {
                                  return Container(
                                    width: 24,
                                    height: 24,
                                    margin:
                                        const EdgeInsets.only(right: 6, top: 4),
                                    decoration: BoxDecoration(
                                      color: _hexToColor(hex),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          )),
                      const SizedBox(height: 12),
                      const Text('Prompt generado para las 3 versiones HTML:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12)),
                        child: SelectableText(_promptGenerado,
                            style: const TextStyle(fontSize: 12)),
                      ),
                      const SizedBox(height: 16),
                      const Text('Selecciona el diseño a desarrollar:',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      Wrap(
                        spacing: 10,
                        children: [1, 2, 3].map((v) {
                          return ChoiceChip(
                            label: Text('Versión $v (PDF)'),
                            selected: _disenoSeleccionado == v,
                            onSelected: (_) {
                              setState(() => _disenoSeleccionado = v);
                              _actualizarEstado('diseno_seleccionado',
                                  diseno: v);
                            },
                          );
                        }).toList(),
                      ),
                    ],
                  ),
          ),

          // PASO 5: Pago y Publicación
          Step(
            title: const Text('5. Pago y Disponibilidad de la Web'),
            isActive: _pasoActual >= 4,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Proyecto #${_proyectoId ?? "-"} • Diseño Versión $_disenoSeleccionado seleccionado.'),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _pagado
                      ? null
                      : () async {
                          await _actualizarEstado('pagado', pagado: true);
                          setState(() => _pagado = true);
                        },
                  icon: const Icon(Icons.payment),
                  label: Text(_pagado
                      ? 'Pago confirmado ✓'
                      : 'Confirmar Pago y Continuar'),
                ),
                const SizedBox(height: 12),
                if (_pagado)
                  ElevatedButton.icon(
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    onPressed: () => _actualizarEstado('publicado'),
                    icon: const Icon(Icons.public),
                    label: const Text('Colocar Web Disponible'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
