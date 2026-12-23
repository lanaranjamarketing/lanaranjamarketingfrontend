import 'package:flutter/material.dart';

class Paso3SeccionesInternas extends StatelessWidget {
  final int maxSecciones;
  final List<TextEditingController> seccionesCtrls;
  final VoidCallback onAgregarSeccion;
  final ValueChanged<int> onEliminarSeccion;
  final void Function(int oldIndex, int newIndex) onReordenar;
  final TextEditingController misionCtrl;
  final TextEditingController visionCtrl;
  final TextEditingController historiaCtrl;
  final TextEditingController quienesSomosCtrl;

  const Paso3SeccionesInternas({
    super.key,
    required this.maxSecciones,
    required this.seccionesCtrls,
    required this.onAgregarSeccion,
    required this.onEliminarSeccion,
    required this.onReordenar,
    required this.misionCtrl,
    required this.visionCtrl,
    required this.historiaCtrl,
    required this.quienesSomosCtrl,
  });

  @override
  Widget build(BuildContext context) {
    final puedeAgregar = seccionesCtrls.length < maxSecciones;
    final restantes = (maxSecciones - seccionesCtrls.length).clamp(0, 999);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '3. Secciones Internas e Información Corporativa',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Define las secciones del sitio web según el plan elegido (máximo $maxSecciones secciones). Puedes cambiar sus nombres y arrastrarlas para definir el orden.',
          style: const TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
        ),
        const SizedBox(height: 18),

        // Encabezado con contador de secciones
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF7ED),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFFED7AA)),
          ),
          child: Row(
            children: [
              const Icon(Icons.layers_outlined,
                  size: 18, color: Color(0xFFF97316)),
              const SizedBox(width: 8),
              Text(
                'Secciones configuradas: ${seccionesCtrls.length} / $maxSecciones',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1D1D1F),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                puedeAgregar
                    ? '($restantes disponibles)'
                    : '(Límite alcanzado)',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: puedeAgregar
                      ? const Color(0xFF047857)
                      : const Color(0xFFC2410C),
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: puedeAgregar ? onAgregarSeccion : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF97316),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Añadir sección',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Lista reordenable de secciones
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          itemCount: seccionesCtrls.length,
          onReorder: onReordenar,
          itemBuilder: (context, index) {
            final ctrl = seccionesCtrls[index];
            return Container(
              key: ObjectKey(ctrl),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  ReorderableDragStartListener(
                    index: index,
                    child: const Padding(
                      padding: EdgeInsets.only(right: 10),
                      child: Icon(Icons.drag_indicator,
                          color: Color(0xFF9CA3AF)),
                    ),
                  ),
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: const Color(0xFFFFF7ED),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFF97316),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: ctrl,
                      decoration: InputDecoration(
                        labelText: 'Nombre de la sección ${index + 1}',
                        hintText: 'Ej: Home, Nosotros, Servicios, Contacto',
                        isDense: true,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Eliminar sección',
                    onPressed: seccionesCtrls.length > 1
                        ? () => onEliminarSeccion(index)
                        : null,
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 16),

        // Información corporativa opcional
        const Text(
          'Información Corporativa (Opcional)',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Estos campos no son obligatorios. Puedes rellenarlos ahora o dejarlos en blanco para completarlos después.',
          style: TextStyle(fontSize: 12.5, color: Color(0xFF6E6E73)),
        ),
        const SizedBox(height: 16),

        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            SizedBox(
              width: 480,
              child: TextFormField(
                controller: misionCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Misión (opcional)',
                  hintText: 'Describe el propósito principal de la empresa...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            SizedBox(
              width: 480,
              child: TextFormField(
                controller: visionCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Visión (opcional)',
                  hintText: '¿Hacia dónde se proyecta la marca en el futuro?...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            SizedBox(
              width: 480,
              child: TextFormField(
                controller: historiaCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Historia (opcional)',
                  hintText: 'Breve reseña de cómo nació la empresa...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
            SizedBox(
              width: 480,
              child: TextFormField(
                controller: quienesSomosCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Quiénes somos (opcional)',
                  hintText: 'Presentación del equipo o la marca...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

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
          '4. Aprobación',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Revisa los datos cargados y agrega observaciones antes de aprobar el proyecto.',
          style: TextStyle(fontSize: 13, color: Color(0xFF6E6E73)),
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: notasAprobCtrl,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Notas de aprobación',
            hintText: 'Observaciones, ajustes solicitados o comentarios finales',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
      ],
    );
  }
}