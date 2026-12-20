import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../theme/naranja_theme.dart';
import 'proyecto_form_state.dart';
import 'paso_1_cliente_tipo.dart';
import 'paso_2_dominio_rubro_logo.dart';
import 'paso_3_secciones.dart';
import 'paso_4_paletas_prompt.dart';

class NuevoProyectoWizard extends StatefulWidget {
  final List<Map<String, dynamic>> clientes;
  final List<Map<String, dynamic>> vendedores;

  const NuevoProyectoWizard({
    super.key,
    required this.clientes,
    required this.vendedores,
  });

  @override
  State<NuevoProyectoWizard> createState() => _NuevoProyectoWizardState();
}

class _NuevoProyectoWizardState extends State<NuevoProyectoWizard> {
  static const String _apiUrl =
      'https://api.lanaranjamarketing.com/proyectos_api.php';

  final _state = ProyectoFormState();
  int _paso = 0;
  bool _cargando = false;

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  Future<void> _guardarYProcesar() async {
    final baseDominio = _state.dominioCtrl.text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9-]'), '');
    if (_state.clienteId == null || baseDominio.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa el cliente y el dominio.')),
      );
      return;
    }

    setState(() => _cargando = true);
    try {
      final req =
          http.MultipartRequest('POST', Uri.parse('$_apiUrl?action=crear'));
      req.fields['cliente_id'] = _state.clienteId.toString();
      req.fields['codigo_vendedor'] = _state.codigoVendedor ?? '';
      req.fields['tipo_promocion'] = _state.tipoProyecto;
      req.fields['dominio'] = '$baseDominio${_state.extensionDominio}';
      req.fields['rubro'] = _state.rubro;

      final Map<String, String> secMap = {};
      _state.seccionesCtrl.forEach((k, c) => secMap[k] = c.text.trim());
      req.fields['secciones_json'] = jsonEncode(secMap);

      if (_state.logoBytes != null) {
        req.files.add(http.MultipartFile.fromBytes(
          'logo',
          _state.logoBytes!,
          filename: _state.logoNombre ?? 'logo.png',
        ));
      }

      final res = await req.send();
      final body = await res.stream.bytesToString();
      final data = jsonDecode(body);

      if (!mounted) return;
      if (res.statusCode == 200 && data['ok'] == true) {
        setState(() {
          _state.proyectoId = int.tryParse(data['id'].toString());
          _state.logoProcesadoUrl = data['logo_procesado_url'];
          _state.paletas = data['paletas'] ?? [];
          _state.promptGenerado = data['prompt_generado'] ?? '';
          _paso = 3;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(data['error']?.toString() ?? 'Error al crear proyecto'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NaranjaTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text('Nuevo Proyecto',
          style: TextStyle(fontWeight: FontWeight.w800)),
      content: SizedBox(
        width: 720,
        height: 520,
        child: _cargando
            ? const Center(child: CircularProgressIndicator())
            : Stepper(
                currentStep: _paso,
                onStepTapped: (i) {
                  if (i <= 2 || _state.proyectoId != null) {
                    setState(() => _paso = i);
                  }
                },
                onStepContinue: () {
                  if (_paso == 2) {
                    _guardarYProcesar();
                  } else if (_paso < 3) {
                    setState(() => _paso++);
                  } else {
                    Navigator.of(context).pop(true);
                  }
                },
                onStepCancel: () {
                  if (_paso > 0) setState(() => _paso--);
                },
                steps: [
                  Step(
                    title: const Text('Cliente, Tipo y Vendedor'),
                    isActive: _paso >= 0,
                    content: Paso1ClienteTipo(
                      state: _state,
                      clientes: widget.clientes,
                      vendedores: widget.vendedores,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  Step(
                    title: const Text('Dominio, Rubro y Logo'),
                    isActive: _paso >= 1,
                    content: Paso2DominioRubroLogo(
                      state: _state,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                  Step(
                    title: const Text('Secciones de la Web'),
                    isActive: _paso >= 2,
                    content: Paso3Secciones(state: _state),
                  ),
                  Step(
                    title: const Text('Paletas, Prompt y Diseño'),
                    isActive: _paso >= 3,
                    content: Paso4PaletasPrompt(
                      state: _state,
                      onChanged: () => setState(() {}),
                    ),
                  ),
                ],
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cerrar'),
        ),
      ],
    );
  }
}
