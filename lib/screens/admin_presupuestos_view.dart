import 'package:flutter/material.dart';
import '../theme/naranja_theme.dart';
import '../services/api_service.dart';

class AdminPresupuestosView extends StatefulWidget {
  const AdminPresupuestosView({super.key});

  @override
  State<AdminPresupuestosView> createState() => _AdminPresupuestosViewState();
}

class _AdminPresupuestosViewState extends State<AdminPresupuestosView> {
  List<Map<String, dynamic>> _presupuestos = [];
  List<Map<String, dynamic>> _clientes = [];
  bool _cargando = true;
  String? _error;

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
        ApiService.getDocumentosAdmin(tipo: 'presupuesto'),
        ApiService.getClientes(),
      ]);
      _presupuestos = res[0];
      _clientes = res[1];
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }
    if (mounted) setState(() => _cargando = false);
  }

  void _abrirModalPresupuesto() {
    if (_clientes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Registra primero un cliente antes de crear un presupuesto.')),
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    Map<String, dynamic>? clienteSel = _clientes.first;
    final tituloCtrl = TextEditingController();
    final descItemCtrl = TextEditingController();
    final precioItemCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => AlertDialog(
          backgroundColor: NaranjaTheme.surfaceWhite,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Text('Crear Presupuesto',
              style: TextStyle(fontWeight: FontWeight.w800)),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DropdownButtonFormField<Map<String, dynamic>>(
                      value: clienteSel,
                      decoration: const InputDecoration(
                          labelText: 'Cliente Asociado *'),
                      items: _clientes
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text('${c['nombre']} (${c['email']})'),
                              ))
                          .toList(),
                      onChanged: (v) => setModalState(() => clienteSel = v),
                      validator: (v) =>
                          v == null ? 'Debes asociar un cliente' : null,
                    ),
                    if (clienteSel != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: NaranjaTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Email: ${clienteSel!['email']}\nTeléfono: ${clienteSel!['telefono']}\nDirección de facturación: ${clienteSel!['direccion']}',
                          style: const TextStyle(
                              fontSize: 12, color: NaranjaTheme.darkCharcoal),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: tituloCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Título del Presupuesto *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: descItemCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Descripción del Servicio / Concepto *'),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Campo obligatorio'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: precioItemCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                          labelText: 'Total Presupuestado (USD) *',
                          prefixText: '\$ '),
                      validator: (v) =>
                          (v == null || double.tryParse(v) == null)
                              ? 'Ingresa un monto válido'
                              : null,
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
                if (!formKey.currentState!.validate() || clienteSel == null) {
                  return;
                }
                try {
                  await ApiService.crearPresupuestoAdmin(
                    usuarioId: int.parse(clienteSel!['id'].toString()),
                    titulo: tituloCtrl.text,
                    items: [
                      {
                        'descripcion': descItemCtrl.text.trim(),
                        'cantidad': 1,
                        'precio_unitario': double.parse(precioItemCtrl.text),
                      }
                    ],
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
              child: const Text('Guardar Presupuesto'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: NaranjaTheme.primaryOrange,
        onPressed: _abrirModalPresupuesto,
        icon: const Icon(Icons.request_quote_rounded, color: Colors.white),
        label: const Text('Nuevo Presupuesto',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Presupuestos Asociados a Clientes',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: NaranjaTheme.darkCharcoal),
            ),
            const SizedBox(height: 4),
            const Text(
              'Cada presupuesto vincula los datos y dirección de facturación del cliente',
              style: TextStyle(fontSize: 13.5, color: NaranjaTheme.mutedSlate),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text('Error: $_error'))
                      : _presupuestos.isEmpty
                          ? const Center(
                              child: Text(
                                  'No hay presupuestos registrados todavía.'))
                          : ListView.separated(
                              itemCount: _presupuestos.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) {
                                final p = _presupuestos[i];
                                return Card(
                                  elevation: 0,
                                  color: NaranjaTheme.surfaceWhite,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18)),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                    title: Text(
                                      '${p['titulo']}  —  \$${p['total']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        'Cliente: ${p['cliente_nombre']} (${p['cliente_email']} • ${p['cliente_telefono']})\nFacturación: ${p['direccion_facturacion']}',
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            color: NaranjaTheme.mutedSlate),
                                      ),
                                    ),
                                    isThreeLine: true,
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
