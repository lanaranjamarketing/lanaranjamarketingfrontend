import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'proyecto_form_state.dart';

class Paso2DominioRubroLogo extends StatelessWidget {
  final ProyectoFormState state;
  final VoidCallback onChanged;

  const Paso2DominioRubroLogo({
    super.key,
    required this.state,
    required this.onChanged,
  });

  static const List<String> _extensiones = ['.com', '.org', '.online', '.app'];
  static const List<String> _rubros = [
    'Comercio / Tienda',
    'Restaurante / Gastronomía',
    'Salud / Clínica / Estética',
    'Inmobiliaria / Construcción',
    'Servicios Profesionales / Legal',
    'Tecnología / Software',
    'Educación / Cursos',
    'Turismo / Hotelería',
    'Otro',
  ];

  Future<void> _elegirLogo() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      state.logoBytes = result.files.single.bytes;
      state.logoNombre = result.files.single.name;
      onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: state.dominioCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nombre del dominio *',
                  hintText: 'ej. miempresa',
                  prefixIcon: Icon(Icons.language),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Ingresa el dominio' : null,
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 130,
              child: DropdownButtonFormField<String>(
                value: state.extensionDominio,
                decoration: const InputDecoration(labelText: 'Extensión'),
                items: _extensiones
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) state.extensionDominio = v;
                  onChanged();
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          value: state.rubro,
          decoration: const InputDecoration(
            labelText: 'Rubro / Actividad Económica *',
            prefixIcon: Icon(Icons.storefront_outlined),
          ),
          items: _rubros
              .map((r) => DropdownMenuItem(value: r, child: Text(r)))
              .toList(),
          onChanged: (v) {
            if (v != null) state.rubro = v;
            onChanged();
          },
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: _elegirLogo,
          icon: const Icon(Icons.upload_file),
          label: Text(
            state.logoNombre == null
                ? 'Subir Logotipo (se procesará a 1080x1080 sin fondo)'
                : 'Logo listo: ${state.logoNombre}',
          ),
        ),
      ],
    );
  }
}