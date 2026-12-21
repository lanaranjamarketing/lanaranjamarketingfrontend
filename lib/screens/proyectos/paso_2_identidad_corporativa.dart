import 'dart:typed_data';
import 'package:flutter/material.dart';

class Paso2IdentidadCorporativa extends StatelessWidget {
  final bool guardando;
  final bool procesandoIA;
  final double progresoIA; // 0.0 a 1.0
  final String estadoIA;
  final Uint8List? logoPreviewBytes;
  final String? logoOrigUrl;
  final String? logoProcUrl;
  final String? logoSvgUrl;
  final String? logoMejoradoUrl;
  final String? logoWebUrl;
  final String? logoNegroUrl;
  final String? logoBlancoUrl;
  final String? googleFont;
  final List<TextEditingController> hexCtrls;
  final VoidCallback onSubirYVectorizar;
  final VoidCallback onEmbellecerIA;
  final ValueChanged<String> onAbrirUrl;
  final void Function(int index, String value) onColorChanged;

  const Paso2IdentidadCorporativa({
    super.key,
    required this.guardando,
    required this.procesandoIA,
    this.progresoIA = 0.0,
    this.estadoIA = '',
    required this.logoPreviewBytes,
    required this.logoOrigUrl,
    required this.logoProcUrl,
    required this.logoSvgUrl,
    required this.logoMejoradoUrl,
    required this.logoWebUrl,
    required this.logoNegroUrl,
    required this.logoBlancoUrl,
    required this.googleFont,
    required this.hexCtrls,
    required this.onSubirYVectorizar,
    required this.onEmbellecerIA,
    required this.onAbrirUrl,
    required this.onColorChanged,
  });

  Color _parseHex(String hex) {
    final limpio = hex.replaceAll('#', '').trim();
    if (limpio.length == 6) {
      final val = int.tryParse('FF$limpio', radix: 16);
      if (val != null) return Color(val);
    }
    return const Color(0xFFF97316);
  }

  Widget _tarjetaProgresoIA() {
    final double valor = progresoIA.clamp(0.0, 1.0);
    final int porcentaje = (valor * 100).round();
    final String texto = estadoIA.trim().isNotEmpty
        ? estadoIA
        : 'Rediseñando y vectorizando el logo con Gemini IA...';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF7ED),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFFED7AA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Color(0xFFF97316),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  texto,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D1D1F),
                  ),
                ),
              ),
              if (porcentaje > 0)
                Text(
                  '$porcentaje%',
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFF97316),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: valor > 0
                ? TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: valor),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeOutCubic,
                    builder: (_, animatedValue, __) {
                      return LinearProgressIndicator(
                        value: animatedValue,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        color: const Color(0xFFF97316),
                      );
                    },
                  )
                : const LinearProgressIndicator(
                    minHeight: 8,
                    backgroundColor: Colors.white,
                    color: Color(0xFFF97316),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaVariante({
    required String titulo,
    required String? url,
    required Color fondo,
    double ancho = 200,
    double alto = 150,
  }) {
    final esOscuro = fondo.computeLuminance() < 0.3;
    return Container(
      width: ancho,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: alto,
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: url != null && url.isNotEmpty
                  ? Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          'Error al cargar',
                          style: TextStyle(
                            fontSize: 11,
                            color: esOscuro ? Colors.white70 : Colors.black45,
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(
                        'Pendiente',
                        style: TextStyle(
                          fontSize: 11,
                          color: esOscuro ? Colors.white54 : Colors.black38,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          if (url != null && url.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => onAbrirUrl(url),
                icon: const Icon(Icons.download, size: 15),
                label: const Text(
                  'Descargar PNG',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etiquetas = ['Primario', 'Secundario', 'Acento', 'Fondo'];
    final tieneLogoBase = logoPreviewBytes != null ||
        (logoProcUrl != null && logoProcUrl!.isNotEmpty);
    final tieneVariantesIA =
        (logoMejoradoUrl != null && logoMejoradoUrl!.isNotEmpty) ||
            (logoWebUrl != null && logoWebUrl!.isNotEmpty) ||
            (logoNegroUrl != null && logoNegroUrl!.isNotEmpty) ||
            (logoBlancoUrl != null && logoBlancoUrl!.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '2. Identidad Corporativa (Logo y Paleta)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            ElevatedButton.icon(
              onPressed: (guardando || procesandoIA) ? null : onSubirYVectorizar,
              icon: const Icon(Icons.auto_fix_high),
              label: Text(
                guardando
                    ? 'Procesando logo...'
                    : !tieneLogoBase
                        ? 'Subir y Procesar Logo (Sin Fondo)'
                        : 'Reemplazar y Volver a Procesar',
              ),
            ),
            ElevatedButton.icon(
              onPressed: (!tieneLogoBase || procesandoIA || guardando)
                  ? null
                  : onEmbellecerIA,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D1D1F),
                foregroundColor: Colors.white,
              ),
              icon: procesandoIA
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.auto_awesome),
              label: Text(
                procesandoIA ? 'Embelleciendo con Gemini...' : 'Embellecer con IA',
              ),
            ),
            if (logoProcUrl != null && logoProcUrl!.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => onAbrirUrl(logoProcUrl!),
                icon: const Icon(Icons.download),
                label: const Text('Descargar PNG sin fondo (1080x1080)'),
              ),
            if (logoSvgUrl != null && logoSvgUrl!.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => onAbrirUrl(logoSvgUrl!),
                icon: const Icon(Icons.code),
                label: const Text('Descargar SVG'),
              ),
          ],
        ),
        if (procesandoIA) ...[
          const SizedBox(height: 14),
          _tarjetaProgresoIA(),
        ],
        if (googleFont != null && googleFont!.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFED7AA)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.font_download_outlined,
                  size: 18,
                  color: Color(0xFFF97316),
                ),
                const SizedBox(width: 8),
                Text(
                  'Tipografía sugerida (Google Fonts): $googleFont',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1D1D1F),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        Wrap(
          spacing: 28,
          runSpacing: 20,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vista previa del logo modificado (sin fondo):',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: logoPreviewBytes != null
                        ? Image.memory(logoPreviewBytes!, fit: BoxFit.contain)
                        : (logoProcUrl != null && logoProcUrl!.isNotEmpty)
                            ? Image.network(
                                logoProcUrl!,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) => const Center(
                                  child: Text(
                                    'No se pudo cargar\nla vista previa',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.black45),
                                  ),
                                ),
                              )
                            : const Center(
                                child: Text(
                                  'Sube un logo para ver\nla vista previa aquí',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black45),
                                ),
                              ),
                  ),
                ),
              ],
            ),
            SizedBox(
              width: 440,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Paleta de colores extraída (editable):',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: List.generate(4, (i) {
                        return Expanded(
                          child: Container(
                            height: 32,
                            color: _parseHex(hexCtrls[i].text),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    children: List.generate(4, (i) {
                      return SizedBox(
                        width: 210,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: _parseHex(hexCtrls[i].text),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.black12),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: hexCtrls[i],
                                decoration: InputDecoration(
                                  labelText: etiquetas[i],
                                  isDense: true,
                                ),
                                onChanged: (v) => onColorChanged(i, v),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (tieneVariantesIA) ...[
          const SizedBox(height: 28),
          const Divider(),
          const SizedBox(height: 16),
          const Text(
            'Antes / Después y Versiones Generadas (Alta Resolución PNG sin fondo)',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              _tarjetaVariante(
                titulo: 'Antes (Original)',
                url: logoOrigUrl ?? logoProcUrl,
                fondo: const Color(0xFFE5E7EB),
              ),
              _tarjetaVariante(
                titulo: 'Después (Mejorado IA)',
                url: logoMejoradoUrl,
                fondo: const Color(0xFFE5E7EB),
              ),
              _tarjetaVariante(
                titulo: 'Versión Negro (Sin fondo)',
                url: logoNegroUrl,
                fondo: const Color(0xFFF3F4F6),
              ),
              _tarjetaVariante(
                titulo: 'Versión Blanco (Sin fondo)',
                url: logoBlancoUrl,
                fondo: const Color(0xFF1D1D1F),
              ),
              _tarjetaVariante(
                titulo: 'Versión Web Horizontal (Icono + Nombre)',
                url: logoWebUrl,
                fondo: const Color(0xFFE5E7EB),
                ancho: 320,
                alto: 150,
              ),
            ],
          ),
        ],
      ],
    );
  }
}