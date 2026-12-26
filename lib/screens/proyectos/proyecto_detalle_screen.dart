import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'paso_1_dominio_rubro.dart';
import 'paso_2_identidad_corporativa.dart';
import 'paso_4_homepages.dart';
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

  static const int _ultimoPaso = 4;

  int _pasoActual = 0;
  bool _cargando = true;
  bool _guardando = false;
  bool _generandoHomepages = false;
  String? _subiendoTipo;

  String _titulo = 'Proyecto';
  String _subtitulo = '';
  String _estado = 'RECOLECCION';

  final _dominioCtrl = TextEditingController();
  final _rubroCtrl = TextEditingController();
  final _descNegocioCtrl = TextEditingController();
  final _refVisualCtrl = TextEditingController();
  final _notasAprobCtrl = TextEditingController();
  final _googleFontCtrl = TextEditingController();

  // Paso 3: Secciones internas e información corporativa
  int _maxSecciones = 5;
  final List<TextEditingController> _seccionesCtrls = [];
  final _misionCtrl = TextEditingController();
  final _visionCtrl = TextEditingController();
  final _historiaCtrl = TextEditingController();
  final _quienesSomosCtrl = TextEditingController();

  // Paso 4: Opciones de Homepage generadas con Gemini
  List<Map<String, dynamic>> _homepageOpciones = [];
  int? _homepageSeleccionada;

  String? _logoOrigUrl;
  String? _logoProcUrl;
  String? _logoSvgUrl;
  String? _logoMejoradoUrl;
  String? _logoWebUrl;
  String? _logoNegroUrl;
  String? _logoBlancoUrl;

  final List<String> _paletaHex = ['#F97316', '#1D1D1F', '#F59E0B', '#F5F5F7'];
  late final List<TextEditingController> _hexCtrls;

  @override
  void initState() {
    super.initState();
    _hexCtrls = _paletaHex.map((h) => TextEditingController(text: h)).toList();
    _cargarSeccionesPorDefecto();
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
    _googleFontCtrl.dispose();
    _misionCtrl.dispose();
    _visionCtrl.dispose();
    _historiaCtrl.dispose();
    _quienesSomosCtrl.dispose();
    for (final c in _seccionesCtrls) {
      c.dispose();
    }
    for (final c in _hexCtrls) {
      c.dispose();
    }
    super.dispose();
  }

  void _limpiarSeccionesCtrls() {
    for (final c in _seccionesCtrls) {
      c.dispose();
    }
    _seccionesCtrls.clear();
  }

  void _cargarSeccionesPorDefecto() {
    _limpiarSeccionesCtrls();
    _seccionesCtrls.add(TextEditingController(text: 'Home'));
    _seccionesCtrls.add(TextEditingController(text: 'Contacto'));
  }

  void _agregarSeccion() {
    if (_seccionesCtrls.length >= _maxSecciones) return;
    setState(() {
      _seccionesCtrls.add(TextEditingController(text: ''));
    });
  }

  void _eliminarSeccion(int index) {
    if (_seccionesCtrls.length <= 1) return;
    setState(() {
      final ctrl = _seccionesCtrls.removeAt(index);
      ctrl.dispose();
    });
  }

  void _reordenarSecciones(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _seccionesCtrls.removeAt(oldIndex);
      _seccionesCtrls.insert(newIndex, item);
    });
  }

  String? _normalizarUrl(dynamic value) {
    final s = value?.toString().trim() ?? '';
    if (s.isEmpty) return null;

    // Si es una imagen subida, usa el proxy /uploads/ del frontend para evitar bloqueo CORS
    final idxUploads = s.indexOf('/uploads/');
    if (idxUploads != -1) {
      return s.substring(idxUploads);
    }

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
    _googleFontCtrl.text = (d['google_font'] ?? '').toString().trim();

    // Límite de secciones según el plan/promoción
    final maxSec = int.tryParse(
          (d['max_secciones'] ?? d['secciones_internas'] ?? '').toString(),
        ) ??
        0;
    if (maxSec > 0) _maxSecciones = maxSec;

    // Información corporativa opcional
    _misionCtrl.text = (d['mision'] ?? '').toString();
    _visionCtrl.text = (d['vision'] ?? '').toString();
    _historiaCtrl.text = (d['historia'] ?? '').toString();
    _quienesSomosCtrl.text = (d['quienes_somos'] ?? '').toString();

    // Secciones guardadas o por defecto (Home y Contacto)
    final rawSec = d['secciones_json'];
    if (rawSec != null && rawSec.toString().trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawSec.toString());
        if (decoded is List && decoded.isNotEmpty) {
          _limpiarSeccionesCtrls();
          for (final item in decoded) {
            final nombre = item is Map
                ? (item['nombre'] ?? '').toString()
                : item.toString();
            _seccionesCtrls.add(TextEditingController(text: nombre));
          }
        }
      } catch (_) {}
    } else if (_seccionesCtrls.isEmpty) {
      _cargarSeccionesPorDefecto();
    }

    // Opciones de Homepage (Paso 4)
    final rawHp = d['homepage_opciones_json'];
    if (rawHp != null && rawHp.toString().trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawHp.toString());
        if (decoded is List) {
          _homepageOpciones = decoded
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        }
      } catch (_) {}
    }
    _homepageSeleccionada =
        int.tryParse(d['homepage_seleccionada']?.toString() ?? '');

    _logoOrigUrl = _normalizarUrl(d['logo_original_url']);
    _logoProcUrl = _normalizarUrl(d['logo_procesado_url']);
    _logoSvgUrl = _normalizarUrl(d['logo_svg_url']);
    _logoMejoradoUrl = _normalizarUrl(d['logo_mejorado_url']);
    _logoWebUrl = _normalizarUrl(d['logo_web_url']);
    _logoNegroUrl = _normalizarUrl(d['logo_negro_url']);
    _logoBlancoUrl = _normalizarUrl(d['logo_blanco_url']);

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

  Future<void> _generarHomepages() async {
    setState(() => _generandoHomepages = true);
    try {
      final res = await http.post(
        Uri.parse('$_apiBase?action=generar_homepages'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': widget.proyectoId}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (res.statusCode == 200 && data['ok'] == true) {
        final lista = (data['opciones'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
        if (mounted) {
          setState(() {
            _homepageOpciones = lista;
            _homepageSeleccionada = null;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('3 opciones de Homepage generadas y guardadas.'),
              backgroundColor: Color(0xFF047857),
            ),
          );
        }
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
          content: Text('Error al generar homepages: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _generandoHomepages = false);
    }
  }

  Future<void> _subirVarianteLogo(String tipo) async {
    final esSvg = tipo == 'svg';
    final pick = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: esSvg
          ? ['svg']
          : (tipo == 'original'
              ? ['png', 'jpg', 'jpeg', 'webp']
              : ['png', 'webp']),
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

    setState(() => _subiendoTipo = tipo);
    try {
      final req = http.MultipartRequest(
        'POST',
        Uri.parse('$_apiBase?action=subir_variante_logo'),
      );
      req.fields['id'] = widget.proyectoId.toString();
      req.fields['tipo'] = tipo;
      req.files.add(
        http.MultipartFile.fromBytes(
          'archivo',
          file.bytes!,
          filename: file.name,
        ),
      );

      final streamed = await req.send();
      final res = await http.Response.fromStream(streamed);
      final data = jsonDecode(res.body) as Map<String, dynamic>;

      if (res.statusCode == 200 && data['ok'] == true) {
        final nuevaUrl = _normalizarUrl(data['url']);
        setState(() {
          switch (tipo) {
            case 'original':
              _logoOrigUrl = nuevaUrl;
              break;
            case 'mejorado':
              _logoMejoradoUrl = nuevaUrl;
              _logoProcUrl = nuevaUrl;
              break;
            case 'web':
              _logoWebUrl = nuevaUrl;
              break;
            case 'negro':
              _logoNegroUrl = nuevaUrl;
              break;
            case 'blanco':
              _logoBlancoUrl = nuevaUrl;
              break;
            case 'svg':
              _logoSvgUrl = nuevaUrl;
              break;
          }
        });
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Archivo subido correctamente.'),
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
          content: Text('Error al subir archivo: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _subiendoTipo = null);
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

      final seccionesList = <Map<String, dynamic>>[];
      for (int i = 0; i < _seccionesCtrls.length; i++) {
        final nombre = _seccionesCtrls[i].text.trim();
        if (nombre.isNotEmpty) {
          seccionesList.add({'orden': i + 1, 'nombre': nombre});
        }
      }
      final seccionesJson = jsonEncode(seccionesList);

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
          'google_font': _googleFontCtrl.text.trim(),
          'secciones_json': seccionesJson,
          'mision': _misionCtrl.text.trim(),
          'vision': _visionCtrl.text.trim(),
          'historia': _historiaCtrl.text.trim(),
          'quienes_somos': _quienesSomosCtrl.text.trim(),
          if (_homepageOpciones.isNotEmpty)
            'homepage_opciones_json': jsonEncode(_homepageOpciones),
          'homepage_seleccionada': _homepageSeleccionada,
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
          subiendoTipo: _subiendoTipo,
          logoPreviewBytes: null,
          logoOrigUrl: _logoOrigUrl,
          logoProcUrl: _logoProcUrl,
          logoSvgUrl: _logoSvgUrl,
          logoMejoradoUrl: _logoMejoradoUrl,
          logoWebUrl: _logoWebUrl,
          logoNegroUrl: _logoNegroUrl,
          logoBlancoUrl: _logoBlancoUrl,
          googleFontCtrl: _googleFontCtrl,
          hexCtrls: _hexCtrls,
          onSubirVariante: _subirVarianteLogo,
          onAbrirUrl: _abrirUrl,
          onColorChanged: (i, v) => setState(() => _paletaHex[i] = v.trim()),
        );
      case 2:
        return Paso3SeccionesInternas(
          maxSecciones: _maxSecciones,
          seccionesCtrls: _seccionesCtrls,
          onAgregarSeccion: _agregarSeccion,
          onEliminarSeccion: _eliminarSeccion,
          onReordenar: _reordenarSecciones,
          misionCtrl: _misionCtrl,
          visionCtrl: _visionCtrl,
          historiaCtrl: _historiaCtrl,
          quienesSomosCtrl: _quienesSomosCtrl,
        );
      case 3:
        return Paso4Homepages(
          generando: _generandoHomepages,
          opciones: _homepageOpciones,
          seleccionada: _homepageSeleccionada,
          onGenerar: _generarHomepages,
          onSeleccionar: (id) => setState(() => _homepageSeleccionada = id),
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
                      _botonPaso(1, 'Identidad Corporativa'),
                      const SizedBox(width: 8),
                      _botonPaso(2, 'Secciones Internas'),
                      const SizedBox(width: 8),
                      _botonPaso(3, 'Homepages'),
                      const SizedBox(width: 8),
                      _botonPaso(4, 'Aprobación'),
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
