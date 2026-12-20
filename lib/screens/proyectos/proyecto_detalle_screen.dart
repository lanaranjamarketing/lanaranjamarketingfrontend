import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../theme/naranja_theme.dart';

class ProyectoDetalleScreen extends StatefulWidget {
  final Map<String, dynamic> proyecto;
  final VoidCallback onVolver;

  const ProyectoDetalleScreen({
    super.key,
    required this.proyecto,
    required this.onVolver,
  });

  @override
  State<ProyectoDetalleScreen> createState() => _ProyectoDetalleScreenState();
}

class _ProyectoDetalleScreenState extends State<ProyectoDetalleScreen> {
  static const String _apiUrl =
      'https://api.lanaranjamarketing.com/proyectos_api.php';

  late Map<String, dynamic> _p;
  int _pasoActual = 0; // 0..3 -> Pasos 1,2,3,4
  bool _guardando = false;

  // Paso 1: Dominio y Rubro
  final _dominioCtrl = TextEditingController();
  String _extension = '.com';
  String _rubro = 'Comercio / Tienda';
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

  // Paso 2: Descripción del negocio y deseo visual (máx 2 campos)
  final _descNegocioCtrl = TextEditingController();
  final _deseoVisualCtrl = TextEditingController();

  // Paso 3: Logo vectorizado y paleta editable (hex)
  String? _logoSvgUrl;
  String? _logoProcUrl;
  List<String> _paletaHex = ['#F97316', '#1D1D1F', '#F59E0B', '#F5F5F7'];
  late List<TextEditingController> _hexCtrls;

  // Paso 4: Diseño, Pago y Publicación
  int _disenoSeleccionado = 1;
  bool _pagado = false;

  @override
  void initState() {
    super.initState();
    _p = Map<String, dynamic>.from(widget.proyecto);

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

    final r = (_p['rubro'] ?? '').toString();
    if (_rubros.contains(r)) _rubro = r;

    _descNegocioCtrl.text = (_p['descripcion_negocio'] ?? '').toString();
    _deseoVisualCtrl.text = (_p['deseo_visual'] ?? '').toString();

    _logoSvgUrl = _p['logo_svg_url']?.toString();
    _logoProcUrl = _p['logo_procesado_url']?.toString();

    // Cargar paleta guardada si existe
    if (_p['paletas_colores_json'] != null &&
        _p['paletas_colores_json'].toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(_p['paletas_colores_json'].toString());
        if (decoded is List && decoded.isNotEmpty) {
          if (decoded.first is String) {
            _paletaHex = List<String>.from(decoded);
          } else if (decoded.first is Map) {
            final m = decoded.first as Map;
            _paletaHex = [
              (m['primario'] ?? '#F97316').toString(),
              (m['secundario'] ?? '#1D1D1F').toString(),
              (m['acento'] ?? '#F59E0B').toString(),
              (m['fondo'] ?? '#F5F5F7').toString(),
            ];
          }
        }
      } catch (_) {}
    }

    _hexCtrls = _paletaHex.map((h) => TextEditingController(text: h)).toList();
    _disenoSeleccionado =
        int.tryParse((_p['diseno_seleccionado'] ?? '1').toString()) ?? 1;
    _pagado = (_p['pagado'] ?? '0').toString() == '1';
  }

  @override
  void dispose() {
    _dominioCtrl.dispose();
    _descNegocioCtrl.dispose();
    _deseoVisualCtrl.dispose();
    for (final c in _hexCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  Color _parseHex(String hex) {
    final clean = hex.replaceAll('#', '').trim();
    if (clean.length == 6) {
      final val = int.tryParse('FF$clean', radix: 16);
      if (val != null) return Color(val);
    }
    return const Color(0xFFF97316);
  }

  Future<void> _guardarDatos(Map<String, dynamic> payload) async {
    setState(() => _guardando = true);
    try {
      payload['id'] = int.parse(_p['id'].toString());
      final res = await http.put(
        Uri.parse('$_apiUrl?action=guardar_paso'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      );
      if (res.statusCode == 200) {
        setState(() {
          payload.forEach((k, v) {
            if (k != 'id') _p[k] = v;
          });
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Guardado correctamente.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _subirYVectorizarLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return;

    setState(() => _guardando = true);
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$_apiUrl?action=procesar_logo'),
      );
      req.fields['id'] = _p['id'].toString();
      req.files.add(http.MultipartFile.fromBytes(
        'logo',
        result.files.single.bytes!,
        filename: result.files.single.name,
      ));

      final res = await req.send();
      final body = await res.stream.bytesToString();
      final data = jsonDecode(body);

      if (res.statusCode == 200 && data['ok'] == true) {
        setState(() {
          _logoSvgUrl = data['logo_svg_url'];
          _logoProcUrl = data['logo_procesado_url'];
          final paletas = data['paletas'];
          if (paletas is List && paletas.isNotEmpty && paletas.first is Map) {
            final m = paletas.first as Map;
            final nuevos = [
              (m['primario'] ?? '#F97316').toString(),
              (m['secundario'] ?? '#1D1D1F').toString(),
              (m['acento'] ?? '#F59E0B').toString(),
              (m['fondo'] ?? '#F5F5F7').toString(),
            ];
            for (int i = 0; i < 4; i++) {
              _paletaHex[i] = nuevos[i];
              _hexCtrls[i].text = nuevos[i];
            }
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error al procesar logo: $e')));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _barraPasosSuperior() {
    final titulos = [
      'Dominio y Rubro',
      'Negocio y Visual',
      'Logo y Paleta',
      'Aprobación'
    ];
    return Row(
      children: List.generate(4, (i) {
        final activo = _pasoActual == i;
        final completado = i < _pasoActual;
        return Expanded(
          child: InkWell(
            onTap: () => setState(() => _pasoActual = i),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              margin: EdgeInsets.only(right: i < 3 ? 10 : 0),
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: activo
                    ? NaranjaTheme.primaryOrange
                    : (completado ? const Color(0xFFFFF4E5) : Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: activo || completado
                      ? NaranjaTheme.primaryOrange
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: activo
                        ? Colors.white
                        : (completado
                            ? NaranjaTheme.primaryOrange
                            : const Color(0xFFE5E7EB)),
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: activo
                            ? NaranjaTheme.primaryOrange
                            : (completado ? Colors.white : Colors.black54),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      titulos[i],
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color:
                            activo ? Colors.white : NaranjaTheme.darkCharcoal,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _contenidoPaso() {
    switch (_pasoActual) {
      // PASO 1
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('1. Dominio y Rubro',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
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
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _extension = v);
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
                  .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _rubro = v);
              },
            ),
          ],
        );

      // PASO 2: 2 campos (Descripción del negocio y deseo visual)
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('2. Descripción del Negocio y Estilo Visual',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descNegocioCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Descripción del negocio',
                hintText:
                    '¿Qué ofrece tu negocio, a quién va dirigido y cuál es tu propuesta de valor?',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _deseoVisualCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: '¿Qué deseas visualmente en la web?',
                hintText:
                    'Ej. estilo minimalista moderno, tarjetas limpias, secciones que no pueden faltar, referencias...',
              ),
            ),
          ],
        );

// PASO 3: Logo PNG sin fondo vectorizado + Vista previa + Paleta editable hex
      case 2:
        final etiquetas = ['Primario', 'Secundario', 'Acento', 'Fondo'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('3. Logo Vectorizado (PNG sin fondo) y Paleta de Colores',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: _guardando ? null : _subirYVectorizarLogo,
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(_logoProcUrl == null
                      ? 'Subir y Procesar Logo (Sin Fondo)'
                      : 'Reemplazar y Volver a Procesar'),
                ),
                if (_logoProcUrl != null && _logoProcUrl!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse(_logoProcUrl!)),
                    icon: const Icon(Icons.download),
                    label: const Text('Descargar PNG sin fondo (1080x1080)'),
                  ),
                if (_logoSvgUrl != null && _logoSvgUrl!.isNotEmpty)
                  OutlinedButton.icon(
                    onPressed: () => launchUrl(Uri.parse(_logoSvgUrl!)),
                    icon: const Icon(Icons.code),
                    label: const Text('Descargar SVG'),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Vista previa lado a lado: Logo modificado + Paleta extraída
            Wrap(
              spacing: 24,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
                // Tarjeta de Vista Previa del Logo PNG sin fondo
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Vista previa del logo modificado (sin fondo):',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 240,
                      height: 240,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: (_logoProcUrl != null && _logoProcUrl!.isNotEmpty)
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.network(
                                _logoProcUrl!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text(
                                    'No se pudo cargar\nla vista previa',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.black45),
                                  ),
                                ),
                              ),
                            )
                          : const Center(
                              child: Text(
                                'Sube un logo para ver\nla vista previa aquí',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: Colors.black45),
                              ),
                            ),
                    ),
                  ],
                ),

                // Vista previa de la Paleta de colores editable
                SizedBox(
                  width: 420,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Paleta de colores extraída (editable):',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
                      // Barra visual de la paleta completa
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Row(
                          children: List.generate(4, (i) {
                            return Expanded(
                              child: Container(
                                height: 32,
                                color: _parseHex(_hexCtrls[i].text),
                              ),
                            );
                          }),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        children: List.generate(4, (i) {
                          return SizedBox(
                            width: 195,
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: _parseHex(_hexCtrls[i].text),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: Colors.black12),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: TextFormField(
                                    controller: _hexCtrls[i],
                                    decoration: InputDecoration(
                                      labelText: etiquetas[i],
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      setState(() => _paletaHex[i] = v.trim());
                                    },
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );

      // PASO 4: Selección de diseño, pago y publicación
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('4. Aprobación, Pago y Publicación',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            const Text('Selecciona el diseño aprobado:',
                style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              children: [1, 2, 3]
                  .map((v) => ChoiceChip(
                        label: Text('Versión $v (PDF)'),
                        selected: _disenoSeleccionado == v,
                        onSelected: (_) =>
                            setState(() => _disenoSeleccionado = v),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: _pagado
                  ? null
                  : () => _guardarDatos({'estado': 'pagado', 'pagado': 1}),
              icon: const Icon(Icons.payment),
              label: Text(_pagado ? 'Pago confirmado ✓' : 'Confirmar Pago'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vendedor = (_p['vendedor_nombre'] == null ||
            _p['vendedor_nombre'].toString().isEmpty)
        ? 'Admin'
        : _p['vendedor_nombre'].toString();

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado dentro del área derecha (NO oculta el menú izquierdo)
          Row(
            children: [
              IconButton(
                onPressed: widget.onVolver,
                icon: const Icon(Icons.arrow_back_rounded),
                tooltip: 'Volver al listado',
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_p['tipo_promocion']} • ${_p['dominio']}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: NaranjaTheme.darkCharcoal,
                      ),
                    ),
                    Text(
                      'Cliente: ${_p['cliente_nombre'] ?? "-"}  •  Vendedor: $vendedor',
                      style: const TextStyle(
                          fontSize: 13, color: NaranjaTheme.mutedSlate),
                    ),
                  ],
                ),
              ),
              Chip(
                label: Text(
                  (_p['estado'] ?? 'recoleccion').toString().toUpperCase(),
                  style: const TextStyle(
                      fontSize: 11, fontWeight: FontWeight.w700),
                ),
                backgroundColor: _p['estado'] == 'publicado'
                    ? const Color(0xFFE8F8EE)
                    : const Color(0xFFFFF4E5),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Indicador de pasos (1, 2, 3, 4) en la parte superior
          _barraPasosSuperior(),
          const SizedBox(height: 18),

          // Contenido del paso actual
          Expanded(
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(child: _contenidoPaso()),
                    ),
                    const Divider(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: _pasoActual > 0
                              ? () => setState(() => _pasoActual--)
                              : widget.onVolver,
                          child: Text(_pasoActual > 0
                              ? '← Paso anterior'
                              : '← Volver a Proyectos'),
                        ),
                        ElevatedButton.icon(
                          onPressed: _guardando
                              ? null
                              : () async {
                                  if (_pasoActual == 0) {
                                    await _guardarDatos({
                                      'dominio':
                                          '${_dominioCtrl.text.trim().toLowerCase()}$_extension',
                                      'rubro': _rubro,
                                      'estado': 'recoleccion',
                                    });
                                    setState(() => _pasoActual = 1);
                                  } else if (_pasoActual == 1) {
                                    await _guardarDatos({
                                      'descripcion_negocio':
                                          _descNegocioCtrl.text.trim(),
                                      'deseo_visual':
                                          _deseoVisualCtrl.text.trim(),
                                    });
                                    setState(() => _pasoActual = 2);
                                  } else if (_pasoActual == 2) {
                                    final listaHex = _hexCtrls
                                        .map((c) => c.text.trim())
                                        .toList();
                                    await _guardarDatos({
                                      'paletas_colores_json':
                                          jsonEncode(listaHex),
                                    });
                                    setState(() => _pasoActual = 3);
                                  } else {
                                    await _guardarDatos({
                                      'diseno_seleccionado':
                                          _disenoSeleccionado,
                                      'estado': 'publicado',
                                    });
                                  }
                                },
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: Text(_pasoActual == 3
                              ? 'Guardar y Publicar Web'
                              : 'Guardar y Continuar →'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
