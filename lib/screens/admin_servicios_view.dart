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
  String? _error;

  final List<String> _tiposServicio = [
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
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final res = await Future.wait([
        ApiService.getServiciosAdmin(),
        ApiService.getClientes(),
      ]);
      _servicios = res[0];
      _clientes = res[1];
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _abrirModalServicio() {
    if (_clientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Primero debes registrar al menos un cliente en la pestaña Clientes.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    int? clienteId = int.tryParse(_clientes.first['id'].toString());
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
                      decoration: const InputDecoration(
                          labelText: 'Tipo de Servicio *'),
                      items: _tiposServicio
                          .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)))
                          .toList(),
                      onChanged: (v) => setModalState(() => tipoServicio = v!),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: nombreCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Nombre del Plan / Servicio *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: dominioCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Dominio o IP Asociada (opcional)'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: modalidad,
                      decoration: const InputDecoration(
                          labelText: 'Modalidad de Pago *'),
                      items: const [
                        DropdownMenuItem(
                            value: 'unico',
                            child: Text('Pago de una sola vez')),
                        DropdownMenuItem(
                            value: 'periodico',
                            child: Text('Pagos periódicos')),
                        DropdownMenuItem(
                          value: 'inicial_y_periodico',
                          child: Text('Pago inicial + Pagos periódicos'),
                        ),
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
                              : 'Monto Pago Inicial (USD) *',
                          prefixText: '\$ ',
                        ),
                        validator: (v) =>
                            (v == null || double.tryParse(v) == null)
                                ? 'Ingresa un monto válido'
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
                                prefixText: '\$ ',
                              ),
                              validator: (v) =>
                                  (v == null || double.tryParse(v) == null)
                                      ? 'Monto válido'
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
                      title: const Text('Servicio Activo',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(activo
                          ? 'Activo y operativo'
                          : 'Desactivado / Suspendido'),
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
                if (!formKey.currentState!.validate() || clienteId == null)
                  return;
                try {
                  await ApiService.crearServicioAdmin(
                    usuarioId: clienteId!,
                    tipoServicio: tipoServicio,
                    nombreServicio: nombreCtrl.text,
                    dominioAsociado: dominioCtrl.text,
                    modalidadPago: modalidad,
                    montoInicial: modalidad == 'periodico'
                        ? 0.0
                        : double.parse(inicialCtrl.text),
                    montoPeriodico: modalidad == 'unico'
                        ? 0.0
                        : double.parse(periodicoCtrl.text),
                    cicloFacturacion: ciclo,
                    activo: activo,
                  );
                  if (ctx.mounted) Navigator.pop(ctx);
                  _cargar();
                } catch (e) {
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content:
                            Text(e.toString().replaceAll('Exception: ', ''))),
                  );
                }
              },
              child: const Text('Guardar Servicio'),
            ),
          ],
        ),
      ),
    );
  }

  String _descripcionCobro(Map<String, dynamic> s) {
    final mod = (s['modalidad_pago'] ?? 'periodico').toString();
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
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text('Nuevo Servicio',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Administración de Servicios',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: NaranjaTheme.darkCharcoal),
            ),
            const SizedBox(height: 4),
            const Text(
              'Hosting, VPS, Servidor Dedicado, Cloud Hosting y Dominios • Activa o desactiva servicios en tiempo real',
              style: TextStyle(fontSize: 13.5, color: NaranjaTheme.mutedSlate),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text('Error: $_error'))
                      : _servicios.isEmpty
                          ? const Center(
                              child:
                                  Text('No hay servicios registrados todavía.'))
                          : ListView.separated(
                              itemCount: _servicios.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) {
                                final s = _servicios[i];
                                final estaActivo =
                                    s['activo'].toString() == '1';
                                return Card(
                                  elevation: 0,
                                  color: NaranjaTheme.surfaceWhite,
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
                                            borderRadius:
                                                BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            (s['tipo_servicio'] ?? 'Hosting')
                                                .toString(),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: NaranjaTheme.primaryOrange,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Text(
                                            (s['nombre_servicio'] ?? '')
                                                .toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700),
                                          ),
                                        ),
                                      ],
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        'Cliente: ${s['cliente_nombre']}  •  ${_descripcionCobro(s)}',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: NaranjaTheme.mutedSlate),
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          estaActivo ? 'Activo' : 'Inactivo',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: estaActivo
                                                ? Colors.green.shade700
                                                : NaranjaTheme.mutedSlate,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Switch(
                                          activeColor:
                                              NaranjaTheme.primaryOrange,
                                          value: estaActivo,
                                          onChanged: (val) async {
                                            await ApiService
                                                .cambiarEstadoServicio(
                                              servicioId:
                                                  int.parse(s['id'].toString()),
                                              activo: val,
                                            );
                                            _cargar();
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }
}
