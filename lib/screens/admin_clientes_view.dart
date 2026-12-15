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
      _clientes = await ApiService.getClientes();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }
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
        title: const Text('Registrar Nuevo Cliente',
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
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'El nombre es obligatorio'
                        : null,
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
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                        labelText: 'Correo electrónico *'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Ingresa un email válido'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: 'Teléfono *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'El teléfono es obligatorio'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: direccionCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                        labelText: 'Dirección de facturación *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'La dirección de facturación es obligatoria'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Contraseña inicial del cliente *'),
                    validator: (v) => (v == null || v.length < 4)
                        ? 'Mínimo 4 caracteres'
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
              if (!formKey.currentState!.validate()) return;
              try {
                await ApiService.crearCliente(
                  nombre: nombreCtrl.text,
                  empresa: empresaCtrl.text,
                  email: emailCtrl.text,
                  telefono: telefonoCtrl.text,
                  direccionFacturacion: direccionCtrl.text,
                  password: passCtrl.text,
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
        icon: const Icon(Icons.person_add_rounded, color: Colors.white),
        label: const Text('Nuevo Cliente',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Directorio de Clientes',
              style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: NaranjaTheme.darkCharcoal),
            ),
            const SizedBox(height: 4),
            const Text(
              'Gestiona clientes con sus datos de contacto y dirección de facturación',
              style: TextStyle(fontSize: 13.5, color: NaranjaTheme.mutedSlate),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _cargando
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text('Error: $_error'))
                      : _clientes.isEmpty
                          ? const Center(
                              child:
                                  Text('No hay clientes registrados todavía.'))
                          : ListView.separated(
                              itemCount: _clientes.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (_, i) {
                                final c = _clientes[i];
                                final empresa = (c['empresa'] ?? '').toString();
                                return Card(
                                  elevation: 0,
                                  color: NaranjaTheme.surfaceWhite,
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18)),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 20, vertical: 12),
                                    leading: CircleAvatar(
                                      backgroundColor: NaranjaTheme
                                          .primaryOrange
                                          .withValues(alpha: 0.14),
                                      child: Text(
                                        (c['nombre'] ?? 'C')
                                            .toString()[0]
                                            .toUpperCase(),
                                        style: const TextStyle(
                                          color: NaranjaTheme.primaryOrange,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    title: Text(
                                      empresa.isNotEmpty
                                          ? '${c['nombre']} • $empresa'
                                          : '${c['nombre']}',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700),
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        'Email: ${c['email']}  •  Tel: ${c['telefono']}\nDirección de facturación: ${c['direccion']}',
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
