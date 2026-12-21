import 'package:flutter/material.dart';

class Paso3Aprobacion extends StatelessWidget {
  final TextEditingController notasAprobCtrl;

  const Paso3Aprobacion({
    super.key,
    required this.notasAprobCtrl,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Revisión y Aprobación Final',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: notasAprobCtrl,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Notas o comentarios de aprobación',
            hintText: 'Observaciones finales antes de pasar a desarrollo...',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}