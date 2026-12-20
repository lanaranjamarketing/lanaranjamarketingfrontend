import 'package:flutter/material.dart';
import 'proyecto_form_state.dart';

class Paso3Secciones extends StatelessWidget {
  final ProyectoFormState state;

  const Paso3Secciones({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: state.seccionesCtrl.entries.map((entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextFormField(
            controller: entry.value,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: entry.key,
              hintText: 'Contenido o indicaciones para la sección ${entry.key}...',
            ),
          ),
        );
      }).toList(),
    );
  }
}