import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import '../../theme/naranja_theme.dart';

class ProyectoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> proyecto;
  const ProyectoDetalleScreen({super.key, required this.proyecto});

  @override
  State<ProyectoDetalleScreen> createState() => _ProyectoDetalleScreenState();
}

class _ProyectoDetalleScreenState extends State<ProyectoDetalleScreen> {
  static const String _apiUrl =
      'https://api.lanaranjamarketing.com/proyectos_api.php';

  late Map<String, dynamic> _p;
  int _pasoActual = 0;
  bool _guardando = false;

  // Paso 1: Dominio, Rubro y Logo
  final _dominioCtrl = TextEditingController();
  String _extension = '.com';
  String _rubro = 'Comercio / Tienda';
  Uint8List? _logoBytes;
  String? _logoNombre;

  static const _extensiones = ['.com', '.org', '.online', '.app'];
  static const _rubros = [
    'Comercio / Tienda',
    'Restaurante / Gastronomía',
    'Salud / Clínica / Estética',
    'Inmobiliaria / Construcción',
    'Servicios Profesionales / Legal',
    'Tecnología / Software',
    'Educación / Cursos',
    'Turismo / Hotelería',
    'Otro',
  ];

  // Paso 2: Secciones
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

  int _disenoSeleccionado = 1;
  bool _pagado = false;

  @override
  void initState() {
    super.initState();
    _p = Map<String, dynamic>.from(widget.proyecto);

    // Cargar dominio existente
    final dom = (_p['dominio'] ?? '').toString();
    if (dom.isNotEmpty && dom != 'pendiente.com') {
      for (final ext in _extensiones) {
        if (dom.endsWith(ext)) {
          _extension = ext;
          _dominioCtrl.text = dom.replaceAll(ext, '');
          break;
        }
      }
    }

    // Cargar rubro
    final r = (_p['rubro'] ?? '').toString();
    if (_rubros.contains(r)) _rubro = r;

    // Cargar secciones guardadas
    if (_p['secciones_json'] != null &&
        _p['secciones_json'].toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(_p['secciones_json'].toString());
        if (decoded is Map) {
          decoded.forEach((k, v) {
            if (_seccionesCtrl.containsKey(k)) {
              _seccionesCtrl[k]!.text = v.toString();
            }
          });
        }
      } catch (_) {}
    }

    _disenoSeleccionado =
        int.tryParse((_p['diseno_seleccionado'] ?? '1').toString()) ?? 1;
    _pagado = (_p['pagado'] ?? '0').toString() == '1';

    // Ubicar automáticamente el paso según el estatus guardado
    final est = (_p['estado'] ?? 'recoleccion').toString();
    if (est == 'publicado') {
      _pasoActual = 3;
    } else if (est == 'pagado' || est == 'pendiente_pago') {
      _pasoActual = 3;
    } else if (est == 'diseno_seleccionado' || est == 'disenos_generados') {
      _pasoActual = 2;
    } else {
      _pasoActual = 0;
    }
  }

  @override
  void dispose() {
    _dominioCtrl.dispose();
    for (final c in _seccionesCtrl.values) {
      c.dispose();
    }
    super.dispose();
  }

  double get _progreso {
    switch ((_p['estado'] ?? 'recoleccion').toString()) {
      case 'publicado':
        return 1.0;
      case 'pagado':
        return 0.85;
      case 'diseno_seleccionado':
        return 0.65;
      case 'disenos_generados':
        return 0.50;
      default:
        return 0.25;
    }
  }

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

  Future<void> _guardarAvance({String? nuevoEstado, bool? pagado}) async {
    setState(() => _guardando = true);
    try {
      final res = await http.put(
        Uri.parse('$_apiUrl?action=estado'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': int.parse(_p['id'].toString()),
          if (nuevoEstado != null) 'estado': nuevoEstado,
          'diseno_seleccionado': _disenoSeleccionado,
          if (pagado != null) 'pagado': pagado ? 1 : 0,
        }),
      );
      if (res.statusCode == 200) {
        setState(() {
          if (nuevoEstado != null) _p['estado'] = nuevoEstado;
          if (pagado != null) _pagado = pagado;
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Avance guardado correctamente.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendedor = (_p['vendedor_nombre'] == null ||
            _p['vendedor_nombre'].toString().isEmpty)
        ? 'Admin'
        : _p['vendedor_nombre'].toString();
    final porcentaje = (_progreso * 100).round();

    return Scaffold(
      backgroundColor: NaranjaTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: NaranjaTheme.surfaceWhite,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: NaranjaTheme.darkCharcoal),
          onPressed: () => Navigator.of(context).pop(true),
        ),
        title: Text(
          '${_p['tipo_promocion']} • ${_p['dominio']}',
          style: const TextStyle(
            color: NaranjaTheme.darkCharcoal,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Center(
              child: Chip(
                label: Text(
                  (_p['estado'] ?? 'recoleccion').toString().toUpperCase(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                backgroundColor: _p['estado'] == 'publicado'
                    ? const Color(0xFFE8F8EE)
                    : const Color(0xFFFFF4E5),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resumen superior y barra de progreso
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Cliente: ${_p['cliente_nombre'] ?? "-"}  •  Vendedor: $vendedor',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                color: NaranjaTheme.darkCharcoal,
                              ),
                            ),
                            Text(
                              'Avance: $porcentaje%',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: NaranjaTheme.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: _progreso,
                            minHeight: 8,
                            backgroundColor: const Color(0xFFE5E7EB),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                NaranjaTheme.primaryOrange),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Formulario Multistep en pantalla completa
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: Stepper(
                    physics: const NeverScrollableScrollPhysics(),
                    currentStep: _pasoActual,
                    onStepTapped: (i) => setState(() => _pasoActual = i),
                    controlsBuilder: (context, details) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: Row(
                          children: [
                            ElevatedButton(
                              onPressed: _guardando
                                  ? null
                                  : () async {
                                      if (_pasoActual == 0) {
                                        await _guardarAvance(
                                            nuevoEstado: 'recoleccion');
                                        setState(() => _pasoActual = 1);
                                      } else if (_pasoActual == 1) {
                                        await _guardarAvance(
                                            nuevoEstado: 'disenos_generados');
                                        setState(() => _pasoActual = 2);
                                      } else if (_pasoActual == 2) {
                                        await _guardarAvance(
                                            nuevoEstado: 'diseno_seleccionado');
                                        setState(() => _pasoActual = 3);
                                      } else {
                                        await _guardarAvance(
                                            nuevoEstado: 'publicado');
                                      }
                                    },
                              child: Text(_pasoActual == 3
                                  ? 'Aprobar y Publicar Web'
                                  : 'Guardar, Aprobar y Avanzar'),
                            ),
                            const SizedBox(width: 12),
                            if (_pasoActual > 0)
                              TextButton(
                                onPressed: () =>
                                    setState(() => _pasoActual -= 1),
                                child: const Text('Paso anterior'),
                              ),
                          ],
                        ),
                      );
                    },
                    steps: [
                      // PASO 1: Dominio, Rubro y Logo
                      Step(
                        title: const Text(
                            '1. Dominio, Rubro y Logo (1080x1080 sin fondo)'),
                        isActive: _pasoActual >= 0,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _dominioCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Nombre del dominio',
                                      prefixIcon: Icon(Icons.language),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                SizedBox(
                                  width: 130,
                                  child: DropdownButtonFormField<String>(
                                    value: _extension,
                                    items: _extensiones
                                        .map((e) => DropdownMenuItem(
                                            value: e, child: Text(e)))
                                        .toList(),
                                    onChanged: (v) {
                                      if (v != null) {
                                        setState(() => _extension = v);
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              value: _rubro,
                              decoration: const InputDecoration(
                                labelText: 'Rubro / Actividad Económica',
                                prefixIcon: Icon(Icons.storefront_outlined),
                              ),
                              items: _rubros
                                  .map((r) => DropdownMenuItem(
                                      value: r, child: Text(r)))
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _rubro = v);
                              },
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _seleccionarLogo,
                              icon: const Icon(Icons.upload_file),
                              label: Text(_logoNombre == null
                                  ? 'Subir / Actualizar Logotipo'
                                  : 'Logo seleccionado: $_logoNombre'),
                            ),
                          ],
                        ),
                      ),

                      // PASO 2: Secciones
                      Step(
                        title: const Text('2. Información de las Secciones'),
                        isActive: _pasoActual >= 1,
                        content: Column(
                          children: _seccionesCtrl.entries
                              .map((e) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TextFormField(
                                      controller: e.value,
                                      maxLines: 2,
                                      decoration: InputDecoration(
                                        labelText: e.key,
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ),
                      ),

                      // PASO 3: Paletas, Prompt y Diseño
                      Step(
                        title: const Text(
                            '3. Paletas, Prompt y Selección de Diseño'),
                        isActive: _pasoActual >= 2,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Prompt generado:',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 6),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F5F7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: SelectableText(
                                _p['prompt_generado'] ??
                                    'Se generará al guardar los pasos anteriores.',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text('Selecciona el diseño aprobado:',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            Wrap(
                              spacing: 8,
                              children: [1, 2, 3]
                                  .map((v) => ChoiceChip(
                                        label: Text('Versión $v (PDF)'),
                                        selected: _disenoSeleccionado == v,
                                        onSelected: (_) => setState(
                                            () => _disenoSeleccionado = v),
                                      ))
                                  .toList(),
                            ),
                          ],
                        ),
                      ),

                      // PASO 4: Pago y Publicación
                      Step(
                        title: const Text('4. Pago y Disponibilidad de la Web'),
                        isActive: _pasoActual >= 3,
                        content: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                                'Diseño seleccionado: Versión $_disenoSeleccionado'),
                            const SizedBox(height: 12),
                            ElevatedButton.icon(
                              onPressed: _pagado
                                  ? null
                                  : () => _guardarAvance(
                                        nuevoEstado: 'pagado',
                                        pagado: true,
                                      ),
                              icon: const Icon(Icons.payment),
                              label: Text(_pagado
                                  ? 'Pago confirmado ✓'
                                  : 'Confirmar Pago'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}