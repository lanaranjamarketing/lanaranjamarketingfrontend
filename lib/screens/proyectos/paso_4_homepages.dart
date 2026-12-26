// ignore_for_file: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;
import 'package:flutter/material.dart';

class Paso4Homepages extends StatelessWidget {
  final int? generandoOpcion;
  final List<Map<String, dynamic>> opciones;
  final int? seleccionada;
  final ValueChanged<int> onGenerarOpcion;
  final ValueChanged<int> onSeleccionar;

  const Paso4Homepages({
    super.key,
    required this.generandoOpcion,
    required this.opciones,
    required this.seleccionada,
    required this.onGenerarOpcion,
    required this.onSeleccionar,
  });

  static const List<Map<String, dynamic>> _metaOpciones = [
    {
      'id': 1,
      'titulo': 'Opción 1: Moderna & Corporativa',
      'descripcion':
          'Diseño limpio y profesional con hero dividido y secciones estructuradas.',
    },
    {
      'id': 2,
      'titulo': 'Opción 2: Editorial & Sofisticada',
      'descripcion':
          'Tipografía protagonista, bloques amplios y contraste elegante.',
    },
    {
      'id': 3,
      'titulo': 'Opción 3: Dinámica & Conversión',
      'descripcion':
          'Hero de alto impacto, tarjetas con sombras suaves y CTAs claros.',
    },
  ];

  Map<String, dynamic>? _buscarOpcion(int id) {
    for (final op in opciones) {
      final opId = int.tryParse(op['id']?.toString() ?? '') ?? -1;
      if (opId == id) return op;
    }
    return null;
  }

  void _abrirModalPreview(
    BuildContext context, {
    required String titulo,
    required String htmlCode,
  }) {
    bool esMobile = false;
    final viewId = 'hp_modal_${DateTime.now().microsecondsSinceEpoch}';

    ui_web.platformViewRegistry.registerViewFactory(viewId, (int id) {
      return html.IFrameElement()
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.backgroundColor = '#FFFFFF'
        ..srcdoc = htmlCode;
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
        const Text(
          '4. Opciones de Homepage (Generación Individual con Gemini)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Genera cada propuesta por separado para evitar tiempos de espera. Cada opción se guarda automáticamente en la base de datos. Luego amplía en Escritorio o Mobile y elige una sola.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 18,
          runSpacing: 18,
          children: _metaOpciones.map((meta) {
            final opId = meta['id'] as int;
            final existente = _buscarOpcion(opId);
            final htmlCode = (existente?['html'] ?? '').toString();
            final tieneHtml = htmlCode.isNotEmpty;
            final titulo = (existente?['titulo'] ?? meta['titulo']).toString();
            final desc =
                (existente?['descripcion'] ?? meta['descripcion']).toString();
            final estaGenerando = generandoOpcion == opId;
            final otroGenerando =
                generandoOpcion != null && generandoOpcion != opId;
            final estaElegida = seleccionada == opId;

            return _TarjetaHomepage(
              opId: opId,
              titulo: titulo,
              descripcion: desc,
              htmlCode: htmlCode,
              tieneHtml: tieneHtml,
              generando: estaGenerando,
              deshabilitado: otroGenerando,
              seleccionada: estaElegida,
              onGenerar: () => onGenerarOpcion(opId),
              onSeleccionar: () => onSeleccionar(opId),
              onAmpliar: () => _abrirModalPreview(
                context,
                titulo: titulo,
                htmlCode: htmlCode,
              ),
            );
          }).toList(),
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
  final bool tieneHtml;
  final bool generando;
  final bool deshabilitado;
  final bool seleccionada;
  final VoidCallback onGenerar;
  final VoidCallback onSeleccionar;
  final VoidCallback onAmpliar;

  const _TarjetaHomepage({
    required this.opId,
    required this.titulo,
    required this.descripcion,
    required this.htmlCode,
    required this.tieneHtml,
    required this.generando,
    required this.deshabilitado,
    required this.seleccionada,
    required this.onGenerar,
    required this.onSeleccionar,
    required this.onAmpliar,
  });

  @override
  State<_TarjetaHomepage> createState() => _TarjetaHomepageState();
}

class _TarjetaHomepageState extends State<_TarjetaHomepage> {
  String? _viewId;
  bool _esMobile = false;

  @override
  void initState() {
    super.initState();
    if (widget.tieneHtml) _registrarIframe();
  }

  @override
  void didUpdateWidget(covariant _TarjetaHomepage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.tieneHtml && oldWidget.htmlCode != widget.htmlCode) {
      _registrarIframe();
    }
  }

  void _registrarIframe() {
    _viewId = 'hp_card_${widget.opId}_${DateTime.now().microsecondsSinceEpoch}';
    final code = widget.htmlCode;
    ui_web.platformViewRegistry.registerViewFactory(_viewId!, (int id) {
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
          color: widget.seleccionada ? const Color(0xFFF97316) : Colors.black12,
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
                onChanged:
                    widget.tieneHtml ? (_) => widget.onSeleccionar() : null,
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
            height: 250,
            color: const Color(0xFFF3F4F6),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(6),
            child: widget.generando
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(color: Color(0xFFF97316)),
                      SizedBox(height: 12),
                      Text(
                        'Generando diseño con Gemini...',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ],
                  )
                : (widget.tieneHtml && _viewId != null)
                    ? AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: _esMobile ? 190 : double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(_esMobile ? 14 : 6),
                          border: Border.all(color: Colors.black12),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: HtmlElementView(viewType: _viewId!),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.web_outlined,
                              size: 38, color: Color(0xFF9CA3AF)),
                          const SizedBox(height: 8),
                          Text(
                            'Opción ${widget.opId} sin generar aún',
                            style: const TextStyle(
                                fontSize: 12.5, color: Color(0xFF6E6E73)),
                          ),
                        ],
                      ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (widget.generando || widget.deshabilitado)
                  ? null
                  : widget.onGenerar,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF97316),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: Text(
                widget.generando
                    ? 'Generando...'
                    : (widget.tieneHtml
                        ? 'Regenerar Opción ${widget.opId}'
                        : 'Generar Opción ${widget.opId}'),
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          if (widget.tieneHtml) ...[
            const SizedBox(height: 8),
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
        ],
      ),
    );
  }
}
