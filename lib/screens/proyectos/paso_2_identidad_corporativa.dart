import 'dart:typed_data';
import 'package:flutter/material.dart';

class Paso2IdentidadCorporativa extends StatelessWidget {
  final bool guardando;
  final String? subiendoTipo; // 'original', 'mejorado', 'web', 'negro', 'blanco', 'svg'
  final Uint8List? logoPreviewBytes;
  final String? logoOrigUrl;
  final String? logoProcUrl;
  final String? logoSvgUrl;
  final String? logoMejoradoUrl;
  final String? logoWebUrl;
  final String? logoNegroUrl;
  final String? logoBlancoUrl;
  final TextEditingController googleFontCtrl;
  final List<TextEditingController> hexCtrls;
  final ValueChanged<String> onSubirVariante;
  final ValueChanged<String> onAbrirUrl;
  final void Function(int index, String value) onColorChanged;

  const Paso2IdentidadCorporativa({
    super.key,
    required this.guardando,
    required this.subiendoTipo,
    required this.logoPreviewBytes,
    required this.logoOrigUrl,
    required this.logoProcUrl,
    required this.logoSvgUrl,
    required this.logoMejoradoUrl,
    required this.logoWebUrl,
    required this.logoNegroUrl,
    required this.logoBlancoUrl,
    required this.googleFontCtrl,
    required this.hexCtrls,
    required this.onSubirVariante,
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

  Widget _tarjetaCarga({
    required String tipo,
    required String titulo,
    required String detalle,
    required String? url,
    required Color fondo,
    double ancho = 235,
    double alto = 150,
    bool esSvg = false,
  }) {
    final esOscuro = fondo.computeLuminance() < 0.3;
    final estaSubiendo = subiendoTipo == tipo;
    final tieneArchivo = url != null && url.isNotEmpty;

    return Container(
      width: ancho,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: estaSubiendo ? const Color(0xFFF97316) : Colors.black12,
          width: estaSubiendo ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            detalle,
            style: const TextStyle(fontSize: 11, color: Color(0xFF6E6E73)),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            height: alto,
            decoration: BoxDecoration(
              color: fondo,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: estaSubiendo
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFFF97316),
                      ),
                    )
                  : tieneArchivo
                      ? esSvg
                          ? const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.code_rounded,
                                      size: 40, color: Color(0xFFF97316)),
                                  SizedBox(height: 6),
                                  Text(
                                    'SVG cargado',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF1D1D1F),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Image.network(
                              url,
                              fit: BoxFit.contain,
                              errorBuilder: (_, error, __) => Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(6),
                                  child: Text(
                                    'Error: $error\n$url',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 9,
                                      color: esOscuro
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                                ),
                              ),
                            )
                      : Center(
                          child: Text(
                            'Sin archivo',
                            style: TextStyle(
                              fontSize: 11,
                              color:
                                  esOscuro ? Colors.white54 : Colors.black38,
                            ),
                          ),
                        ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: (guardando || subiendoTipo != null)
                  ? null
                  : () => onSubirVariante(tipo),
              style: ElevatedButton.styleFrom(
                backgroundColor: tieneArchivo
                    ? const Color(0xFF1D1D1F)
                    : const Color(0xFFF97316),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              icon: Icon(
                tieneArchivo ? Icons.swap_horiz : Icons.upload_file,
                size: 16,
              ),
              label: Text(
                tieneArchivo ? 'Reemplazar' : 'Subir archivo',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          if (tieneArchivo) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => onAbrirUrl(url),
                icon: const Icon(Icons.download, size: 15),
                label: Text(
                  esSvg ? 'Descargar SVG' : 'Descargar PNG',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final etiquetas = ['Primario', 'Secundario', 'Acento', 'Fondo'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '2. Identidad Corporativa (Logos y Nueva Paleta)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Sube las versiones finales del logo en sus formatos y tamaños correspondientes, y define la nueva paleta de colores.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
        ),
        const SizedBox(height: 22),

        // Sección: Paleta de colores + Tipografía
        Wrap(
          spacing: 28,
          runSpacing: 20,
          crossAxisAlignment: WrapCrossAlignment.start,
          children: [
            SizedBox(
              width: 480,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nueva paleta de colores (editable):',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Row(
                      children: List.generate(4, (i) {
                        return Expanded(
                          child: Container(
                            height: 36,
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
                        width: 230,
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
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
                                  hintText: '#F97316',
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
            SizedBox(
              width: 320,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tipografía de marca (Google Fonts):',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: googleFontCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la fuente',
                      hintText: 'Ej: Montserrat, Poppins, Inter',
                      prefixIcon: Icon(Icons.font_download_outlined),
                      isDense: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),
        const Divider(),
        const SizedBox(height: 18),

        // Sección: Carga de variantes de logo
        const Text(
          'Versiones del Logo',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            _tarjetaCarga(
              tipo: 'original',
              titulo: 'Logo Original / Referencia',
              detalle: 'PNG, JPG o WebP',
              url: logoOrigUrl ?? logoProcUrl,
              fondo: const Color(0xFFE5E7EB),
            ),
            _tarjetaCarga(
              tipo: 'mejorado',
              titulo: 'Logo Principal (Sin fondo)',
              detalle: 'PNG transparente · 1080×1080 px',
              url: logoMejoradoUrl,
              fondo: const Color(0xFFE5E7EB),
            ),
            _tarjetaCarga(
              tipo: 'negro',
              titulo: 'Versión Negro',
              detalle: 'PNG transparente · 1080×1080 px',
              url: logoNegroUrl,
              fondo: const Color(0xFFF3F4F6),
            ),
            _tarjetaCarga(
              tipo: 'blanco',
              titulo: 'Versión Blanco',
              detalle: 'PNG transparente · 1080×1080 px',
              url: logoBlancoUrl,
              fondo: const Color(0xFF1D1D1F),
            ),
            _tarjetaCarga(
              tipo: 'web',
              titulo: 'Versión Web Horizontal',
              detalle: 'PNG transparente · Icono + Nombre',
              url: logoWebUrl,
              fondo: const Color(0xFFE5E7EB),
              ancho: 320,
            ),
            _tarjetaCarga(
              tipo: 'svg',
              titulo: 'Archivo Vectorial (SVG)',
              detalle: 'Formato .svg editable',
              url: logoSvgUrl,
              fondo: const Color(0xFFFFF7ED),
              esSvg: true,
            ),
          ],
        ),
      ],
    );
  }
}