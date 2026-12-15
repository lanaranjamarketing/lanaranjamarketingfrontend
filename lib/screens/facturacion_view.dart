import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/naranja_theme.dart';
import '../models/usuario_model.dart';
import '../models/documento_model.dart';
import '../services/api_service.dart';
import '../services/pdf_service.dart';

class FacturacionView extends StatefulWidget {
  final UsuarioModel usuario;

  const FacturacionView({super.key, required this.usuario});

  @override
  State<FacturacionView> createState() => _FacturacionViewState();
}

class _FacturacionViewState extends State<FacturacionView> {
  String? _filtroTipo; // null = todos, 'factura', 'presupuesto'
  late Future<List<DocumentoModel>> _docsFuture;
  final _currency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

  @override
  void initState() {
    super.initState();
    _recargar();
  }

  void _recargar() {
    setState(() {
      _docsFuture = ApiService.getDocumentos(
        usuarioId: widget.usuario.id,
        tipo: _filtroTipo,
      );
    });
  }

  Future<void> _abrirFormularioNuevoDocumento(String tipoInicial) async {
    final creado = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CrearDocumentoDialog(
        usuario: widget.usuario,
        tipoInicial: tipoInicial,
      ),
    );
    if (creado == true) _recargar();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Encabezado y Acciones
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 14,
            spacing: 16,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Facturas y Presupuestos',
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: NaranjaTheme.darkCharcoal,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Genera cotizaciones, emite facturas y descarga tus comprobantes en PDF',
                    style:
                        TextStyle(color: NaranjaTheme.mutedSlate, fontSize: 14),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    onPressed: () =>
                        _abrirFormularioNuevoDocumento('presupuesto'),
                    icon: const Icon(Icons.request_quote_outlined, size: 18),
                    label: const Text('Nuevo Presupuesto'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: NaranjaTheme.darkCharcoal,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    onPressed: () => _abrirFormularioNuevoDocumento('factura'),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Nueva Factura'),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Filtros Píldora
          Row(
            children: [
              _chipFiltro('Todos', null),
              const SizedBox(width: 8),
              _chipFiltro('Facturas', 'factura'),
              const SizedBox(width: 8),
              _chipFiltro('Presupuestos', 'presupuesto'),
            ],
          ),
          const SizedBox(height: 20),

          // Listado de Documentos
          Expanded(
            child: FutureBuilder<List<DocumentoModel>>(
              future: _docsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(
                        color: NaranjaTheme.primaryOrange),
                  );
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                final docs = snapshot.data ?? [];
                if (docs.isEmpty) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(36),
                      decoration: BoxDecoration(
                        color: NaranjaTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Text(
                        'No hay facturas ni presupuestos registrados todavía.',
                        style: TextStyle(color: NaranjaTheme.mutedSlate),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 16),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: doc.esFactura
                                    ? NaranjaTheme.softOrangeBg
                                    : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                doc.esFactura
                                    ? Icons.receipt_long_rounded
                                    : Icons.description_outlined,
                                color: doc.esFactura
                                    ? NaranjaTheme.primaryOrange
                                    : NaranjaTheme.darkCharcoal,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        doc.numeroCorrelativo,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 15.5,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: NaranjaTheme.backgroundLight,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                        ),
                                        child: Text(
                                          doc.estado,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: NaranjaTheme.mutedSlate,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Emitido: ${doc.fechaEmision}  •  ${doc.items.length} ítem(s)',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: NaranjaTheme.mutedSlate,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              _currency.format(doc.total),
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: NaranjaTheme.darkCharcoal,
                              ),
                            ),
                            const SizedBox(width: 16),
                            FilledButton.tonalIcon(
                              onPressed: () => PdfService.generarYMostrarPdf(
                                documento: doc,
                                cliente: widget.usuario,
                              ),
                              icon: const Icon(Icons.picture_as_pdf_rounded,
                                  size: 18),
                              label: const Text('PDF'),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _chipFiltro(String texto, String? valor) {
    final activo = _filtroTipo == valor;
    return ChoiceChip(
      label: Text(texto),
      selected: activo,
      selectedColor: NaranjaTheme.primaryOrange,
      labelStyle: TextStyle(
        color: activo ? Colors.white : NaranjaTheme.darkCharcoal,
        fontWeight: FontWeight.w600,
      ),
      onSelected: (_) {
        _filtroTipo = valor;
        _recargar();
      },
    );
  }
}

class _CrearDocumentoDialog extends StatefulWidget {
  final UsuarioModel usuario;
  final String tipoInicial;

  const _CrearDocumentoDialog({
    required this.usuario,
    required this.tipoInicial,
  });

  @override
  State<_CrearDocumentoDialog> createState() => _CrearDocumentoDialogState();
}

class _CrearDocumentoDialogState extends State<_CrearDocumentoDialog> {
  late String _tipo;
  final _notasCtrl = TextEditingController();
  final _impuestoPctCtrl = TextEditingController(text: '0');
  bool _guardando = false;

  final List<Map<String, TextEditingController>> _lineas = [
    {
      'desc':
          TextEditingController(text: 'Diseño Web Corporativo + Dominio .com'),
      'cant': TextEditingController(text: '1'),
      'precio': TextEditingController(text: '59.99'),
    }
  ];

  @override
  void initState() {
    super.initState();
    _tipo = widget.tipoInicial;
  }

  double get _subtotal {
    double total = 0;
    for (final l in _lineas) {
      final cant = int.tryParse(l['cant']!.text) ?? 0;
      final precio = double.tryParse(l['precio']!.text) ?? 0.0;
      total += cant * precio;
    }
    return total;
  }

  double get _impuestoMonto {
    final pct = double.tryParse(_impuestoPctCtrl.text) ?? 0.0;
    return _subtotal * (pct / 100);
  }

  double get _total => _subtotal + _impuestoMonto;

  void _agregarLinea() {
    setState(() {
      _lineas.add({
        'desc': TextEditingController(),
        'cant': TextEditingController(text: '1'),
        'precio': TextEditingController(text: '0.00'),
      });
    });
  }

  Future<void> _guardarDocumento() async {
    final items = _lineas
        .where((l) => l['desc']!.text.trim().isNotEmpty)
        .map((l) => DocumentoItemModel(
              descripcion: l['desc']!.text.trim(),
              cantidad: int.tryParse(l['cant']!.text) ?? 1,
              precioUnitario: double.tryParse(l['precio']!.text) ?? 0.0,
            ))
        .toList();

    if (items.isEmpty) return;

    setState(() => _guardando = true);
    try {
      final hoy = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final vencimiento = DateFormat('yyyy-MM-dd')
          .format(DateTime.now().add(const Duration(days: 15)));
      final prefijo = _tipo == 'factura' ? 'FAC' : 'PRE';
      final correlativo =
          '$prefijo-${DateTime.now().year}-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

      final nuevoDoc = DocumentoModel(
        usuarioId: widget.usuario.id,
        tipo: _tipo,
        numeroCorrelativo: correlativo,
        estado: _tipo == 'factura' ? 'Pendiente' : 'Borrador',
        subtotal: _subtotal,
        impuesto: _impuestoMonto,
        total: _total,
        notas: _notasCtrl.text.trim(),
        fechaEmision: hoy,
        fechaVencimiento: vencimiento,
        items: items,
      );

      final guardado = await ApiService.crearDocumento(nuevoDoc);
      if (!mounted) return;
      Navigator.of(context).pop(true);
      await PdfService.generarYMostrarPdf(
        documento: guardado,
        cliente: widget.usuario,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = NumberFormat.currency(locale: 'en_US', symbol: '\$');

    return AlertDialog(
      backgroundColor: NaranjaTheme.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _tipo == 'factura'
                ? 'Generar Nueva Factura'
                : 'Generar Nuevo Presupuesto',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
          DropdownButton<String>(
            value: _tipo,
            underline: const SizedBox(),
            items: const [
              DropdownMenuItem(value: 'factura', child: Text('Factura')),
              DropdownMenuItem(
                  value: 'presupuesto', child: Text('Presupuesto')),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _tipo = v);
            },
          ),
        ],
      ),
      content: SizedBox(
        width: 640,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...List.generate(_lineas.length, (i) {
                final l = _lineas[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 4,
                        child: TextField(
                          controller: l['desc'],
                          decoration: const InputDecoration(
                              labelText: 'Servicio / Concepto'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 1,
                        child: TextField(
                          controller: l['cant'],
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(labelText: 'Cant.'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: l['precio'],
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration:
                              const InputDecoration(labelText: 'Precio USD'),
                        ),
                      ),
                      if (_lineas.length > 1)
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          onPressed: () => setState(() => _lineas.removeAt(i)),
                        ),
                    ],
                  ),
                );
              }),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _agregarLinea,
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text('Agregar línea de servicio'),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _notasCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Notas o condiciones de pago (opcional)',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: TextField(
                      controller: _impuestoPctCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration:
                          const InputDecoration(labelText: 'Impuesto %'),
                    ),
                  ),
                ],
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Subtotal: ${currency.format(_subtotal)}'),
                      Text('Impuesto: ${currency.format(_impuestoMonto)}'),
                      const SizedBox(height: 4),
                      Text(
                        'Total: ${currency.format(_total)}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: NaranjaTheme.primaryOrange,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _guardando ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        ElevatedButton.icon(
          onPressed: _guardando ? null : _guardarDocumento,
          icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
          label: Text(_guardando ? 'Guardando...' : 'Guardar y Generar PDF'),
        ),
      ],
    );
  }
}
