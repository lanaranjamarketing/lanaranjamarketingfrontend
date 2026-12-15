import 'package:flutter/material.dart';
import '../theme/naranja_theme.dart';
import '../services/api_service.dart';

class AdminClientesView extends StatefulWidget {
  const AdminClientesView({super.key});

  @override
  State<AdminClientesView> createState() => _AdminClientesViewState();
}

class _AdminClientesViewState extends State<AdminClientesView> {
  List<Map<String, dynamic>> _clientes = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    try {
      _clientes = await ApiService.getClientes();
    } catch (_) {}
    if (mounted) setState(() => _cargando = false);
  }

  void _abrirModalNuevoCliente() {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final empresaCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final telefonoCtrl = TextEditingController();
    final direccionCtrl = TextEditingController();
    final passCtrl = TextEditingController(text: 'Naranja2026!');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NaranjaTheme.surfaceWhite,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Nuevo Cliente',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: SizedBox(
          width: 460,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nombreCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Nombre completo *'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: empresaCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Empresa (opcional)'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Correo electrónico *'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Email inválido'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefonoCtrl,
                    decoration: const InputDecoration(labelText: 'Teléfono *'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: direccionCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Dirección de facturación *'),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Contraseña de acceso'),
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
              if (!formKey.currentState!.validate()) return;
              await ApiService.crearCliente(
                nombre: nombreCtrl.text.trim(),
                empresa: empresaCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                telefono: telefonoCtrl.text.trim(),
                direccionFacturacion: direccionCtrl.text.trim(),
                password: passCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              _cargar();
            },
            child: const Text('Guardar Cliente'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: NaranjaTheme.primaryOrange,
        onPressed: _abrirModalNuevoCliente,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: const Text('Nuevo Cliente',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView.separated(
              padding: const EdgeInsets.all(24),
              itemCount: _clientes.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, i) {
                final c = _clientes[i];
                return Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 12),
                    leading: CircleAvatar(
                      backgroundColor:
                          NaranjaTheme.primaryOrange.withValues(alpha: 0.15),
                      child: Text(
                        (c['nombre'] ?? 'C')[0].toUpperCase(),
                        style: const TextStyle(
                            color: NaranjaTheme.primaryOrange,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                    title: Text(
                        '${c['nombre']} ${c['empresa'] != null && c['empresa'] != '' ? "• ${c['empresa']}" : ""}',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${c['email']} • ${c['telefono']}\nFacturación: ${c['direccion']}',
                      style: const TextStyle(
                          fontSize: 12.5, color: NaranjaTheme.mutedSlate),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            ),
    );
  }
}
