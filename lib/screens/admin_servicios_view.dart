import 'package:flutter/material.dart';
import '../theme/naranja_theme.dart';
import '../services/api_service.dart';

class AdminServiciosView extends StatefulWidget {
  const AdminServiciosView({super.key});

  @override
  State<AdminServiciosView> createState() => _AdminServiciosViewState();
}

class _AdminServiciosViewState extends State<AdminServiciosView> {
  List<Map<String, dynamic>> _servicios = [];
  List<Map<String, dynamic>> _clientes = [];
  bool _cargando = true;

  final List<String> _tipos = [
    'Hosting',
    'VPS',
    'Servidor Dedicado',
    'Cloud Hosting',
    'Dominios',
  ];

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    try {
      final results = await Future.wait([
        ApiService.getServiciosAdmin(),
        ApiService.getClientes(),
      ]);
      _servicios = results[0].cast<Map<String, dynamic>>();
      _clientes = results[1].cast<Map<String, dynamic>>();
    } catch (_) {}
    if (mounted) setState(() => _cargando = false);
  }

  void _abrirModalServicio() {
    final formKey = GlobalKey<FormState>();
    int? clienteId = _clientes.isNotEmpty
        ? int.tryParse(_clientes.first['id'].toString())
        : null;
    String tipoServicio = 'Hosting';
    String modalidad = 'periodico';
    String ciclo = 'mensual';
    bool activo = true;

    final nombreCtrl = TextEditingController();
    final dominioCtrl = TextEditingController();
    final inicialCtrl = TextEditingController();
    final periodicoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: NaranjaTheme.surfaceWhite,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Registrar Servicio',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<int>(
                      value: clienteId,
                      decoration: const InputDecoration(
                          labelText: 'Cliente Asociado *'),
                      items: _clientes
                          .map((c) => DropdownMenuItem<int>(
                                value: int.parse(c['id'].toString()),
                                child: Text('${c['nombre']} (${c['email']})'),
                              ))
                          .toList(),
                      onChanged: (v) => setModalState(() => clienteId = v),
                      validator: (v) =>
                          v == null ? 'Selecciona un cliente' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: tipoServicio,
                      decoration:
                          const InputDecoration(labelText: 'Tipo de Servicio'),
                      items: _tipos
                          .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setModalState(() => tipoServicio = v!),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Nombre del Servicio *'),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: dominioCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Dominio / IP Asociada'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: modalidad,
                      decoration:
                          const InputDecoration(labelText: 'Modalidad de Pago'),
                      items: const [
                        DropdownMenuItem(
                            value: 'unico',
                            child: Text('Pago de una sola vez')),
                        DropdownMenuItem(
                            value: 'periodico',
                            child: Text('Pagos periódicos')),
                        DropdownMenuItem(
                            value: 'inicial_y_periodico',
                            child: Text('Pago inicial + Pagos periódicos')),
                      ],
                      onChanged: (v) => setModalState(() => modalidad = v!),
                    ),
                    const SizedBox(height: 12),
                    if (modalidad == 'unico' ||
                        modalidad == 'inicial_y_periodico') ...[
                      TextFormField(
                        controller: inicialCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: modalidad == 'unico'
                              ? 'Monto Único (USD) *'
                              : 'Pago Inicial / Setup (USD) *',
                          prefixText: '\$ ',
                        ),
                        validator: (v) =>
                            (v == null || double.tryParse(v) == null)
                                ? 'Monto inválido'
                                : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (modalidad == 'periodico' ||
                        modalidad == 'inicial_y_periodico') ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: periodicoCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      decimal: true),
                              decoration: const InputDecoration(
                                  labelText: 'Monto Periódico (USD) *',
                                  prefixText: '\$ '),
                              validator: (v) =>
                                  (v == null || double.tryParse(v) == null)
                                      ? 'Inválido'
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: ciclo,
                              decoration:
                                  const InputDecoration(labelText: 'Ciclo'),
                              items: const [
                                DropdownMenuItem(
                                    value: 'mensual', child: Text('Mensual')),
                                DropdownMenuItem(
                                    value: 'trimestral',
                                    child: Text('Trimestral')),
                                DropdownMenuItem(
                                    value: 'semestral',
                                    child: Text('Semestral')),
                                DropdownMenuItem(
                                    value: 'anual', child: Text('Anual')),
                              ],
                              onChanged: (v) => setModalState(() => ciclo = v!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: NaranjaTheme.primaryOrange,
                      title: const Text('Servicio Activo'),
                      value: activo,
                      onChanged: (v) => setModalState(() => activo = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate() || clienteId == null) {
                  return;
                }
                await ApiService.crearServicioAdmin(
                  usuarioId: clienteId!,
                  tipoServicio: tipoServicio,
                  nombreServicio: nombreCtrl.text.trim(),
                  dominioAsociado: dominioCtrl.text.trim(),
                  modalidadPago: modalidad,
                  montoInicial: modalidad == 'periodico'
                      ? 0
                      : double.tryParse(inicialCtrl.text) ?? 0,
                  montoPeriodico: modalidad == 'unico'
                      ? 0
                      : double.tryParse(periodicoCtrl.text) ?? 0,
                  cicloFacturacion: modalidad == 'unico' ? 'ninguno' : ciclo,
                  activo: activo,
                );
                if (ctx.mounted) Navigator.pop(ctx);
                _cargar();
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  String _descripcionCobro(Map<String, dynamic> s) {
    final mod = s['modalidad_pago'] ?? 'periodico';
    if (mod == 'unico') return 'Pago único: \$${s['monto_inicial']}';
    if (mod == 'inicial_y_periodico') {
      return 'Inicial: \$${s['monto_inicial']} + \$${s['monto_periodico']} (${s['ciclo_facturacion']})';
    }
    return '\$${s['monto_periodico']} / ${s['ciclo_facturacion']}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: NaranjaTheme.primaryOrange,
        onPressed: _abrirModalServicio,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Nuevo Servicio',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: _servicios.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final s = _servicios[i];
                final estaActivo = s['activo'].toString() == '1';
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: NaranjaTheme.primaryOrange
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            s['tipo_servicio'] ?? 'Hosting',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: NaranjaTheme.primaryOrange,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(s['nombre_servicio'] ?? '',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        'Cliente: ${s['cliente_nombre']} • ${_descripcionCobro(s)}',
                        style: const TextStyle(
                            fontSize: 13, color: NaranjaTheme.mutedSlate),
                      ),
                    ),
                    trailing: Switch(
                      activeColor: NaranjaTheme.primaryOrange,
                      value: estaActivo,
                      onChanged: (val) async {
                        await ApiService.cambiarEstadoServicio(
                          servicioId: int.parse(s['id'].toString()),
                          activo: val,
                        );
                        _cargar();
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
