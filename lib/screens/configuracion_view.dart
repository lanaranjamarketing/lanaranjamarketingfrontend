import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ConfiguracionView extends StatefulWidget {
  const ConfiguracionView({super.key});

  @override
  State<ConfiguracionView> createState() => _ConfiguracionViewState();
}

class _ConfiguracionViewState extends State<ConfiguracionView> {
  static const String _apiUrl =
      'https://nuevoproyecto-naranjabackend.tidwyf.easypanel.host/configuracion_api.php';

  final _keyCtrl = TextEditingController();
  bool _cargando = true;
  bool _guardando = false;
  bool _tieneKey = false;
  String _enmascarada = '';

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    try {
      final res = await http.get(Uri.parse(_apiUrl));
      final data = jsonDecode(res.body);
      if (mounted) {
        setState(() {
          _tieneKey = data['has_gemini_key'] == true;
          _enmascarada = (data['config']?['gemini_api_key'] ?? '').toString();
          _cargando = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cargando = false);
    }
  }

  Future<void> _guardar() async {
    if (_keyCtrl.text.trim().isEmpty) return;
    setState(() => _guardando = true);
    try {
      final res = await http.post(
        Uri.parse(_apiUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'gemini_api_key': _keyCtrl.text.trim()}),
      );
      final data = jsonDecode(res.body);
      if (!mounted) return;
      if (res.statusCode == 200 && data['ok'] == true) {
        _keyCtrl.clear();
        await _cargar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('API Key de Gemini guardada correctamente.'),
            backgroundColor: Color(0xFF047857),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data['error'] ?? 'Error al guardar')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Configuración',
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text('Integración con Gemini API para embellecimiento de logotipos.'),
          const SizedBox(height: 20),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: _cargando
                  ? const CircularProgressIndicator()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text('Gemini API Key',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(width: 12),
                            Chip(
                              label: Text(_tieneKey ? 'Configurada' : 'Sin configurar'),
                              backgroundColor: _tieneKey
                                  ? const Color(0xFFE8F8EE)
                                  : const Color(0xFFFFF4E5),
                            ),
                          ],
                        ),
                        if (_enmascarada.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text('Actual: $_enmascarada',
                              style: const TextStyle(color: Colors.black54)),
                        ],
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _keyCtrl,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Nueva Gemini API Key',
                            hintText: 'AIzaSy...',
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _guardando ? null : _guardar,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF97316),
                            foregroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(_guardando ? 'Guardando...' : 'Guardar API Key'),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}