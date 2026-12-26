// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class Paso4Homepages extends StatelessWidget {
  final bool generando;
  final List<Map<String, dynamic>> opciones;
  final int? seleccionada;
  final VoidCallback onGenerar;
  final ValueChanged<int> onSeleccionar;

  const Paso4Homepages({
    super.key,
    required this.generando,
    required this.opciones,
    required this.seleccionada,
    required this.onGenerar,
    required this.onSeleccionar,
  });

  void _abrirModalPreview(
    BuildContext context, {
    required String titulo,
    required String htmlCode,
  }) {
    bool esMobile = false;
    final viewId = 'hp_modal_${DateTime.now().microsecondsSinceEpoch}';

    ui_web.platformViewRegistry.registerViewFactory(viewId, (int id) {
      final iframe = html.IFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#FFFFFF'
        ..srcdoc = htmlCode;
      return iframe;
    });

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Dialog(
          insetPadding: const EdgeInsets.all(24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1D1D1F),
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(18)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      SegmentedButton<bool>(
                        segments: const [
                          ButtonSegment(
                            value: false,
                            icon: Icon(Icons.desktop_windows, size: 16),
                            label: Text('Escritorio'),
                          ),
                          ButtonSegment(
                            value: true,
                            icon: Icon(Icons.smartphone, size: 16),
                            label: Text('Mobile'),
                          ),
                        ],
                        selected: {esMobile},
                        onSelectionChanged: (v) =>
                            setModalState(() => esMobile = v.first),
                        style: ButtonStyle(
                          backgroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? const Color(0xFFF97316)
                                : Colors.white12,
                          ),
                          foregroundColor:
                              WidgetStateProperty.all(Colors.white),
                        ),
                      ),
                      const SizedBox(width: 12),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    color: const Color(0xFFE5E7EB),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: esMobile ? 390 : double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(esMobile ? 28 : 8),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 18,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: HtmlElementView(viewType: viewId),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '4. Opciones de Homepage (Generadas con Gemini)',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Se generan 3 diseños HTML acordes con tu paleta de colores, logo, rubro, misión, visión e historia. Amplía cualquiera para verla en Escritorio o Mobile y selecciona una sola opción.',
                    style: TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton.icon(
              onPressed: generando ? null : onGenerar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              ),
              icon: generando
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome, size: 18),
              label: Text(
                generando
                    ? 'Generando 3 diseños...'
                    : (opciones.isEmpty
                        ? 'Generar 3 opciones con Gemini'
                        : 'Regenerar 3 opciones'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),

        if (opciones.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: const Column(
              children: [
                Icon(Icons.web_outlined, size: 48, color: Color(0xFFF97316)),
                SizedBox(height: 12),
                Text(
                  'Aún no se han generado las 3 opciones de Homepage.',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 4),
                Text(
                  'Haz clic en "Generar 3 opciones con Gemini" para crearlas y guardarlas automáticamente.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
                ),
              ],
            ),
          )
        else
          Wrap(
            spacing: 18,
            runSpacing: 18,
            children: List.generate(opciones.length, (index) {
              final op = opciones[index];
              final opId = int.tryParse(op['id']?.toString() ?? '') ?? (index + 1);
              final titulo =
                  (op['titulo'] ?? 'Opción $opId').toString();
              final desc = (op['descripcion'] ?? '').toString();
              final htmlCode = (op['html'] ?? '').toString();
              final estaElegida = seleccionada == opId;

              return _TarjetaHomepage(
                opId: opId,
                titulo: titulo,
                descripcion: desc,
                htmlCode: htmlCode,
                seleccionada: estaElegida,
                onSeleccionar: () => onSeleccionar(opId),
                onAmpliar: () => _abrirModalPreview(
                  context,
                  titulo: titulo,
                  htmlCode: htmlCode,
                ),
              );
            }),
          ),
      ],
    );
  }
}

class _TarjetaHomepage extends StatefulWidget {
  final int opId;
  final String titulo;
  final String descripcion;
  final String htmlCode;
  final bool seleccionada;
  final VoidCallback onSeleccionar;
  final VoidCallback onAmpliar;

  const _TarjetaHomepage({
    required this.opId,
    required this.titulo,
    required this.descripcion,
    required this.htmlCode,
    required this.seleccionada,
    required this.onSeleccionar,
    required this.onAmpliar,
  });

  @override
  State<_TarjetaHomepage> createState() => _TarjetaHomepageState();
}

class _TarjetaHomepageState extends State<_TarjetaHomepage> {
  late String _viewId;
  bool _esMobile = false;

  @override
  void initState() {
    super.initState();
    _registrarIframe();
  }

  @override
  void didUpdateWidget(covariant _TarjetaHomepage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.htmlCode != widget.htmlCode) {
      _registrarIframe();
    }
  }

  void _registrarIframe() {
    _viewId =
        'hp_card_${widget.opId}_${DateTime.now().microsecondsSinceEpoch}';
    final code = widget.htmlCode;
    ui_web.platformViewRegistry.registerViewFactory(_viewId, (int id) {
      return html.IFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#FFFFFF'
        ..srcdoc = code;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 390,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: widget.seleccionada
              ? const Color(0xFFF97316)
              : Colors.black12,
          width: widget.seleccionada ? 2.2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Radio<int>(
                value: widget.opId,
                groupValue: widget.seleccionada ? widget.opId : null,
                activeColor: const Color(0xFFF97316),
                onChanged: (_) => widget.onSeleccionar(),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (widget.descripcion.isNotEmpty)
                      Text(
                        widget.descripcion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF6E6E73),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 260,
            color: const Color(0xFFF3F4F6),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(6),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _esMobile ? 190 : double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(_esMobile ? 14 : 6),
                border: Border.all(color: Colors.black12),
              ),
              clipBehavior: Clip.antiAlias,
              child: HtmlElementView(viewType: _viewId),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: () => setState(() => _esMobile = !_esMobile),
                icon: Icon(
                  _esMobile ? Icons.desktop_windows : Icons.smartphone,
                  size: 15,
                ),
                label: Text(
                  _esMobile ? 'Escritorio' : 'Mobile',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: widget.onAmpliar,
                icon: const Icon(Icons.open_in_full, size: 15),
                label: const Text('Ampliar', style: TextStyle(fontSize: 12)),
              ),
              const Spacer(),
              TextButton(
                onPressed: widget.onSeleccionar,
                child: Text(
                  widget.seleccionada ? 'Elegida' : 'Elegir',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: widget.seleccionada
                        ? const Color(0xFF047857)
                        : const Color(0xFFF97316),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}