import 'package:flutter/material.dart';
import 'proyecto_form_state.dart';

class Paso4PaletasPrompt extends StatelessWidget {
  final ProyectoFormState state;
  final VoidCallback onChanged;

  const Paso4PaletasPrompt({
    super.key,
    required this.state,
    required this.onChanged,
  });

  Color _hexToColor(String hex) {
    final clean = hex.replaceAll('#', '');
    return Color(int.parse('FF$clean', radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (state.logoProcesadoUrl != null)
          Text(
            'Logo 1080x1080 guardado en servidor: ${state.logoProcesadoUrl}',
            style: const TextStyle(fontSize: 12, color: Colors.black54),
          ),
        const SizedBox(height: 12),
        const Text('3 Paletas extraídas del logo:',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...state.paletas.map((pal) => Card(
              child: ListTile(
                title: Text(pal['nombre'] ?? ''),
                subtitle: Row(
                  children: [pal['primario'], pal['secundario'], pal['acento']]
                      .map((hex) => Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(right: 6, top: 4),
                            decoration: BoxDecoration(
                              color: _hexToColor(hex),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ))
                      .toList(),
                ),
              ),
            )),
        const SizedBox(height: 12),
        const Text('Prompt generado para las 3 versiones HTML:',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SelectableText(
            state.promptGenerado,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        const SizedBox(height: 14),
        const Text('Diseño seleccionado:',
            style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(
          spacing: 8,
          children: [1, 2, 3]
              .map((v) => ChoiceChip(
                    label: Text('Versión $v (PDF)'),
                    selected: state.disenoSeleccionado == v,
                    onSelected: (_) {
                      state.disenoSeleccionado = v;
                      onChanged();
                    },
                  ))
              .toList(),
        ),
      ],
    );
  }
}