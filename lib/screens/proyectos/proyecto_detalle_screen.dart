import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ProyectoDetalleScreen extends StatefulWidget {
  final int proyectoId;
  final Map<String, dynamic>? proyectoInicial;
  final VoidCallback? onVolver;

  const ProyectoDetalleScreen({
    super.key,
    required this.proyectoId,
    this.proyectoInicial,
    this.onVolver,
  });

  @override
  State<ProyectoDetalleScreen> createState() => _ProyectoDetalleScreenState();
}

class _ProyectoDetalleScreenState extends State<ProyectoDetalleScreen> {
  static const String _apiBase =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/proyectos_api.php';

  int _pasoActual = 0;
  bool _cargando = true;
  bool _guardando = false;

  String _titulo = 'Proyecto';
  String _subtitulo = '';
  String _estado = 'RECOLECCION';

  final _dominioCtrl = TextEditingController();
  final _rubroCtrl = TextEditingController();
  final _descNegocioCtrl = TextEditingController();
  final _refVisualCtrl = TextEditingController();
  final _notasAprobCtrl = TextEditingController();

  String? _logoProcUrl;
  String? _logoSvgUrl;
  Uint8List? _logoPreviewBytes;

  final List<String> _paletaHex = ['#F97316', '#1D1D1F', '#F59E0B', '#F5F5F7'];
  late final List<TextEditingController> _hexCtrls;

  @override
  void initState() {
    super.initState();
    _hexCtrls = _paletaHex.map((h) => TextEditingController(text: h)).toList();
    if (widget.proyectoInicial != null) {
      _aplicarDatos(widget.proyectoInicial!);
    }
    _cargarDetalle();
  }

  @override
  void dispose() {
    _dominioCtrl.dispose();
    _rubroCtrl.dispose();
    _descNegocioCtrl.dispose();
    _refVisualCtrl.dispose();
    _notasAprobCtrl.dispose();
    for (final c in _hexCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _aplicarDatos(Map<String, dynamic> d) {
    final serv = (d['servicio_nombre'] ?? 'Web Corporativa').toString();
    final dom = (d['dominio'] ?? '').toString();
    _titulo = dom.isNotEmpty ? '$serv • $dom' : serv;
    _subtitulo =
        'Cliente: ${d['cliente_nombre'] ?? 'Prueba'} • Vendedor: ${d['vendedor_nombre'] ?? 'Admin'}';
    _estado = (d['estado'] ?? 'RECOLECCION').toString().toUpperCase();

    _dominioCtrl.text = dom;
    _rubroCtrl.text = (d['rubro'] ?? '').toString();
    _descNegocioCtrl.text = (d['descripcion_negocio'] ?? '').toString();
    _refVisualCtrl.text = (d['referencia_visual'] ?? '').toString();
    _notasAprobCtrl.text = (d['notas_aprobacion'] ?? '').toString();

    _logoProcUrl = d['logo_procesado_url']?.toString();
    _logoSvgUrl = d['logo_svg_url']?.toString();

    final rawPal = d['paletas_colores_json'];
    if (rawPal != null && rawPal.toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPal.toString());
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          final m = decoded.first as Map;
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
      } catch (_) {}
    }

    final paso = int.tryParse(d['paso_actual']?.toString() ?? '0') ?? 0;
    _pasoActual = paso.clamp(0, 3);
  }

  Future<void> _cargarDetalle() async {
    try {
      final res = await http
          .get(Uri.parse('$_apiBase?action=detalle&id=${widget.proyectoId}'));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        if (mounted) {
          setState(() {
            _aplicarDatos(data);
            _cargando = false;
          });
        }
      } else {
        if (mounted) setState(() => _cargando = false);
      }
    } catch (_) {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Color _parseHex(String hex) {
    final limpio = hex.replaceAll('#', '').trim();
    if (limpio.length == 6) {
      final val = int.tryParse('FF$limpio', radix: 16);
      if (val != null) return Color(val);
    }
    return const Color(0xFFF97316);
  }

  Future<void> _subirYVectorizarLogo() async {
    final pick = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (pick == null || pick.files.isEmpty) return;

    final file = pick.files.first;
    if (file.bytes == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No se pudieron leer los bytes del archivo.')),
      );
      return;
    }

    setState(() => _guardando = true);
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$_apiBase?action=procesar_logo'),
      );
      req.fields['id'] = widget.proyectoId.toString();
      req.files.add(
        http.MultipartFile.fromBytes(
          'logo',
          file.bytes!,
          filename: file.name,
        ),
      );

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 200 && data['ok'] == true) {
        setState(() {
          _logoProcUrl = data['logo_procesado_url']?.toString();
          _logoSvgUrl = data['logo_svg_url']?.toString();
          if (data['logo_base64'] != null &&
              data['logo_base64'].toString().isNotEmpty) {
            _logoPreviewBytes = base64Decode(data['logo_base64'].toString());
          }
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
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Logo procesado: fondo limpiado, vectorizado y paleta extraída.'),
            backgroundColor: Color(0xFF047857),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                data['error']?.toString() ?? 'Error HTTP ${res.statusCode}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al subir logo: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _guardarYContinuar() async {
    setState(() => _guardando = true);
    try {
      final paletasJson = jsonEncode([
        {
          'nombre': 'Paleta Personalizada',
          'primario': _hexCtrls[0].text.trim(),
          'secundario': _hexCtrls[1].text.trim(),
          'acento': _hexCtrls[2].text.trim(),
          'fondo': _hexCtrls[3].text.trim(),
        }
      ]);

      final siguientePaso = (_pasoActual < 3) ? _pasoActual + 1 : 3;
      final res = await http.post(
        Uri.parse('$_apiBase?action=guardar_paso'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': widget.proyectoId,
          'dominio': _dominioCtrl.text.trim(),
          'rubro': _rubroCtrl.text.trim(),
          'descripcion_negocio': _descNegocioCtrl.text.trim(),
          'referencia_visual': _refVisualCtrl.text.trim(),
          'paletas_colores_json': paletasJson,
          'notas_aprobacion': _notasAprobCtrl.text.trim(),
          'paso_actual': siguientePaso,
          if (_pasoActual == 3) 'estado': 'APROBADO',
        }),
      );

      if (res.statusCode == 200) {
        setState(() {
          _pasoActual = siguientePaso;
          if (_pasoActual == 3) _estado = 'APROBADO';
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cambios guardados correctamente'),
            backgroundColor: Color(0xFF047857),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar: ${res.body}')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error de red: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Widget _botonPaso(int index, String texto) {
    final activo = _pasoActual == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _pasoActual = index),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: activo ? const Color(0xFFF97316) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: activo ? const Color(0xFFF97316) : const Color(0xFFFED7AA),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 11,
                backgroundColor:
                    activo ? Colors.white : const Color(0xFFF97316),
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: activo ? const Color(0xFFF97316) : Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  texto,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: activo ? Colors.white : const Color(0xFF1D1D1F),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contenidoPaso() {
    switch (_pasoActual) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('1. Dominio y Rubro del Proyecto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dominioCtrl,
              decoration: const InputDecoration(
                labelText: 'Dominio del sitio web',
                hintText: 'Ej. lachamba.com',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _rubroCtrl,
              decoration: const InputDecoration(
                labelText: 'Rubro o industria',
                hintText: 'Ej. Restaurante, Clínica, Tienda online',
              ),
            ),
          ],
        );

      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('2. Negocio y Referencia Visual',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descNegocioCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Descripción del negocio',
                hintText:
                    '¿Qué vende el cliente y cuál es su público objetivo?',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _refVisualCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Referencias visuales / Estilo deseado',
                hintText:
                    'Enlaces de inspiración o estilo (minimalista, corporativo, etc.)',
              ),
            ),
          ],
        );

      case 2:
        final etiquetas = ['Primario', 'Secundario', 'Acento', 'Fondo'];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                '3. Logo Vectorizado (PNG sin fondo) y Paleta de Colores',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: _guardando ? null : _subirYVectorizarLogo,
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(_guardando
                      ? 'Procesando logo...'
                      : (_logoPreviewBytes == null && _logoProcUrl == null)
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
            const SizedBox(height: 22),
            Wrap(
              spacing: 28,
              runSpacing: 20,
              crossAxisAlignment: WrapCrossAlignment.start,
              children: [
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
                        color: const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.black12),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: _logoPreviewBytes != null
                            ? Image.memory(_logoPreviewBytes!,
                                fit: BoxFit.contain)
                            : (_logoProcUrl != null && _logoProcUrl!.isNotEmpty)
                                ? Image.network(
                                    _logoProcUrl!,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Center(
                                      child: Text(
                                        'No se pudo cargar\nla vista previa',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.black45),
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
                    ),
                  ],
                ),
                SizedBox(
                  width: 440,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Paleta de colores extraída (editable):',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 10),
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
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 14,
                        runSpacing: 12,
                        children: List.generate(4, (i) {
                          return SizedBox(
                            width: 210,
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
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

      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('4. Revisión y Aprobación Final',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notasAprobCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notas o comentarios de aprobación',
                hintText:
                    'Observaciones finales antes de pasar a desarrollo...',
              ),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: widget.onVolver == null
            ? null
            : IconButton(
                tooltip: 'Volver',
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onVolver,
              ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titulo,
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text(_subtitulo,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6E6E73))),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Text(
                  _estado,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1D1D1F),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFF97316)))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      _botonPaso(0, 'Dominio y Rubro'),
                      const SizedBox(width: 8),
                      _botonPaso(1, 'Negocio y Visual'),
                      const SizedBox(width: 8),
                      _botonPaso(2, 'Logo y Paleta'),
                      const SizedBox(width: 8),
                      _botonPaso(3, 'Aprobación'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: Colors.black.withOpacity(0.05)),
                      ),
                      child: SingleChildScrollView(child: _contenidoPaso()),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton.icon(
                        onPressed: _pasoActual > 0
                            ? () => setState(() => _pasoActual--)
                            : null,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Paso anterior'),
                      ),
                      ElevatedButton.icon(
                        onPressed: _guardando ? null : _guardarYContinuar,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF97316),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.save_outlined),
                        label: Text(_pasoActual == 3
                            ? 'Aprobar y Guardar'
                            : 'Guardar y Continuar →'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
