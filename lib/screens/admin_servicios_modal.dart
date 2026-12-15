import 'package:flutter/material.dart';
import '../theme/naranja_theme.dart';

class CrearServicioAdminDialog extends StatefulWidget {
  final List<Map<String, dynamic>> clientes;
  final Future<void> Function(Map<String, dynamic> payload) onGuardar;

  const CrearServicioAdminDialog({
    super.key,
    required this.clientes,
    required this.onGuardar,
  });

  @override
  State<CrearServicioAdminDialog> createState() =>
      _CrearServicioAdminDialogState();
}

class _CrearServicioAdminDialogState extends State<CrearServicioAdminDialog> {
  final _formKey = GlobalKey<FormState>();

  int? _clienteId;
  String _tipoServicio = 'Hosting';
  String _modalidadPago = 'periodico';
  String _cicloFacturacion = 'mensual';
  bool _activo = true;

  final _nombreServicioCtrl = TextEditingController();
  final _dominioCtrl = TextEditingController();
  final _montoInicialCtrl = TextEditingController();
  final _montoPeriodicoCtrl = TextEditingController();

  final List<String> _tiposDisponibles = [
    'Hosting',
    'VPS',
    'Servidor Dedicado',
    'Cloud Hosting',
    'Dominios',
  ];

  @override
  void dispose() {
    _nombreServicioCtrl.dispose();
    _dominioCtrl.dispose();
    _montoInicialCtrl.dispose();
    _montoPeriodicoCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _clienteId == null) return;

    final payload = {
      'usuario_id': _clienteId,
      'nombre_servicio': _nombreServicioCtrl.text.trim(),
      'dominio_asociado': _dominioCtrl.text.trim(),
      'tipo_servicio': _tipoServicio,
      'modalidad_pago': _modalidadPago,
      'monto_inicial': _modalidadPago == 'periodico'
          ? 0.0
          : double.tryParse(_montoInicialCtrl.text) ?? 0.0,
      'monto_periodico': _modalidadPago == 'unico'
          ? 0.0
          : double.tryParse(_montoPeriodicoCtrl.text) ?? 0.0,
      'ciclo_facturacion':
          _modalidadPago == 'unico' ? 'ninguno' : _cicloFacturacion,
      'activo': _activo ? 1 : 0,
    };

    await widget.onGuardar(payload);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: NaranjaTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Registrar Nuevo Servicio',
        style: TextStyle(
            fontWeight: FontWeight.w800, color: NaranjaTheme.darkCharcoal),
      ),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 1. Cliente Asociado (Obligatorio)
                DropdownButtonFormField<int>(
                  value: _clienteId,
                  decoration:
                      const InputDecoration(labelText: 'Cliente Asociado *'),
                  items: widget.clientes.map((c) {
                    return DropdownMenuItem<int>(
                      value: c['id'] as int,
                      child: Text('${c['nombre']} (${c['email']})'),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => _clienteId = v),
                  validator: (v) => v == null ? 'Selecciona un cliente' : null,
                ),
                const SizedBox(height: 14),

                // 2. Tipo de Servicio
                DropdownButtonFormField<String>(
                  value: _tipoServicio,
                  decoration:
                      const InputDecoration(labelText: 'Tipo de Servicio'),
                  items: _tiposDisponibles
                      .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                      .toList(),
                  onChanged: (v) => setState(() => _tipoServicio = v!),
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _nombreServicioCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nombre del Plan / Descripción'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Campo requerido' : null,
                ),
                const SizedBox(height: 14),

                TextFormField(
                  controller: _dominioCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Dominio o IP (ej. cliente.com)'),
                ),
                const SizedBox(height: 14),

                // 3. Modalidad de Pago
                DropdownButtonFormField<String>(
                  value: _modalidadPago,
                  decoration:
                      const InputDecoration(labelText: 'Modalidad de Pago'),
                  items: const [
                    DropdownMenuItem(
                        value: 'unico', child: Text('Pago de una sola vez')),
                    DropdownMenuItem(
                        value: 'periodico', child: Text('Pagos periódicos')),
                    DropdownMenuItem(
                      value: 'inicial_y_periodico',
                      child: Text('Pago inicial + Pagos periódicos'),
                    ),
                  ],
                  onChanged: (v) => setState(() => _modalidadPago = v!),
                ),
                const SizedBox(height: 14),

                // Campos dinámicos de montos
                if (_modalidadPago == 'unico' ||
                    _modalidadPago == 'inicial_y_periodico') ...[
                  TextFormField(
                    controller: _montoInicialCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: _modalidadPago == 'unico'
                          ? 'Monto Pago Único (USD)'
                          : 'Monto Pago Inicial / Setup (USD)',
                      prefixText: '\$ ',
                    ),
                    validator: (v) => (v == null || double.tryParse(v) == null)
                        ? 'Ingresa un monto válido'
                        : null,
                  ),
                  const SizedBox(height: 14),
                ],

                if (_modalidadPago == 'periodico' ||
                    _modalidadPago == 'inicial_y_periodico') ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _montoPeriodicoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          decoration: const InputDecoration(
                            labelText: 'Cuota Periódica (USD)',
                            prefixText: '\$ ',
                          ),
                          validator: (v) =>
                              (v == null || double.tryParse(v) == null)
                                  ? 'Monto requerido'
                                  : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _cicloFacturacion,
                          decoration: const InputDecoration(labelText: 'Ciclo'),
                          items: const [
                            DropdownMenuItem(
                                value: 'mensual', child: Text('Mensual')),
                            DropdownMenuItem(
                                value: 'trimestral', child: Text('Trimestral')),
                            DropdownMenuItem(
                                value: 'semestral', child: Text('Semestral')),
                            DropdownMenuItem(
                                value: 'anual', child: Text('Anual')),
                          ],
                          onChanged: (v) =>
                              setState(() => _cicloFacturacion = v!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],

                // 4. Switch Activar / Desactivar Servicio
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: NaranjaTheme.primaryOrange,
                  title: const Text(
                    'Servicio Activo',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    _activo
                        ? 'Visible y operativo para el cliente'
                        : 'Suspendido / Desactivado',
                    style: const TextStyle(
                        fontSize: 12, color: NaranjaTheme.mutedSlate),
                  ),
                  value: _activo,
                  onChanged: (val) => setState(() => _activo = val),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Guardar Servicio'),
        ),
      ],
    );
  }
}
