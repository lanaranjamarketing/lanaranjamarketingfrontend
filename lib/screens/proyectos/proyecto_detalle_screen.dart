import 'dart:convert';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'paso_1_dominio_rubro.dart';
import 'paso_2_identidad_corporativa.dart';
import 'paso_3_aprobacion.dart';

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
  static const String _hostBase =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host';
  static const String _apiBase = '$_hostBase/proyectos_api.php';

  static const int _ultimoPaso = 2;

  int _pasoActual = 0;
  bool _cargando = true;
  bool _guardando = false;
  bool _procesandoIA = false;
  double _progresoIA = 0.0;
  String _estadoIA = '';

  String _titulo = 'Proyecto';
  String _subtitulo = '';
  String _estado = 'RECOLECCION';

  final _dominioCtrl = TextEditingController();
  final _rubroCtrl = TextEditingController();
  final _descNegocioCtrl = TextEditingController();
  final _refVisualCtrl = TextEditingController();
  final _notasAprobCtrl = TextEditingController();

  String? _logoOrigUrl;
  String? _logoProcUrl;
  String? _logoSvgUrl;
  String? _logoMejoradoUrl;
  String? _logoWebUrl;
  String? _logoNegroUrl;
  String? _logoBlancoUrl;
  String? _googleFont;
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

  String? _normalizarUrl(dynamic value) {
    final s = value?.toString().trim() ?? '';
    if (s.isEmpty) return null;
    if (s.startsWith('http://') || s.startsWith('https://')) return s;
    if (s.startsWith('/')) return '$_hostBase$s';
    return '$_hostBase/$s';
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

    _logoOrigUrl = _normalizarUrl(d['logo_original_url']);
    _logoProcUrl = _normalizarUrl(d['logo_procesado_url']);
    _logoSvgUrl = _normalizarUrl(d['logo_svg_url']);
    _logoMejoradoUrl = _normalizarUrl(d['logo_mejorado_url']);
    _logoWebUrl = _normalizarUrl(d['logo_web_url']);
    _logoNegroUrl = _normalizarUrl(d['logo_negro_url']);
    _logoBlancoUrl = _normalizarUrl(d['logo_blanco_url']);

    final gf = d['google_font']?.toString().trim() ?? '';
    _googleFont = gf.isNotEmpty ? gf : null;

    final rawPal = d['paletas_colores_json'];
    if (rawPal != null && rawPal.toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPal.toString());
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          _aplicarPaletaMap(decoded.first as Map);
        }
      } catch (_) {}
    }

    final paso = int.tryParse(d['paso_actual']?.toString() ?? '0') ?? 0;
    _pasoActual = paso.clamp(0, _ultimoPaso);
  }

  void _aplicarPaletaMap(Map m) {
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

  Future<void> _cargarDetalle() async {
    try {
      final res = await http.get(
        Uri.parse('$_apiBase?action=detalle&id=${widget.proyectoId}'),
      );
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

  Future<void> _abrirUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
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
          content: Text('No se pudieron leer los bytes del archivo.'),
        ),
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
          _logoOrigUrl = _normalizarUrl(data['logo_original_url']);
          _logoProcUrl = _normalizarUrl(data['logo_procesado_url']);
          _logoSvgUrl = _normalizarUrl(data['logo_svg_url']);
          if (data['logo_base64'] != null &&
              data['logo_base64'].toString().isNotEmpty) {
            _logoPreviewBytes = base64Decode(data['logo_base64'].toString());
          }
          final paletas = data['paletas'];
          if (paletas is List && paletas.isNotEmpty && paletas.first is Map) {
            _aplicarPaletaMap(paletas.first as Map);
          }
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Logo procesado: fondo limpiado, vectorizado y paleta extraída.',
            ),
            backgroundColor: Color(0xFF047857),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data['error']?.toString() ?? 'Error HTTP ${res.statusCode}',
            ),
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

  Future<void> _embellecerConIA() async {
    setState(() {
      _procesandoIA = true;
      _progresoIA = 0.15;
      _estadoIA = '1/2 Rediseñando logo con Gemini Image...';
    });

    try {
      // PASO 1: Rediseñar / vectorizar con Gemini Image
      final res1 = await http
          .post(
            Uri.parse('$_apiBase?action=redisenar_logo_ia'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'id': widget.proyectoId}),
          )
          .timeout(const Duration(seconds: 60));

      final data1 = jsonDecode(res1.body) as Map<String, dynamic>;
      if (res1.statusCode != 200 || data1['ok'] != true) {
        throw Exception(
          data1['error']?.toString() ??
              'Error al rediseñar el logo con Gemini (HTTP ${res1.statusCode}).',
        );
      }

      if (!mounted) return;
      setState(() {
        _progresoIA = 0.55;
        _estadoIA = '2/2 Limpiando fondo, extrayendo paleta y 4 variantes...';
      });

      // PASO 2: Limpiar fondo, extraer paleta/fuente y generar las 4 variantes + SVG
      final res2 = await http
          .post(
            Uri.parse('$_apiBase?action=generar_variantes_ia'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': widget.proyectoId,
              'slug': data1['slug'],
              'redisenado_file': data1['redisenado_file'],
            }),
          )
          .timeout(const Duration(seconds: 60));

      final data2 = jsonDecode(res2.body) as Map<String, dynamic>;
      if (res2.statusCode != 200 || data2['ok'] != true) {
        throw Exception(
          data2['error']?.toString() ??
              'Error al generar las variantes (HTTP ${res2.statusCode}).',
        );
      }

      final urls = data2['urls'] as Map<String, dynamic>? ?? {};
      final paletas = data2['paletas'];

      if (!mounted) return;
      setState(() {
        _progresoIA = 1.0;
        _estadoIA = '¡Listo! Logo en alta resolución y variantes generadas.';
        _logoMejoradoUrl = _normalizarUrl(urls['logo_mejorado_url']);
        _logoWebUrl = _normalizarUrl(urls['logo_web_url']);
        _logoNegroUrl = _normalizarUrl(urls['logo_negro_url']);
        _logoBlancoUrl = _normalizarUrl(urls['logo_blanco_url']);
        _logoSvgUrl = _normalizarUrl(urls['logo_svg_url']) ?? _logoSvgUrl;
        final gf = urls['google_font']?.toString().trim() ?? '';
        _googleFont = gf.isNotEmpty ? gf : _googleFont;
        if (paletas is List && paletas.isNotEmpty && paletas.first is Map) {
          _aplicarPaletaMap(paletas.first as Map);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Logo embellecido con IA. Google Font sugerida: ${_googleFont ?? "Poppins"}',
          ),
          backgroundColor: const Color(0xFF047857),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al conectar con Gemini: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _procesandoIA = false;
          _progresoIA = 0.0;
          _estadoIA = '';
        });
      }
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

      final esAprobacion = _pasoActual == _ultimoPaso;
      final siguientePaso = esAprobacion ? _ultimoPaso : _pasoActual + 1;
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
          if (esAprobacion) 'estado': 'APROBADO',
        }),
      );

      if (res.statusCode == 200) {
        setState(() {
          _pasoActual = siguientePaso;
          if (esAprobacion) _estado = 'APROBADO';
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
        return Paso1DatosProyecto(
          dominioCtrl: _dominioCtrl,
          rubroCtrl: _rubroCtrl,
          descNegocioCtrl: _descNegocioCtrl,
          refVisualCtrl: _refVisualCtrl,
        );
      case 1:
        return Paso2IdentidadCorporativa(
          guardando: _guardando,
          procesandoIA: _procesandoIA,
          progresoIA: _progresoIA,
          estadoIA: _estadoIA,
          logoPreviewBytes: _logoPreviewBytes,
          logoOrigUrl: _logoOrigUrl,
          logoProcUrl: _logoProcUrl,
          logoSvgUrl: _logoSvgUrl,
          logoMejoradoUrl: _logoMejoradoUrl,
          logoWebUrl: _logoWebUrl,
          logoNegroUrl: _logoNegroUrl,
          logoBlancoUrl: _logoBlancoUrl,
          googleFont: _googleFont,
          hexCtrls: _hexCtrls,
          onSubirYVectorizar: _subirYVectorizarLogo,
          onEmbellecerIA: _embellecerConIA,
          onAbrirUrl: _abrirUrl,
          onColorChanged: (i, v) => setState(() => _paletaHex[i] = v.trim()),
        );
      default:
        return Paso3Aprobacion(notasAprobCtrl: _notasAprobCtrl);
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
            Text(
              _titulo,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              _subtitulo,
              style: const TextStyle(fontSize: 12, color: Color(0xFF6E6E73)),
            ),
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
              child: CircularProgressIndicator(color: Color(0xFFF97316)),
            )
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      _botonPaso(0, 'Datos del Proyecto'),
                      const SizedBox(width: 8),
                      _botonPaso(1, 'Identidad Corporativa (Logo y Paleta)'),
                      const SizedBox(width: 8),
                      _botonPaso(2, 'Aprobación'),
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
                        border: Border.all(
                            color: Colors.black.withValues(alpha: 0.05)),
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
                        label: Text(
                          _pasoActual == _ultimoPaso
                              ? 'Aprobar y Guardar'
                              : 'Guardar y Continuar →',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}