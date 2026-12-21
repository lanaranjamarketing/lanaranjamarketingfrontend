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
  bool _procesandoIA = false;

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

    _logoOrigUrl = _limpiarUrl(d['logo_original_url']);
    _logoProcUrl = _limpiarUrl(d['logo_procesado_url']);
    _logoSvgUrl = _limpiarUrl(d['logo_svg_url']);
    _logoMejoradoUrl = _limpiarUrl(d['logo_mejorado_url']);
    _logoWebUrl = _limpiarUrl(d['logo_web_url']);
    _logoNegroUrl = _limpiarUrl(d['logo_negro_url']);
    _logoBlancoUrl = _limpiarUrl(d['logo_blanco_url']);
    final gf = d['google_font']?.toString().trim() ?? '';
    _googleFont = gf.isNotEmpty ? gf : null;

    final rawPal = d['paletas_colores_json'];
    if (rawPal != null && rawPal.toString().isNotEmpty) {
      try {
        final decoded = jsonDecode(rawPal.toString());
        if (decoded is List && decoded.isNotEmpty && decoded.first is Map) {
          final m = decoded.first as Map;
          _aplicarPaletaMap(m);
        }
      } catch (_) {}
    }

    final paso = int.tryParse(d['paso_actual']?.toString() ?? '0') ?? 0;
    _pasoActual = paso.clamp(0, 3);
  }

String? _limpiarUrl(dynamic value) {
  final s = value?.toString().trim() ?? '';
  if (s.isEmpty) return null;
  return s.replaceFirst(
    'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/uploads/',
    '/uploads/',
  );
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
          _logoOrigUrl = _limpiarUrl(data['logo_original_url']);
          _logoProcUrl = _limpiarUrl(data['logo_procesado_url']);
          _logoSvgUrl = _limpiarUrl(data['logo_svg_url']);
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

  Future<void> _embellecerConIA() async {
    setState(() => _procesandoIA = true);
    try {
      final res = await http.post(
        Uri.parse('$_apiBase?action=embellecer_logo'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id': widget.proyectoId}),
      );
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      if (!mounted) return;

      if (res.statusCode == 200 && data['ok'] == true) {
        final urls = data['urls'] as Map<String, dynamic>? ?? {};
        final paletas = data['paletas'];
        setState(() {
          _logoMejoradoUrl = _limpiarUrl(urls['logo_mejorado_url']);
          _logoWebUrl = _limpiarUrl(urls['logo_web_url']);
          _logoNegroUrl = _limpiarUrl(urls['logo_negro_url']);
          _logoBlancoUrl = _limpiarUrl(urls['logo_blanco_url']);
          _logoSvgUrl = _limpiarUrl(urls['logo_svg_url']) ?? _logoSvgUrl;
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
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                data['error']?.toString() ?? 'Error al embellecer con IA'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al conectar con Gemini: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _procesandoIA = false);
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

  Widget _tarjetaVariante({
    required String titulo,
    required String? url,
    required Color fondo,
    double ancho = 200,
    double alto = 150,
  }) {
    final esOscuro = fondo.computeLuminance() < 0.3;
    return Container(
      width: ancho,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: alto,
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: url != null
                  ? Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          'Error al cargar',
                          style: TextStyle(
                            fontSize: 11,
                            color: esOscuro ? Colors.white70 : Colors.black45,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        'Pendiente',
                        style: TextStyle(
                          fontSize: 11,
                          color: esOscuro ? Colors.white54 : Colors.black38,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          if (url != null)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _abrirUrl(url),
                icon: const Icon(Icons.download, size: 15),
                label:
                    const Text('Descargar PNG', style: TextStyle(fontSize: 12)),
              ),
            ),
        ],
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
        final tieneLogoBase = _logoPreviewBytes != null || _logoProcUrl != null;
        final tieneVariantesIA = _logoMejoradoUrl != null ||
            _logoWebUrl != null ||
            _logoNegroUrl != null ||
            _logoBlancoUrl != null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                '3. Logo Vectorizado (PNG sin fondo), Embellecimiento IA y Paleta',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: (_guardando || _procesandoIA)
                      ? null
                      : _subirYVectorizarLogo,
                  icon: const Icon(Icons.auto_fix_high),
                  label: Text(_guardando
                      ? 'Procesando logo...'
                      : !tieneLogoBase
                          ? 'Subir y Procesar Logo (Sin Fondo)'
                          : 'Reemplazar y Volver a Procesar'),
                ),
                ElevatedButton.icon(
                  onPressed: (!tieneLogoBase || _procesandoIA || _guardando)
                      ? null
                      : _embellecerConIA,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1D1D1F),
                    foregroundColor: Colors.white,
                  ),
                  icon: _procesandoIA
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.auto_awesome),
                  label: Text(_procesandoIA
                      ? 'Embelleciendo con Gemini...'
                      : 'Embellecer con IA'),
                ),
                if (_logoProcUrl != null)
                  OutlinedButton.icon(
                    onPressed: () => _abrirUrl(_logoProcUrl!),
                    icon: const Icon(Icons.download),
                    label: const Text('Descargar PNG sin fondo (1080x1080)'),
                  ),
                if (_logoSvgUrl != null)
                  OutlinedButton.icon(
                    onPressed: () => _abrirUrl(_logoSvgUrl!),
                    icon: const Icon(Icons.code),
                    label: const Text('Descargar SVG'),
                  ),
              ],
            ),
            if (_googleFont != null) ...[
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.font_download_outlined,
                        size: 18, color: Color(0xFFF97316)),
                    const SizedBox(width: 8),
                    Text(
                      'Tipografía sugerida (Google Fonts): $_googleFont',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1D1D1F),
                      ),
                    ),
                  ],
                ),
              ),
            ],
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
                            : _logoProcUrl != null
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
            if (tieneVariantesIA) ...[
              const SizedBox(height: 28),
              const Divider(),
              const SizedBox(height: 16),
              const Text(
                'Antes / Después y Versiones Generadas (Alta Resolución PNG sin fondo)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _tarjetaVariante(
                    titulo: 'Antes (Original)',
                    url: _logoOrigUrl ?? _logoProcUrl,
                    fondo: const Color(0xFFE5E7EB),
                  ),
                  _tarjetaVariante(
                    titulo: 'Después (Mejorado IA)',
                    url: _logoMejoradoUrl,
                    fondo: const Color(0xFFE5E7EB),
                  ),
                  _tarjetaVariante(
                    titulo: 'Versión Negro (Sin fondo)',
                    url: _logoNegroUrl,
                    fondo: const Color(0xFFF3F4F6),
                  ),
                  _tarjetaVariante(
                    titulo: 'Versión Blanco (Sin fondo)',
                    url: _logoBlancoUrl,
                    fondo: const Color(0xFF1D1D1F),
                  ),
                  _tarjetaVariante(
                    titulo: 'Versión Web Horizontal (Icono + Nombre)',
                    url: _logoWebUrl,
                    fondo: const Color(0xFFE5E7EB),
                    ancho: 320,
                    alto: 150,
                  ),
                ],
              ),
            ],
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